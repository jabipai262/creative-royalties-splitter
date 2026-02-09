A Clarity smart contract system that automatically distributes income among multiple co-creators based on predefined percentage splits. Perfect for music collaborations, art projects, writing partnerships, and any creative work involving multiple contributors.

## Overview

This contract allows creators to establish royalty split agreements on-chain, receive payments, and automatically distribute funds according to the agreed-upon percentages. All transactions are transparent, immutable, and executed without intermediaries.

## Core Features

- **Split Agreement Creation**: Define royalty splits with multiple beneficiaries and their respective percentages
- **Automated Distribution**: Incoming payments are automatically divided according to split configurations
- **Withdrawal System**: Beneficiaries can withdraw their accumulated earnings at any time
- **Agreement Management**: Update splits, add/remove beneficiaries, and transfer ownership
- **Payment Tracking**: Complete history of all deposits and withdrawals per agreement
- **Multi-Agreement Support**: Single contract supports unlimited independent split agreements

## Technical Specifications

### Data Structures

- **Split Agreements**: Maps agreement IDs to configuration and metadata
- **Beneficiary Records**: Tracks individual beneficiary shares and balances
- **Payment History**: Records all incoming and outgoing transactions
- **Balance Tracking**: Real-time balance updates for each beneficiary

### Key Functions

- `create-split-agreement`: Establish a new royalty split with beneficiaries
- `deposit-to-split`: Send funds to be distributed among beneficiaries
- `withdraw-balance`: Beneficiaries claim their accumulated earnings
- `update-split-percentage`: Modify beneficiary percentages
- `add-beneficiary`: Include additional co-creators
- `remove-beneficiary`: Remove a beneficiary from future splits
- `transfer-ownership`: Change the agreement administrator

## Usage Scenarios

### Music Collaboration
Artists, producers, and songwriters can establish split agreements for streaming royalties, ensuring everyone receives their fair share automatically.

### Digital Art Partnerships
Visual artists collaborating on NFT collections can set up automatic revenue sharing for primary and secondary sales.

### Content Creation Teams
YouTube collaborators, podcasters, and writers can distribute sponsorship income and ad revenue proportionally.

### Film and Video Production
Directors, cinematographers, editors, and other crew members can receive automated profit-sharing payments.

## Getting Started

```bash
# Check contract syntax
clarinet check

# Run test suite
npm test

# Deploy to devnet
clarinet integrate
```

## Contract Parameters

- Minimum split percentage: 1% (100 basis points)
- Maximum beneficiaries per agreement: 50
- Total split must equal 100% (10,000 basis points)
- Agreement IDs are auto-incremented unsigned integers

## Security Considerations

- Only agreement owners can modify split configurations
- Beneficiaries can only withdraw their own balances
- All percentage calculations use basis points to avoid rounding errors
- Contract includes checks for zero-amount transfers and invalid percentages

## License

MIT License - Free to use and modify for any purpose.
