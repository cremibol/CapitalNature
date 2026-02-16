# CapitalNature Smart Contract

## Overview
CapitalNature is a natural capital allocation protocol for sustainability initiative financing built on the Stacks blockchain using Clarity.

## Key Features

### 1. Multi-Stage Proposal Review System
- **Submission Stage**: Anyone can submit sustainability proposals
- **Review Stage**: Authorized reviewers vote on proposals
- **Approval/Rejection**: Based on quorum (30%) and approval threshold (60%)
- **Active Stage**: Approved proposals become active for implementation
- **Completion Stage**: Proposals complete when all milestones are achieved

### 2. Impact Measurement Oracles
- Authorized oracles can submit impact measurements (0-100 score)
- Impact scores are recorded with cryptographic data hashes
- Transparent tracking of environmental/sustainability impact
- Impact scores are recorded at each disbursement

### 3. Transparent Fund Disbursement
- Milestone-based funding release
- Funds only disbursed when milestones are verified by oracles
- Complete audit trail of all disbursements
- Automatic completion when all milestones are met

## Contract Components

### Proposal Lifecycle
1. **Submit Proposal** → Submit with title, description, requested amount, and milestone count
2. **Move to Review** → Contract owner initiates review process
3. **Voting** → Reviewers cast votes (approve/reject)
4. **Finalize Voting** → Check quorum and approval thresholds
5. **Activate** → Move approved proposals to active status
6. **Milestone Completion** → Oracles verify milestone achievements
7. **Fund Disbursement** → Release funds for completed milestones
8. **Completion** → Proposal marked complete when all milestones done

### Authorization Roles
- **Contract Owner**: Admin who manages reviewers, oracles, and finalizes votes
- **Reviewers**: Authorized to vote on proposals in review stage
- **Oracles**: Authorized to verify milestones and submit impact measurements
- **Proposers**: Anyone can submit proposals

### Core Functions

#### Admin Functions
- `add-reviewer` / `remove-reviewer` - Manage reviewer authorization
- `add-oracle` / `remove-oracle` - Manage oracle authorization

#### Funding Functions
- `deposit-funds` - Add STX to the contract treasury

#### Proposal Functions
- `submit-proposal` - Create new sustainability proposal
- `move-to-review` - Initiate review process
- `vote-on-proposal` - Cast vote (reviewers only)
- `finalize-voting` - Complete voting and determine outcome
- `activate-proposal` - Activate approved proposal

#### Milestone Functions
- `add-milestone` - Define milestone for a proposal
- `verify-milestone` - Oracle verifies milestone completion

#### Impact Measurement
- `submit-impact-measurement` - Oracle submits impact score and data hash

#### Disbursement
- `disburse-funds` - Release funds for completed milestone

#### Read-Only Functions
- `get-proposal` - Retrieve proposal details
- `get-milestone` - Get milestone information
- `get-impact-measurement` - View impact measurement data
- `get-disbursement` - Review disbursement history
- `get-voting-status` - Check voting progress and thresholds
- `get-proposal-progress` - View milestone and funding progress
- `get-total-funds` - Check available treasury funds

## Data Structures

### Proposals
- Proposer, title, description
- Requested amount, stage, voting data
- Impact scores, disbursement tracking
- Milestone completion tracking

### Milestones
- Description, required amount
- Completion status, verification data
- Oracle verification and timestamp

### Impact Measurements
- Oracle address, impact score (0-100)
- Timestamp, data hash for off-chain verification

### Disbursements
- Amount, recipient, related milestone
- Timestamp, impact score at disbursement time

## Governance Parameters
- **Approval Threshold**: 60% of votes must be in favor
- **Quorum Threshold**: 30% of reviewers must participate
- **Impact Score Range**: 0-100

## Compilation Status
✅ Contract successfully compiled with Clarinet
⚠️ 14 informational warnings (standard for user input handling)

## Next Steps
1. Install dependencies: `npm install`
2. Run tests: `npm test`
3. Deploy to Stacks blockchain when ready
