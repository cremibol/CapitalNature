# CapitalNature

A natural capital allocation protocol for sustainability initiative financing built on the Stacks blockchain using Clarity smart contracts.

## Overview

CapitalNature implements a transparent, decentralized system for funding environmental and sustainability initiatives through a multi-stage proposal review process, oracle-verified impact measurements, and milestone-based fund disbursement. The protocol ensures accountability through on-chain governance and verifiable impact tracking.

## Features

### Multi-Stage Proposal Review System
- **Open Submission**: Anyone can submit sustainability proposals with defined milestones
- **Decentralized Review**: Authorized reviewers vote on proposals through on-chain governance
- **Threshold-Based Approval**: Proposals require 60% approval rate and 30% quorum to pass
- **Stage Progression**: Proposals move through submission, review, approval, active, and completion stages
- **Transparent Voting**: All votes are recorded on-chain with voter tracking to prevent double voting

### Impact Measurement Oracles
- **Authorized Oracles**: Designated entities can submit verified impact measurements
- **Standardized Scoring**: Impact scores range from 0-100 for consistent evaluation
- **Cryptographic Verification**: Impact data is hashed and stored on-chain for audit trails
- **Real-Time Updates**: Impact scores are updated throughout the proposal lifecycle
- **Disbursement Tracking**: Impact scores are recorded at each fund release

### Milestone-Based Fund Disbursement
- **Progressive Funding**: Funds are released incrementally as milestones are completed
- **Oracle Verification**: Milestones must be verified by authorized oracles before disbursement
- **Transparent Tracking**: Complete audit trail of all disbursements with timestamps
- **Automatic Completion**: Proposals are marked complete when all milestones are achieved
- **Overflow Protection**: Contract prevents over-disbursement beyond requested amounts

### Treasury Management
- **STX Deposits**: Anyone can deposit STX tokens to fund sustainability initiatives
- **Balance Tracking**: Real-time visibility of available funds in the contract
- **Controlled Disbursement**: Only contract owner can authorize fund releases
- **Sufficient Fund Checks**: Proposals can only be activated when adequate funds are available

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Smart Contract Language**: Clarity
- **Token Standard**: STX (native Stacks tokens)
- **Contract Version**: 1.0.0

### Governance Parameters
- **Approval Threshold**: 60% of votes must be in favor
- **Quorum Requirement**: 30% of authorized reviewers must participate
- **Impact Score Range**: 0-100 (inclusive)
- **Stage Progression**: Linear (no skipping stages)

### Error Codes
- `ERR-NOT-AUTHORIZED (100)`: Caller lacks required permissions
- `ERR-PROPOSAL-NOT-FOUND (101)`: Proposal ID does not exist
- `ERR-INVALID-STAGE (102)`: Operation not allowed in current proposal stage
- `ERR-INSUFFICIENT-FUNDS (103)`: Contract lacks sufficient STX balance
- `ERR-ALREADY-VOTED (104)`: Reviewer has already voted on this proposal
- `ERR-PROPOSAL-CLOSED (105)`: Proposal is no longer accepting changes
- `ERR-INVALID-AMOUNT (106)`: Amount must be greater than zero
- `ERR-NOT-ORACLE (107)`: Caller is not an authorized oracle
- `ERR-INVALID-IMPACT-SCORE (108)`: Impact score must be 0-100
- `ERR-DISBURSEMENT-FAILED (109)`: Fund transfer failed
- `ERR-MILESTONE-NOT-REACHED (110)`: Milestone not yet verified

### Proposal Stages
1. **SUBMITTED (1)**: Initial submission, awaiting review
2. **UNDER-REVIEW (2)**: Open for reviewer voting
3. **APPROVED (3)**: Passed voting thresholds, awaiting activation
4. **ACTIVE (4)**: Currently being implemented with milestone tracking
5. **COMPLETED (5)**: All milestones finished and funds disbursed
6. **REJECTED (6)**: Failed to meet voting thresholds

## Installation

### Prerequisites
- Node.js v18 or higher
- npm or yarn package manager
- Clarinet (Stacks development tool)

### Setup Instructions

1. Clone the repository:
```bash
git clone <repository-url>
cd CapitalNature
```

2. Install dependencies:
```bash
cd CapitalNature_contract
npm install
```

3. Verify installation:
```bash
npm test
```

## Usage Examples

### For Proposers

#### Submit a Sustainability Proposal
```clarity
(contract-call? .CapitalNature submit-proposal
  "Reforestation Initiative"
  "Plant 10,000 native trees in degraded watershed areas to restore ecosystem services and sequester carbon"
  u100000000  ;; 100 STX requested
  u3          ;; 3 milestones
)
```

#### Add Milestones to Approved Proposal
```clarity
(contract-call? .CapitalNature add-milestone
  u1                    ;; proposal-id
  u1                    ;; milestone-id
  "Plant 5000 trees"    ;; description
  u50000000             ;; 50 STX for this milestone
)
```

### For Contract Owner/Admin

#### Authorize Reviewers
```clarity
(contract-call? .CapitalNature add-reviewer 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Authorize Impact Oracles
```clarity
(contract-call? .CapitalNature add-oracle 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

#### Move Proposal to Review Stage
```clarity
(contract-call? .CapitalNature move-to-review u1)
```

#### Finalize Voting
```clarity
(contract-call? .CapitalNature finalize-voting u1)
```

#### Activate Approved Proposal
```clarity
(contract-call? .CapitalNature activate-proposal u1)
```

#### Disburse Funds for Completed Milestone
```clarity
(contract-call? .CapitalNature disburse-funds
  u1  ;; proposal-id
  u1  ;; milestone-id
  u1  ;; disbursement-id
)
```

### For Reviewers

#### Vote on Proposal
```clarity
(contract-call? .CapitalNature vote-on-proposal
  u1    ;; proposal-id
  true  ;; approve (false to reject)
)
```

#### Check Voting Status
```clarity
(contract-call? .CapitalNature get-voting-status u1)
```

### For Oracles

#### Verify Milestone Completion
```clarity
(contract-call? .CapitalNature verify-milestone
  u1  ;; proposal-id
  u1  ;; milestone-id
)
```

#### Submit Impact Measurement
```clarity
(contract-call? .CapitalNature submit-impact-measurement
  u1                                           ;; proposal-id
  u1                                           ;; measurement-id
  u85                                          ;; impact-score (0-100)
  0x1234567890abcdef...                        ;; data-hash (32 bytes)
)
```

### For Funders

#### Deposit Funds to Treasury
```clarity
(contract-call? .CapitalNature deposit-funds u100000000)  ;; 100 STX
```

### Read-Only Queries

#### Get Proposal Details
```clarity
(contract-call? .CapitalNature get-proposal u1)
```

#### Check Proposal Progress
```clarity
(contract-call? .CapitalNature get-proposal-progress u1)
```

#### View Milestone Information
```clarity
(contract-call? .CapitalNature get-milestone u1 u1)
```

#### Check Impact Measurements
```clarity
(contract-call? .CapitalNature get-impact-measurement u1 u1)
```

#### Review Disbursement History
```clarity
(contract-call? .CapitalNature get-disbursement u1 u1)
```

#### Check Treasury Balance
```clarity
(contract-call? .CapitalNature get-total-funds)
```

#### Verify Authorization
```clarity
(contract-call? .CapitalNature is-authorized-reviewer 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
(contract-call? .CapitalNature is-authorized-oracle 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

## Contract Functions Documentation

### Admin Functions

#### `add-reviewer`
**Permission**: Contract owner only
**Parameters**: `(reviewer principal)`
**Description**: Authorizes a principal to vote on proposals
**Returns**: `(ok true)` on success

#### `remove-reviewer`
**Permission**: Contract owner only
**Parameters**: `(reviewer principal)`
**Description**: Revokes reviewer authorization
**Returns**: `(ok true)` on success

#### `add-oracle`
**Permission**: Contract owner only
**Parameters**: `(oracle principal)`
**Description**: Authorizes a principal to verify milestones and submit impact measurements
**Returns**: `(ok true)` on success

#### `remove-oracle`
**Permission**: Contract owner only
**Parameters**: `(oracle principal)`
**Description**: Revokes oracle authorization
**Returns**: `(ok true)` on success

### Funding Functions

#### `deposit-funds`
**Permission**: Any principal
**Parameters**: `(amount uint)`
**Description**: Deposits STX tokens into the contract treasury
**Returns**: `(ok amount)` on success
**Validation**: Amount must be greater than zero

### Proposal Lifecycle Functions

#### `submit-proposal`
**Permission**: Any principal
**Parameters**:
- `(title (string-ascii 100))`
- `(description (string-ascii 500))`
- `(requested-amount uint)`
- `(total-milestones uint)`
**Description**: Creates a new proposal in SUBMITTED stage
**Returns**: `(ok proposal-id)` on success
**Validation**: Requested amount and total milestones must be greater than zero

#### `move-to-review`
**Permission**: Contract owner only
**Parameters**: `(proposal-id uint)`
**Description**: Moves proposal from SUBMITTED to UNDER-REVIEW stage
**Returns**: `(ok true)` on success
**Validation**: Proposal must be in SUBMITTED stage

#### `vote-on-proposal`
**Permission**: Authorized reviewers only
**Parameters**:
- `(proposal-id uint)`
- `(approve bool)`
**Description**: Casts a vote on a proposal under review
**Returns**: `(ok true)` on success
**Validation**: Proposal must be UNDER-REVIEW, reviewer must not have already voted

#### `finalize-voting`
**Permission**: Contract owner only
**Parameters**: `(proposal-id uint)`
**Description**: Finalizes voting and moves proposal to APPROVED or REJECTED based on thresholds
**Returns**: `(ok true)` if approved, `(ok false)` if rejected
**Validation**: Proposal must be UNDER-REVIEW

#### `activate-proposal`
**Permission**: Contract owner only
**Parameters**: `(proposal-id uint)`
**Description**: Activates an approved proposal for implementation
**Returns**: `(ok true)` on success
**Validation**: Proposal must be APPROVED, sufficient funds must be available

### Milestone Functions

#### `add-milestone`
**Permission**: Proposal creator only
**Parameters**:
- `(proposal-id uint)`
- `(milestone-id uint)`
- `(description (string-ascii 200))`
- `(required-amount uint)`
**Description**: Defines a milestone for an approved proposal
**Returns**: `(ok true)` on success
**Validation**: Proposal must be APPROVED, caller must be proposer

#### `verify-milestone`
**Permission**: Authorized oracles only
**Parameters**:
- `(proposal-id uint)`
- `(milestone-id uint)`
**Description**: Verifies that a milestone has been completed
**Returns**: `(ok true)` on success
**Validation**: Proposal must be ACTIVE, milestone must exist

### Impact Measurement Functions

#### `submit-impact-measurement`
**Permission**: Authorized oracles only
**Parameters**:
- `(proposal-id uint)`
- `(measurement-id uint)`
- `(impact-score uint)`
- `(data-hash (buff 32))`
**Description**: Submits an impact measurement for an active proposal
**Returns**: `(ok true)` on success
**Validation**: Proposal must be ACTIVE, impact score must be 0-100

### Disbursement Functions

#### `disburse-funds`
**Permission**: Contract owner only
**Parameters**:
- `(proposal-id uint)`
- `(milestone-id uint)`
- `(disbursement-id uint)`
**Description**: Releases funds for a completed milestone
**Returns**: `(ok disbursement-amount)` on success
**Validation**: Proposal must be ACTIVE, milestone must be verified, sufficient funds must be available, disbursement must not exceed requested amount
**Side Effects**: Automatically moves proposal to COMPLETED when all milestones are finished

### Read-Only Functions

#### `get-proposal`
**Parameters**: `(proposal-id uint)`
**Returns**: Proposal data structure or none

#### `get-milestone`
**Parameters**: `(proposal-id uint) (milestone-id uint)`
**Returns**: Milestone data structure or none

#### `get-impact-measurement`
**Parameters**: `(proposal-id uint) (measurement-id uint)`
**Returns**: Impact measurement data structure or none

#### `get-disbursement`
**Parameters**: `(proposal-id uint) (disbursement-id uint)`
**Returns**: Disbursement data structure or none

#### `get-total-funds`
**Returns**: `(ok uint)` - Current treasury balance

#### `get-proposal-count`
**Returns**: `(ok uint)` - Total number of proposals submitted

#### `has-voted`
**Parameters**: `(proposal-id uint) (voter principal)`
**Returns**: `(ok bool)` - Whether the voter has voted on the proposal

#### `is-authorized-reviewer`
**Parameters**: `(reviewer principal)`
**Returns**: `(ok bool)` - Whether the principal is an authorized reviewer

#### `is-authorized-oracle`
**Parameters**: `(oracle principal)`
**Returns**: `(ok bool)` - Whether the principal is an authorized oracle

#### `get-voting-status`
**Parameters**: `(proposal-id uint)`
**Returns**: Voting statistics including participation rate, approval rate, and threshold status

#### `get-proposal-progress`
**Parameters**: `(proposal-id uint)`
**Returns**: Progress metrics including milestone completion rate, disbursement rate, and impact score

## Deployment Guide

### Local Development with Clarinet

1. Install Clarinet:
```bash
curl -L https://github.com/hirosystems/clarinet/releases/download/v2.0.0/clarinet-linux-x64.tar.gz | tar xz
sudo mv clarinet /usr/local/bin/
```

2. Check the contract:
```bash
cd CapitalNature_contract
clarinet check
```

3. Run tests:
```bash
npm test
```

4. Start local development environment:
```bash
clarinet integrate
```

### Testnet Deployment

1. Configure your testnet account in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Audit the contract thoroughly
2. Prepare deployment account with sufficient STX for fees
3. Update `Clarinet.toml` with mainnet configuration
4. Deploy:
```bash
clarinet deploy --mainnet
```

5. Initialize the contract:
   - Add initial reviewers using `add-reviewer`
   - Add initial oracles using `add-oracle`
   - Deposit initial funds using `deposit-funds`

### Post-Deployment Checklist

- [ ] Verify contract deployment on explorer
- [ ] Add authorized reviewers
- [ ] Add authorized oracles
- [ ] Deposit initial treasury funds
- [ ] Test proposal submission
- [ ] Test voting mechanism
- [ ] Test milestone verification
- [ ] Test fund disbursement
- [ ] Document contract address for users

## Testing

### Run Unit Tests
```bash
cd CapitalNature_contract
npm test
```

### Run Tests with Coverage
```bash
npm run test:report
```

### Watch Mode for Development
```bash
npm run test:watch
```

### Test Coverage Areas
- Proposal submission and lifecycle management
- Multi-stage progression validation
- Voting mechanics and threshold calculations
- Authorization and access control
- Milestone verification workflows
- Impact measurement recording
- Fund disbursement logic
- Treasury management
- Read-only function accuracy

## Security Considerations

### Access Control
- **Owner Privileges**: The contract owner has significant control (adding/removing reviewers and oracles, finalizing votes, disbursing funds). Consider implementing a multi-signature owner or DAO governance for production use.
- **Reviewer Authorization**: Only authorized reviewers can vote. The owner must carefully vet reviewers to prevent malicious voting.
- **Oracle Trust**: Oracles have the power to verify milestones and impact measurements. Use reputable, independent verification services.

### Economic Security
- **Sufficient Fund Checks**: The contract validates treasury balance before activation and disbursement to prevent failed transactions.
- **Disbursement Limits**: Proposals cannot receive more than their requested amount, preventing over-funding.
- **Milestone Verification**: Funds are only released when oracles verify milestone completion, not automatically.

### Smart Contract Security
- **No Reentrancy**: Clarity's design prevents reentrancy attacks.
- **Integer Overflow**: Clarity handles integer overflow safely.
- **Stage Progression**: Strict stage validation prevents proposals from skipping stages or regressing inappropriately.
- **Vote Integrity**: The contract prevents double voting through vote tracking.

### Operational Security
- **Proposal Immutability**: Once submitted, proposal details cannot be modified. Ensure accuracy before submission.
- **Irreversible Actions**: Votes, milestone verifications, and disbursements cannot be reversed. Implement careful review processes.
- **Oracle Coordination**: Multiple oracles should be used for critical proposals to prevent single points of failure.

### Recommended Security Practices
1. **Multi-Signature Owner**: Implement multi-sig for owner operations in production
2. **Oracle Diversity**: Use multiple independent oracles for verification
3. **Gradual Rollout**: Start with small proposals to test the system
4. **Regular Audits**: Conduct periodic security audits of the contract
5. **Monitoring**: Track all contract interactions and set up alerts for unusual activity
6. **Dispute Resolution**: Establish off-chain dispute resolution mechanisms
7. **Documentation**: Maintain clear documentation of all roles and responsibilities

### Known Limitations
- String length constraints (title: 100 chars, description: 500 chars, milestone description: 200 chars)
- No built-in dispute resolution mechanism
- No proposal amendment capability after submission
- Single oracle can verify milestones (consider requiring multiple verifications)
- Owner centralization (mitigate with multi-sig or DAO governance)

## Data Structures

### Proposal
```clarity
{
  proposer: principal,
  title: (string-ascii 100),
  description: (string-ascii 500),
  requested-amount: uint,
  stage: uint,
  votes-for: uint,
  votes-against: uint,
  total-voters: uint,
  created-at: uint,
  impact-score: uint,
  disbursed-amount: uint,
  milestones-completed: uint,
  total-milestones: uint
}
```

### Milestone
```clarity
{
  description: (string-ascii 200),
  required-amount: uint,
  completed: bool,
  verified-by: (optional principal),
  completed-at: (optional uint)
}
```

### Impact Measurement
```clarity
{
  oracle: principal,
  impact-score: uint,
  timestamp: uint,
  data-hash: (buff 32)
}
```

### Disbursement
```clarity
{
  amount: uint,
  recipient: principal,
  milestone-id: uint,
  timestamp: uint,
  impact-score-at-disbursement: uint
}
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

ISC License

## Support

For questions, issues, or feature requests, please open an issue on the project repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language, enabling Bitcoin-secured sustainability financing with transparent governance and verifiable impact measurement.
