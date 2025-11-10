;; Consignment Manager Contract
;; Manages consigned items, auctions, bidding, sales, and payments for auction house operations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-price (err u103))
(define-constant err-invalid-commission (err u104))
(define-constant err-auction-not-active (err u105))
(define-constant err-auction-ended (err u106))
(define-constant err-bid-too-low (err u107))
(define-constant err-invalid-status (err u108))
(define-constant err-payment-failed (err u109))
(define-constant err-already-exists (err u110))
(define-constant err-auction-not-ended (err u111))
(define-constant err-no-bids (err u112))
(define-constant err-already-processed (err u113))

;; Data Variables
(define-data-var consignment-id-nonce uint u0)
(define-data-var auction-id-nonce uint u0)
(define-data-var bid-id-nonce uint u0)
(define-data-var payment-id-nonce uint u0)

;; Status Constants
(define-constant status-pending u0)
(define-constant status-active u1)
(define-constant status-sold u2)
(define-constant status-returned u3)
(define-constant status-cancelled u4)

(define-constant auction-status-scheduled u0)
(define-constant auction-status-active u1)
(define-constant auction-status-closed u2)

(define-constant payment-status-pending u0)
(define-constant payment-status-completed u1)
(define-constant payment-status-failed u2)

;; Data Maps

;; Consignment Storage
(define-map consignments
    { consignment-id: uint }
    {
        consignor: principal,
        title: (string-ascii 256),
        artist: (string-ascii 128),
        reserve-price: uint,
        commission-rate: uint,
        status: uint,
        created-at: uint,
        auction-id: (optional uint)
    }
)

;; Auction Storage
(define-map auctions
    { auction-id: uint }
    {
        organizer: principal,
        start-block: uint,
        end-block: uint,
        min-bid-increment: uint,
        status: uint,
        created-at: uint
    }
)

;; Bid Storage
(define-map bids
    { bid-id: uint }
    {
        auction-id: uint,
        consignment-id: uint,
        bidder: principal,
        amount: uint,
        block-height: uint
    }
)

;; Highest Bid Tracker per Consignment
(define-map highest-bids
    { consignment-id: uint }
    {
        bid-id: uint,
        bidder: principal,
        amount: uint
    }
)

;; Payment Storage
(define-map payments
    { payment-id: uint }
    {
        consignment-id: uint,
        consignor: principal,
        sale-amount: uint,
        commission-amount: uint,
        consignor-amount: uint,
        status: uint,
        processed-at: uint
    }
)

;; Auction Item Associations
(define-map auction-items
    { auction-id: uint, consignment-id: uint }
    { active: bool }
)

;; Read-only Functions

(define-read-only (get-consignment (consignment-id uint))
    (map-get? consignments { consignment-id: consignment-id })
)

(define-read-only (get-auction (auction-id uint))
    (map-get? auctions { auction-id: auction-id })
)

(define-read-only (get-bid (bid-id uint))
    (map-get? bids { bid-id: bid-id })
)

(define-read-only (get-highest-bid (consignment-id uint))
    (map-get? highest-bids { consignment-id: consignment-id })
)

(define-read-only (get-payment (payment-id uint))
    (map-get? payments { payment-id: payment-id })
)

(define-read-only (is-auction-item (auction-id uint) (consignment-id uint))
    (default-to false 
        (get active (map-get? auction-items { auction-id: auction-id, consignment-id: consignment-id }))
    )
)

(define-read-only (get-consignment-nonce)
    (ok (var-get consignment-id-nonce))
)

(define-read-only (get-auction-nonce)
    (ok (var-get auction-id-nonce))
)

;; Public Functions

;; Submit new consignment
(define-public (submit-consignment 
    (title (string-ascii 256))
    (artist (string-ascii 128))
    (reserve-price uint)
    (commission-rate uint))
    (let
        (
            (consignment-id (var-get consignment-id-nonce))
        )
        (asserts! (> reserve-price u0) err-invalid-price)
        (asserts! (<= commission-rate u100) err-invalid-commission)
        
        (map-set consignments
            { consignment-id: consignment-id }
            {
                consignor: tx-sender,
                title: title,
                artist: artist,
                reserve-price: reserve-price,
                commission-rate: commission-rate,
                status: status-pending,
                created-at: block-height,
                auction-id: none
            }
        )
        
        (var-set consignment-id-nonce (+ consignment-id u1))
        (ok consignment-id)
    )
)

;; Schedule auction
(define-public (schedule-auction 
    (start-block uint)
    (end-block uint)
    (min-bid-increment uint))
    (let
        (
            (auction-id (var-get auction-id-nonce))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> end-block start-block) err-invalid-status)
        (asserts! (> min-bid-increment u0) err-invalid-price)
        
        (map-set auctions
            { auction-id: auction-id }
            {
                organizer: tx-sender,
                start-block: start-block,
                end-block: end-block,
                min-bid-increment: min-bid-increment,
                status: auction-status-scheduled,
                created-at: block-height
            }
        )
        
        (var-set auction-id-nonce (+ auction-id u1))
        (ok auction-id)
    )
)

;; Add consignment to auction
(define-public (add-consignment-to-auction (auction-id uint) (consignment-id uint))
    (let
        (
            (consignment (unwrap! (get-consignment consignment-id) err-not-found))
            (auction (unwrap! (get-auction auction-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status consignment) status-pending) err-invalid-status)
        (asserts! (is-eq (get status auction) auction-status-scheduled) err-invalid-status)
        
        (map-set consignments
            { consignment-id: consignment-id }
            (merge consignment { 
                status: status-active,
                auction-id: (some auction-id)
            })
        )
        
        (map-set auction-items
            { auction-id: auction-id, consignment-id: consignment-id }
            { active: true }
        )
        
        (ok true)
    )
)

;; Activate auction
(define-public (activate-auction (auction-id uint))
    (let
        (
            (auction (unwrap! (get-auction auction-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status auction) auction-status-scheduled) err-invalid-status)
        (asserts! (>= block-height (get start-block auction)) err-auction-not-active)
        
        (map-set auctions
            { auction-id: auction-id }
            (merge auction { status: auction-status-active })
        )
        
        (ok true)
    )
)

;; Place bid
(define-public (place-bid (auction-id uint) (consignment-id uint) (amount uint))
    (let
        (
            (auction (unwrap! (get-auction auction-id) err-not-found))
            (consignment (unwrap! (get-consignment consignment-id) err-not-found))
            (bid-id (var-get bid-id-nonce))
            (current-highest (get-highest-bid consignment-id))
        )
        (asserts! (is-auction-item auction-id consignment-id) err-not-found)
        (asserts! (is-eq (get status auction) auction-status-active) err-auction-not-active)
        (asserts! (<= block-height (get end-block auction)) err-auction-ended)
        (asserts! (>= amount (get reserve-price consignment)) err-bid-too-low)
        
        ;; Check bid increment
        (match current-highest
            highest-bid-data
                (asserts! 
                    (>= amount (+ (get amount highest-bid-data) (get min-bid-increment auction)))
                    err-bid-too-low
                )
            true
        )
        
        ;; Record bid
        (map-set bids
            { bid-id: bid-id }
            {
                auction-id: auction-id,
                consignment-id: consignment-id,
                bidder: tx-sender,
                amount: amount,
                block-height: block-height
            }
        )
        
        ;; Update highest bid
        (map-set highest-bids
            { consignment-id: consignment-id }
            {
                bid-id: bid-id,
                bidder: tx-sender,
                amount: amount
            }
        )
        
        (var-set bid-id-nonce (+ bid-id u1))
        (ok bid-id)
    )
)

;; Close auction
(define-public (close-auction (auction-id uint))
    (let
        (
            (auction (unwrap! (get-auction auction-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status auction) auction-status-active) err-invalid-status)
        (asserts! (> block-height (get end-block auction)) err-auction-not-ended)
        
        (map-set auctions
            { auction-id: auction-id }
            (merge auction { status: auction-status-closed })
        )
        
        (ok true)
    )
)

;; Process sale and payment
(define-public (process-sale (consignment-id uint))
    (let
        (
            (consignment (unwrap! (get-consignment consignment-id) err-not-found))
            (highest-bid-data (unwrap! (get-highest-bid consignment-id) err-no-bids))
            (auction-id (unwrap! (get auction-id consignment) err-not-found))
            (auction (unwrap! (get-auction auction-id) err-not-found))
            (payment-id (var-get payment-id-nonce))
            (sale-amount (get amount highest-bid-data))
            (commission-amount (/ (* sale-amount (get commission-rate consignment)) u100))
            (consignor-amount (- sale-amount commission-amount))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status auction) auction-status-closed) err-invalid-status)
        (asserts! (is-eq (get status consignment) status-active) err-already-processed)
        
        ;; Update consignment status
        (map-set consignments
            { consignment-id: consignment-id }
            (merge consignment { status: status-sold })
        )
        
        ;; Record payment
        (map-set payments
            { payment-id: payment-id }
            {
                consignment-id: consignment-id,
                consignor: (get consignor consignment),
                sale-amount: sale-amount,
                commission-amount: commission-amount,
                consignor-amount: consignor-amount,
                status: payment-status-completed,
                processed-at: block-height
            }
        )
        
        (var-set payment-id-nonce (+ payment-id u1))
        (ok payment-id)
    )
)

;; Update consignment status (for returns, cancellations)
(define-public (update-consignment-status (consignment-id uint) (new-status uint))
    (let
        (
            (consignment (unwrap! (get-consignment consignment-id) err-not-found))
        )
        (asserts! 
            (or 
                (is-eq tx-sender contract-owner)
                (is-eq tx-sender (get consignor consignment))
            )
            err-unauthorized
        )
        
        (map-set consignments
            { consignment-id: consignment-id }
            (merge consignment { status: new-status })
        )
        
        (ok true)
    )
)

;; Withdraw item (consignor can withdraw if not in active auction)
(define-public (withdraw-consignment (consignment-id uint))
    (let
        (
            (consignment (unwrap! (get-consignment consignment-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get consignor consignment)) err-unauthorized)
        (asserts! (is-eq (get status consignment) status-pending) err-invalid-status)
        
        (map-set consignments
            { consignment-id: consignment-id }
            (merge consignment { status: status-returned })
        )
        
        (ok true)
    )
)

