# SupplierVote

A decentralized voting system smart contract for supplier and vendor selection built on the Stacks blockchain using Clarity.

## 🎯 Overview

SupplierVote enables organizations to create transparent, tamper-proof voting campaigns for selecting suppliers and vendors. The contract provides comprehensive functionality for proposal management, supplier registration, voting mechanisms, and result tracking with built-in access control.

## ✨ Features

- **Proposal Management**: Create time-bound voting proposals with custom titles and descriptions
- **Supplier Registration**: Add multiple suppliers/vendors to each proposal with detailed information
- **Transparent Voting**: Secure voting mechanism with double-vote prevention
- **Access Control**: Optional voter authorization system for restricted voting
- **Real-time Results**: Live vote counting and supplier ranking
- **Early Termination**: Proposal creators can end voting campaigns early
- **Gas Optimized**: Efficient data structures and operations to minimize transaction costs

## 🏗️ Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Testing Framework**: Vitest with Clarinet SDK

## 🚀 Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks CLI](https://docs.stacks.co/understand-stacks/command-line-interface)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SupplierVote
```

2. Install dependencies:
```bash
cd SupplierVote_contract
npm install
```

3. Run tests:
```bash
npm test
```

## 📖 Usage Examples

### Creating a New Voting Proposal

```clarity
;; Create a 30-day supplier selection proposal
(contract-call? .SupplierVote create-proposal 
  "Q1 2024 Office Supplies Vendor"
  "Selection of primary vendor for office supplies procurement"
  u4320) ;; Duration in blocks (~30 days)
```

### Adding Suppliers to a Proposal

```clarity
;; Add suppliers to proposal ID 1
(contract-call? .SupplierVote add-supplier
  u1
  "ABC Office Supplies"
  "Leading provider with 15 years experience, competitive pricing")

(contract-call? .SupplierVote add-supplier
  u1
  "XYZ Business Solutions"
  "Full-service supplier with same-day delivery and bulk discounts")
```

### Casting Votes

```clarity
;; Vote for supplier 0 in proposal 1
(contract-call? .SupplierVote vote u1 u0)
```

### Authorizing Voters (Optional)

```clarity
;; Authorize specific voters for restricted proposals
(contract-call? .SupplierVote authorize-voter
  u1
  'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE)
```

## 📋 Contract Functions Documentation

### Public Functions

#### `create-proposal`
Creates a new voting proposal.
- **Parameters**: `title` (string-ascii 100), `description` (string-ascii 500), `duration` (uint)
- **Returns**: `(response uint uint)` - Proposal ID on success
- **Access**: Any user

#### `add-supplier`
Adds a supplier/vendor to an existing proposal.
- **Parameters**: `proposal-id` (uint), `supplier-name` (string-ascii 100), `supplier-description` (string-ascii 300)
- **Returns**: `(response uint uint)` - Supplier ID on success
- **Access**: Proposal creator only

#### `vote`
Casts a vote for a specific supplier in a proposal.
- **Parameters**: `proposal-id` (uint), `supplier-id` (uint)
- **Returns**: `(response bool uint)` - Success boolean
- **Access**: Authorized voters or any user (depending on proposal settings)

#### `end-proposal`
Terminates a proposal before its natural end time.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response bool uint)`
- **Access**: Proposal creator only

#### `authorize-voter`
Grants voting rights to a specific principal for a proposal.
- **Parameters**: `proposal-id` (uint), `voter` (principal)
- **Returns**: `(response bool uint)`
- **Access**: Proposal creator only

### Read-Only Functions

#### `get-proposal`
Retrieves complete proposal information.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(optional {title: string-ascii, description: string-ascii, creator: principal, start-block: uint, end-block: uint, total-votes: uint, is-active: bool})`

#### `get-supplier`
Gets supplier details for a specific proposal.
- **Parameters**: `proposal-id` (uint), `supplier-id` (uint)
- **Returns**: `(optional {name: string-ascii, description: string-ascii, vote-count: uint})`

#### `get-user-vote`
Checks if and how a user voted in a proposal.
- **Parameters**: `proposal-id` (uint), `voter` (principal)
- **Returns**: `(optional {supplier-id: uint, vote-block: uint})`

#### `is-proposal-active`
Determines if a proposal is still accepting votes.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `bool`

#### `get-supplier-count`
Returns the total number of suppliers in a proposal.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `uint`

#### `is-voter-authorized`
Checks if a voter is authorized for a proposal.
- **Parameters**: `proposal-id` (uint), `voter` (principal)
- **Returns**: `bool`

## 🚢 Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure sufficient STX for deployment fees
3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## 🔒 Security Notes

### Access Control
- Proposal creators have exclusive rights to add suppliers and authorize voters
- Each user can only vote once per proposal
- Voting is restricted to the proposal's active period

### Data Integrity
- All votes are immutably recorded on the blockchain
- Vote counts are automatically updated and tamper-proof
- Proposal end times are enforced at the contract level

### Best Practices
- Thoroughly test on testnet before mainnet deployment
- Consider the duration when creating proposals (blocks ≈ 10 minutes each)
- Verify supplier information before adding to proposals
- Use voter authorization for sensitive selections

### Known Limitations
- The `get-winning-supplier` function is a placeholder and needs full implementation
- No built-in mechanism for vote result appeals
- Supplier ordering is based on addition sequence, not vote count

## 🧪 Testing

Run the complete test suite:
```bash
npm test
```

Run tests with coverage report:
```bash
npm run test:report
```

Watch mode for continuous testing:
```bash
npm run test:watch
```

## 📄 Error Codes

- `u100` - ERR_UNAUTHORIZED: Caller lacks required permissions
- `u101` - ERR_PROPOSAL_NOT_FOUND: Proposal ID does not exist
- `u102` - ERR_PROPOSAL_ENDED: Proposal is no longer active
- `u103` - ERR_ALREADY_VOTED: User has already voted in this proposal
- `u104` - ERR_INVALID_SUPPLIER: Supplier ID does not exist
- `u105` - ERR_PROPOSAL_ACTIVE: Operation not allowed on active proposal
- `u106` - ERR_INVALID_DURATION: Proposal duration must be greater than 0

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## 📜 License

This project is licensed under the ISC License.

## 🔗 Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)