# Auction House Consignment Tracking

A blockchain-based platform for managing art sales, consigned items, auction scheduling, bidding coordination, and automated seller payment distribution.

## Overview

This smart contract system provides a comprehensive solution for auction houses to track consigned artwork, coordinate auctions, manage bidding processes, and ensure transparent payment distribution to consignors. Built on the Stacks blockchain using Clarity, it offers immutable records and automated settlement.

## Features

### Consignment Management
- **Item Registration**: Consignors can submit artwork with detailed metadata including title, artist, reserve price, and commission terms
- **Ownership Tracking**: Maintains clear records of consignor relationships and item provenance
- **Status Management**: Tracks items through their lifecycle (pending, active, sold, returned)

### Auction Coordination
- **Auction Scheduling**: Create auctions with configurable start/end times and minimum bid increments
- **Multi-Item Support**: Associate multiple consigned items with a single auction event
- **Flexible Terms**: Set auction-specific parameters including duration and bidding rules

### Bidding System
- **Real-time Bid Tracking**: Record and validate bids with automatic price increment enforcement
- **Bid History**: Maintain complete audit trail of all bidding activity
- **Winner Selection**: Automatically determine highest bidder at auction close

### Payment Distribution
- **Automated Calculations**: Split sale proceeds between auction house and consignor based on agreed commission
- **Transparent Settlements**: All payment distributions recorded on-chain for full transparency
- **Payment Tracking**: Monitor outstanding and completed payments to consignors

## Contract Architecture

### Core Data Structures

**Consignments**: Maps storing consigned item details
- Item ID → Consignor, Title, Artist, Reserve Price, Commission Rate, Status

**Auctions**: Auction event configurations
- Auction ID → Start/End Block Heights, Minimum Bid Increment, Status

**Bids**: Bidding activity records
- Bid ID → Auction ID, Item ID, Bidder, Bid Amount, Timestamp

**Payments**: Payment distribution records
- Payment ID → Consignor, Item ID, Amount, Status

### Key Functions

- `submit-consignment`: Register new artwork for consignment
- `schedule-auction`: Create auction event with parameters
- `place-bid`: Submit bid on auction item
- `close-auction`: Finalize auction and determine winners
- `process-payment`: Calculate and distribute sale proceeds
- `update-consignment-status`: Modify item status throughout lifecycle

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Token Standard**: STX for payments
- **Access Control**: Principal-based permissions

## Usage

### For Consignors

1. Submit artwork for consignment with reserve price and commission terms
2. Monitor auction scheduling and bidding activity
3. Receive automated payment upon successful sale

### For Auction Houses

1. Review and approve consigned items
2. Schedule auctions with appropriate parameters
3. Monitor bidding activity and ensure fair process
4. Process payments and distribute proceeds

### For Bidders

1. Browse available auction items
2. Place bids meeting minimum increment requirements
3. Monitor auction status and competing bids
4. Complete purchase if winning bid

## Security Features

- **Ownership Verification**: Only authorized parties can modify consignment records
- **Bid Validation**: Enforces minimum bid increments and auction timing rules
- **Payment Integrity**: Automated calculations prevent manual errors or disputes
- **Immutable Records**: All transactions permanently recorded on blockchain

## Development

### Prerequisites
- Clarinet CLI
- Stacks wallet
- Node.js (for testing)

### Setup
```bash
clarinet check
clarinet test
clarinet console
```

### Testing
All contract functions include comprehensive test coverage validating:
- Consignment submission and tracking
- Auction creation and management
- Bid placement and validation
- Payment calculation and distribution

## Business Benefits

- **Transparency**: All stakeholders can verify auction results and payment distributions
- **Efficiency**: Automated processes reduce administrative overhead
- **Trust**: Blockchain immutability ensures fair dealing
- **Auditability**: Complete transaction history for compliance and accounting

## Future Enhancements

- Multi-token support (beyond STX)
- Dutch auction mechanisms
- Fractional ownership options
- Integration with NFT standards
- Advanced analytics and reporting

## License

MIT License - See LICENSE file for details

## Support

For questions or issues, please open a GitHub issue or contact the development team.

## Disclaimer

This smart contract is provided as-is. Users should conduct their own security audits before deploying to production environments. Consult legal counsel regarding regulatory compliance in your jurisdiction.
