;; title: CapitalNature
;; version: 1.0.0
;; summary: Natural capital allocation protocol for sustainability initiative financing
;; description: Multi-stage proposal review system with impact measurement oracles and transparent fund disbursement

;; ========================================
;; Constants
;; ========================================

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u101))
(define-constant ERR-INVALID-STAGE (err u102))
(define-constant ERR-INSUFFICIENT-FUNDS (err u103))
(define-constant ERR-ALREADY-VOTED (err u104))
(define-constant ERR-PROPOSAL-CLOSED (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-NOT-ORACLE (err u107))
(define-constant ERR-INVALID-IMPACT-SCORE (err u108))
(define-constant ERR-DISBURSEMENT-FAILED (err u109))
(define-constant ERR-MILESTONE-NOT-REACHED (err u110))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Proposal stages
(define-constant STAGE-SUBMITTED u1)
(define-constant STAGE-UNDER-REVIEW u2)
(define-constant STAGE-APPROVED u3)
(define-constant STAGE-ACTIVE u4)
(define-constant STAGE-COMPLETED u5)
(define-constant STAGE-REJECTED u6)

;; Voting thresholds
(define-constant APPROVAL-THRESHOLD u60) ;; 60% approval needed
(define-constant QUORUM-THRESHOLD u30) ;; 30% participation needed

;; ========================================
;; Data Variables
;; ========================================

(define-data-var proposal-counter uint u0)
(define-data-var total-funds uint u0)
(define-data-var reviewer-count uint u0)

;; ========================================
;; Data Maps
;; ========================================

;; Proposals
(define-map proposals
    uint ;; proposal-id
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
)

;; Reviewers (authorized to vote on proposals)
(define-map reviewers principal bool)

;; Voter tracking (proposal-id -> voter -> has-voted)
(define-map votes {proposal-id: uint, voter: principal} bool)

;; Oracle registry (authorized to submit impact measurements)
(define-map oracles principal bool)

;; Impact measurements
(define-map impact-measurements
    {proposal-id: uint, measurement-id: uint}
    {
        oracle: principal,
        impact-score: uint, ;; 0-100 score
        timestamp: uint,
        data-hash: (buff 32) ;; hash of off-chain impact data
    }
)

;; Milestone tracking
(define-map milestones
    {proposal-id: uint, milestone-id: uint}
    {
        description: (string-ascii 200),
        required-amount: uint,
        completed: bool,
        verified-by: (optional principal),
        completed-at: (optional uint)
    }
)

;; Disbursement history
(define-map disbursements
    {proposal-id: uint, disbursement-id: uint}
    {
        amount: uint,
        recipient: principal,
        milestone-id: uint,
        timestamp: uint,
        impact-score-at-disbursement: uint
    }
)

;; ========================================
;; Authorization Functions
;; ========================================

(define-private (is-contract-owner)
    (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-reviewer (reviewer principal))
    (default-to false (map-get? reviewers reviewer))
)

(define-private (is-oracle (oracle principal))
    (default-to false (map-get? oracles oracle))
)

;; ========================================
;; Admin Functions
;; ========================================

(define-public (add-reviewer (reviewer principal))
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (map-set reviewers reviewer true)
        (var-set reviewer-count (+ (var-get reviewer-count) u1))
        (ok true)
    )
)

(define-public (remove-reviewer (reviewer principal))
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (map-delete reviewers reviewer)
        (var-set reviewer-count (- (var-get reviewer-count) u1))
        (ok true)
    )
)

(define-public (add-oracle (oracle principal))
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (map-set oracles oracle true)
        (ok true)
    )
)

(define-public (remove-oracle (oracle principal))
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (map-delete oracles oracle)
        (ok true)
    )
)

;; ========================================
;; Funding Functions
;; ========================================

(define-public (deposit-funds (amount uint))
    (begin
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set total-funds (+ (var-get total-funds) amount))
        (ok amount)
    )
)

;; ========================================
;; Proposal Functions
;; ========================================

(define-public (submit-proposal
    (title (string-ascii 100))
    (description (string-ascii 500))
    (requested-amount uint)
    (total-milestones uint))
    (let
        (
            (proposal-id (+ (var-get proposal-counter) u1))
        )
        (asserts! (> requested-amount u0) ERR-INVALID-AMOUNT)
        (asserts! (> total-milestones u0) ERR-INVALID-AMOUNT)

        (map-set proposals proposal-id {
            proposer: tx-sender,
            title: title,
            description: description,
            requested-amount: requested-amount,
            stage: STAGE-SUBMITTED,
            votes-for: u0,
            votes-against: u0,
            total-voters: u0,
            created-at: stacks-block-height,
            impact-score: u0,
            disbursed-amount: u0,
            milestones-completed: u0,
            total-milestones: total-milestones
        })

        (var-set proposal-counter proposal-id)
        (ok proposal-id)
    )
)

(define-public (move-to-review (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
        )
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get stage proposal) STAGE-SUBMITTED) ERR-INVALID-STAGE)

        (map-set proposals proposal-id (merge proposal {stage: STAGE-UNDER-REVIEW}))
        (ok true)
    )
)

;; ========================================
;; Voting Functions
;; ========================================

(define-public (vote-on-proposal (proposal-id uint) (approve bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
            (voter-key {proposal-id: proposal-id, voter: tx-sender})
            (has-voted (default-to false (map-get? votes voter-key)))
        )
        (asserts! (is-reviewer tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get stage proposal) STAGE-UNDER-REVIEW) ERR-INVALID-STAGE)
        (asserts! (not has-voted) ERR-ALREADY-VOTED)

        ;; Record vote
        (map-set votes voter-key true)

        ;; Update proposal votes
        (if approve
            (map-set proposals proposal-id
                (merge proposal {
                    votes-for: (+ (get votes-for proposal) u1),
                    total-voters: (+ (get total-voters proposal) u1)
                })
            )
            (map-set proposals proposal-id
                (merge proposal {
                    votes-against: (+ (get votes-against proposal) u1),
                    total-voters: (+ (get total-voters proposal) u1)
                })
            )
        )

        (ok true)
    )
)

(define-public (finalize-voting (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
            (total-reviewers (var-get reviewer-count))
            (participation-rate (/ (* (get total-voters proposal) u100) total-reviewers))
            (approval-rate (if (> (get total-voters proposal) u0)
                (/ (* (get votes-for proposal) u100) (get total-voters proposal))
                u0))
        )
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get stage proposal) STAGE-UNDER-REVIEW) ERR-INVALID-STAGE)

        ;; Check if quorum and approval threshold met
        (if (and
                (>= participation-rate QUORUM-THRESHOLD)
                (>= approval-rate APPROVAL-THRESHOLD))
            (begin
                (map-set proposals proposal-id (merge proposal {stage: STAGE-APPROVED}))
                (ok true)
            )
            (begin
                (map-set proposals proposal-id (merge proposal {stage: STAGE-REJECTED}))
                (ok false)
            )
        )
    )
)

(define-public (activate-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
        )
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get stage proposal) STAGE-APPROVED) ERR-INVALID-STAGE)
        (asserts! (>= (var-get total-funds) (get requested-amount proposal)) ERR-INSUFFICIENT-FUNDS)

        (map-set proposals proposal-id (merge proposal {stage: STAGE-ACTIVE}))
        (ok true)
    )
)

;; ========================================
;; Milestone Functions
;; ========================================

(define-public (add-milestone
    (proposal-id uint)
    (milestone-id uint)
    (description (string-ascii 200))
    (required-amount uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender (get proposer proposal)) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get stage proposal) STAGE-APPROVED) ERR-INVALID-STAGE)

        (map-set milestones {proposal-id: proposal-id, milestone-id: milestone-id} {
            description: description,
            required-amount: required-amount,
            completed: false,
            verified-by: none,
            completed-at: none
        })
        (ok true)
    )
)

(define-public (verify-milestone (proposal-id uint) (milestone-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
            (milestone (unwrap! (map-get? milestones {proposal-id: proposal-id, milestone-id: milestone-id}) ERR-MILESTONE-NOT-REACHED))
        )
        (asserts! (is-oracle tx-sender) ERR-NOT-ORACLE)
        (asserts! (is-eq (get stage proposal) STAGE-ACTIVE) ERR-INVALID-STAGE)

        (map-set milestones {proposal-id: proposal-id, milestone-id: milestone-id}
            (merge milestone {
                completed: true,
                verified-by: (some tx-sender),
                completed-at: (some stacks-block-height)
            })
        )

        (map-set proposals proposal-id
            (merge proposal {
                milestones-completed: (+ (get milestones-completed proposal) u1)
            })
        )

        (ok true)
    )
)

;; ========================================
;; Impact Measurement Functions
;; ========================================

(define-public (submit-impact-measurement
    (proposal-id uint)
    (measurement-id uint)
    (impact-score uint)
    (data-hash (buff 32)))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
        )
        (asserts! (is-oracle tx-sender) ERR-NOT-ORACLE)
        (asserts! (is-eq (get stage proposal) STAGE-ACTIVE) ERR-INVALID-STAGE)
        (asserts! (<= impact-score u100) ERR-INVALID-IMPACT-SCORE)

        (map-set impact-measurements
            {proposal-id: proposal-id, measurement-id: measurement-id}
            {
                oracle: tx-sender,
                impact-score: impact-score,
                timestamp: stacks-block-height,
                data-hash: data-hash
            }
        )

        ;; Update proposal's impact score
        (map-set proposals proposal-id
            (merge proposal {impact-score: impact-score})
        )

        (ok true)
    )
)

;; ========================================
;; Disbursement Functions
;; ========================================

(define-public (disburse-funds
    (proposal-id uint)
    (milestone-id uint)
    (disbursement-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
            (milestone (unwrap! (map-get? milestones {proposal-id: proposal-id, milestone-id: milestone-id}) ERR-MILESTONE-NOT-REACHED))
            (disbursement-amount (get required-amount milestone))
        )
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get stage proposal) STAGE-ACTIVE) ERR-INVALID-STAGE)
        (asserts! (get completed milestone) ERR-MILESTONE-NOT-REACHED)
        (asserts! (<= (+ (get disbursed-amount proposal) disbursement-amount) (get requested-amount proposal)) ERR-INSUFFICIENT-FUNDS)
        (asserts! (>= (var-get total-funds) disbursement-amount) ERR-INSUFFICIENT-FUNDS)

        ;; Transfer funds to proposer
        (try! (as-contract (stx-transfer? disbursement-amount tx-sender (get proposer proposal))))

        ;; Record disbursement
        (map-set disbursements
            {proposal-id: proposal-id, disbursement-id: disbursement-id}
            {
                amount: disbursement-amount,
                recipient: (get proposer proposal),
                milestone-id: milestone-id,
                timestamp: stacks-block-height,
                impact-score-at-disbursement: (get impact-score proposal)
            }
        )

        ;; Update totals
        (var-set total-funds (- (var-get total-funds) disbursement-amount))
        (map-set proposals proposal-id
            (merge proposal {
                disbursed-amount: (+ (get disbursed-amount proposal) disbursement-amount)
            })
        )

        ;; Check if all milestones completed
        (if (is-eq (get milestones-completed proposal) (get total-milestones proposal))
            (map-set proposals proposal-id (merge proposal {stage: STAGE-COMPLETED}))
            true
        )

        (ok disbursement-amount)
    )
)

;; ========================================
;; Read-Only Functions
;; ========================================

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (get-milestone (proposal-id uint) (milestone-id uint))
    (map-get? milestones {proposal-id: proposal-id, milestone-id: milestone-id})
)

(define-read-only (get-impact-measurement (proposal-id uint) (measurement-id uint))
    (map-get? impact-measurements {proposal-id: proposal-id, measurement-id: measurement-id})
)

(define-read-only (get-disbursement (proposal-id uint) (disbursement-id uint))
    (map-get? disbursements {proposal-id: proposal-id, disbursement-id: disbursement-id})
)

(define-read-only (get-total-funds)
    (ok (var-get total-funds))
)

(define-read-only (get-proposal-count)
    (ok (var-get proposal-counter))
)

(define-read-only (has-voted (proposal-id uint) (voter principal))
    (ok (default-to false (map-get? votes {proposal-id: proposal-id, voter: voter})))
)

(define-read-only (is-authorized-reviewer (reviewer principal))
    (ok (is-reviewer reviewer))
)

(define-read-only (is-authorized-oracle (oracle principal))
    (ok (is-oracle oracle))
)

(define-read-only (get-voting-status (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
            (total-reviewers (var-get reviewer-count))
            (participation-rate (if (> total-reviewers u0)
                (/ (* (get total-voters proposal) u100) total-reviewers)
                u0))
            (approval-rate (if (> (get total-voters proposal) u0)
                (/ (* (get votes-for proposal) u100) (get total-voters proposal))
                u0))
        )
        (ok {
            votes-for: (get votes-for proposal),
            votes-against: (get votes-against proposal),
            total-voters: (get total-voters proposal),
            participation-rate: participation-rate,
            approval-rate: approval-rate,
            meets-quorum: (>= participation-rate QUORUM-THRESHOLD),
            meets-approval: (>= approval-rate APPROVAL-THRESHOLD)
        })
    )
)

(define-read-only (get-proposal-progress (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
            (completion-rate (if (> (get total-milestones proposal) u0)
                (/ (* (get milestones-completed proposal) u100) (get total-milestones proposal))
                u0))
            (disbursement-rate (if (> (get requested-amount proposal) u0)
                (/ (* (get disbursed-amount proposal) u100) (get requested-amount proposal))
                u0))
        )
        (ok {
            milestones-completed: (get milestones-completed proposal),
            total-milestones: (get total-milestones proposal),
            completion-rate: completion-rate,
            disbursed-amount: (get disbursed-amount proposal),
            requested-amount: (get requested-amount proposal),
            disbursement-rate: disbursement-rate,
            impact-score: (get impact-score proposal),
            stage: (get stage proposal)
        })
    )
)
