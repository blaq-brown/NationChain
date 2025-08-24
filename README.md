# NationChain

A comprehensive voting system smart contract built on the Stacks blockchain for national presidential and parliamentary elections. NationChain provides secure, transparent, and immutable election management with voter registration, candidate management, and real-time vote counting.

## Features

- **Secure Voter Registration**: Citizens can register with their national ID for election participation
- **Multi-Election Support**: Supports both presidential and parliamentary elections
- **Candidate Management**: Admin-controlled candidate registration and management
- **Transparent Voting**: Immutable vote recording with duplicate vote prevention
- **Election Lifecycle**: Complete election management from creation to result publication
- **Real-time Results**: Live vote counting and result tracking
- **Access Control**: Role-based permissions for election administrators
- **Audit Trail**: Complete voting history with block-level timestamps

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 2)
- **Epoch**: 2.5
- **Testing Framework**: Vitest with Clarinet SDK
- **Contract Version**: 1.0.0

## Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) - Stacks development tool
- Node.js (v16 or higher)
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd NationChain
```

2. Navigate to the contract directory:
```bash
cd NationChain_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Deploying the Contract

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

### Basic Contract Interactions

#### Register as a Voter
```clarity
;; Register with national ID
(contract-call? .NationChain register-voter "ID123456789")
```

#### Create an Election (Admin Only)
```clarity
;; Create a presidential election lasting 1000 blocks
(contract-call? .NationChain create-election 
  "Presidential Election 2024" 
  u1 ;; Presidential type
  u1000 ;; Duration in blocks
)
```

#### Add Candidates (Admin Only)
```clarity
;; Add candidate to election ID 1
(contract-call? .NationChain add-candidate 
  u1 
  "John Doe" 
  "Democratic Party"
)
```

#### Cast a Vote
```clarity
;; Vote for candidate 1 in election 1
(contract-call? .NationChain vote u1 u1)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

- **`transfer-ownership(new-owner: principal)`**
  - Transfer contract ownership to a new principal
  - Only current owner can execute

- **`create-election(name, election-type, duration-blocks)`**
  - Create a new election
  - Types: 1 (Presidential), 2 (Parliamentary)
  - Admin only

- **`add-candidate(election-id, name, party)`**
  - Add candidate to an election during registration phase
  - Admin only

- **`start-election(election-id)`**
  - Activate an election for voting
  - Admin only

- **`end-election(election-id)`**
  - End an active election
  - Admin only

#### Voter Functions

- **`register-voter(national-id)`**
  - Register as a voter with national ID
  - Public function

- **`vote(election-id, candidate-id)`**
  - Cast vote for a candidate
  - Requires voter registration
  - One vote per election per voter

#### Administrative Actions

- **`deactivate-voter(voter)`**
  - Deactivate a registered voter
  - Admin only

### Read-Only Functions

- **`get-election(election-id)`** - Get election details
- **`get-candidate(election-id, candidate-id)`** - Get candidate information
- **`get-voter-registration(voter)`** - Check voter registration status
- **`has-voted(election-id, voter)`** - Check if voter has voted
- **`get-voting-record(election-id, voter)`** - Get voter's voting record
- **`get-candidate-count(election-id)`** - Get total candidates in election
- **`get-election-counter()`** - Get total number of elections created
- **`get-contract-owner()`** - Get contract owner address
- **`is-election-active(election-id)`** - Check if election is currently active
- **`get-election-results(election-id)`** - Get results (only for ended elections)

### Election States

1. **Registration** (`STATUS_REGISTRATION = 1`): Candidates can be added
2. **Active** (`STATUS_ACTIVE = 2`): Voting is open
3. **Ended** (`STATUS_ENDED = 3`): Voting closed, results available

### Election Types

- **Presidential** (`ELECTION_TYPE_PRESIDENTIAL = 1`)
- **Parliamentary** (`ELECTION_TYPE_PARLIAMENTARY = 2`)

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR_UNAUTHORIZED | Caller lacks required permissions |
| 101 | ERR_ELECTION_NOT_FOUND | Election does not exist |
| 102 | ERR_ELECTION_NOT_ACTIVE | Election is not in active state |
| 103 | ERR_ALREADY_VOTED | Voter has already cast vote |
| 104 | ERR_VOTER_NOT_REGISTERED | Voter is not registered |
| 105 | ERR_CANDIDATE_NOT_FOUND | Candidate does not exist |
| 106 | ERR_INVALID_ELECTION_TYPE | Invalid election type provided |
| 107 | ERR_ELECTION_ENDED | Election has ended |
| 108 | ERR_ELECTION_NOT_ENDED | Election has not ended yet |
| 109 | ERR_INVALID_INPUT | Invalid input parameters |

## Testing

Run the test suite:

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

## Deployment Guide

### Development Environment

1. Start local Clarinet console:
```bash
clarinet console
```

2. Test contract functions:
```clarity
;; Test in console
(contract-call? .NationChain get-contract-owner)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Notes

### Security Features

- **Access Control**: Role-based permissions for sensitive operations
- **Vote Integrity**: Each voter can only vote once per election
- **Data Immutability**: All votes and election data stored immutably on blockchain
- **Transparent Auditing**: Complete audit trail with block-level timestamps
- **Input Validation**: Comprehensive validation of all function inputs

### Security Considerations

- **Admin Key Security**: Contract owner key must be securely managed
- **Election Timing**: Elections have defined start and end blocks for security
- **Voter Privacy**: While votes are recorded, voter identities are pseudonymous
- **Network Security**: Relies on Stacks blockchain consensus for security

### Best Practices

1. **Multi-signature**: Consider using multi-sig for contract ownership
2. **Key Rotation**: Implement key rotation procedures for admin functions
3. **Regular Audits**: Conduct periodic security audits
4. **Testing**: Thoroughly test all functions before mainnet deployment
5. **Monitoring**: Monitor contract interactions and election progress

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For issues and questions:
- Create an issue in the repository
- Review the Stacks and Clarity documentation
- Check the test files for usage examples

---

**⚠️ Important**: This smart contract handles sensitive election data. Ensure proper security practices, thorough testing, and professional security audits before production deployment.