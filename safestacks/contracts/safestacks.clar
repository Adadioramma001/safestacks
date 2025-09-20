;; SafeStacks Multi-Signature Vault Contract

(define-constant ERR-NOT-GUARDIAN (err u100))
(define-constant ERR-INVALID-VAULT-TX (err u101))
(define-constant ERR-NOT-ENOUGH-APPROVALS (err u102))
(define-constant ERR-VAULT-ALREADY-SECURED (err u103))
(define-constant ERR-CANNOT-REMOVE-GUARDIAN (err u104))
(define-constant ERR-INVALID-SECURITY-THRESHOLD (err u105))
(define-constant vault-creator tx-sender)

(define-data-var security-threshold uint u2)

(define-data-var vault-guardians (list 10 principal) (list))
(define-data-var vault-operation-count uint u0)

;; Add a new map for tracking daily withdrawal limits
(define-map daily-withdrawal-limits principal uint)

;; Add a map to track daily accumulated withdrawals
(define-map daily-withdrawal-tracker 
  { 
    guardian: principal, 
    timestamp: uint 
  } 
  uint
)

;; Add secured withdrawal capability with time delays
(define-map secured-withdrawals
  uint
  {
    beneficiary: principal,
    withdrawal-amount: uint,
    unlock-block: uint,
    secured: bool
  }
)

;; Vault operation structure
(define-map vault-operations 
  uint 
  {
    beneficiary: principal, 
    withdrawal-amount: uint, 
    guardian-approvals: (list 10 principal),
    completed: bool
  }
)

;; Check if an account is a vault guardian
(define-private (is-vault-guardian (account principal))
  (is-some (index-of (var-get vault-guardians) account))
)

;; Read-only functions for vault information
(define-read-only (get-vault-operation (operation-id uint))
  (map-get? vault-operations operation-id)
)

(define-read-only (get-vault-guardians)
  (var-get vault-guardians)
)

(define-read-only (get-security-threshold)
  (var-get security-threshold)
)

;; Read-only function to check if an account is a vault guardian
(define-read-only (is-safestacks-guardian (account principal))
  (is-vault-guardian account)
)

;; Initialize the SafeStacks vault
(define-public (initialize-safestacks-vault (vault-guardian-list (list 10 principal)) (approval-threshold uint))
  (begin
    (asserts! (is-eq tx-sender vault-creator) ERR-NOT-GUARDIAN)
    (asserts! (> approval-threshold u0) ERR-NOT-GUARDIAN)
    (var-set vault-guardians vault-guardian-list)
    (var-set security-threshold approval-threshold)
    (ok true)
  )
)

;; Function to set daily withdrawal limit for a guardian
(define-public (set-daily-withdrawal-limit 
  (guardian principal) 
  (limit uint)
)
  (begin
    (asserts! (is-vault-guardian tx-sender) ERR-NOT-GUARDIAN)
    (map-set daily-withdrawal-limits guardian limit)
    (ok true)
  )
)

;; Function to add a new vault guardian
(define-public (add-vault-guardian (new-guardian principal))
  (let 
    (
      (current-guardians (var-get vault-guardians))
    )
    (asserts! (is-vault-guardian tx-sender) ERR-NOT-GUARDIAN)
    (asserts! 
      (is-none (index-of current-guardians new-guardian)) 
      ERR-INVALID-VAULT-TX
    )

    (var-set vault-guardians 
      (unwrap-panic 
        (as-max-len? (append current-guardians new-guardian) u10)
      )
    )
    (ok true)
  )
)

;; Variable to track current vault block height
(define-data-var vault-block-height uint u0)

;; Function to increment vault block height
(define-public (increment-vault-block-height)
    (begin
        (var-set vault-block-height 
            (+ (var-get vault-block-height) u1)
        )
        (ok true)
    )
)

;; Function to get current vault block height
(define-read-only (get-vault-block-height)
    (var-get vault-block-height)
)

;; Function to manually set vault block height (useful for testing or initialization)
(define-public (set-vault-block-height (new-height uint))
    (begin
        (var-set vault-block-height new-height)
        (ok true)
    )
)

;; Propose a new vault operation
(define-public (propose-vault-operation (beneficiary principal) (withdrawal-amount uint))
  (let 
    (
      (operation-id (var-get vault-operation-count))
      (new-operation {
        beneficiary: beneficiary, 
        withdrawal-amount: withdrawal-amount, 
        guardian-approvals: (list tx-sender), 
        completed: false
      })
    )
    (asserts! (is-vault-guardian tx-sender) ERR-NOT-GUARDIAN)
    (map-set vault-operations operation-id new-operation)
    (var-set vault-operation-count (+ operation-id u1))
    (ok operation-id)
  )
)

;; Approve a vault operation
(define-public (approve-vault-operation (operation-id uint))
  (let 
    (
      (vault-op (unwrap! (map-get? vault-operations operation-id) ERR-INVALID-VAULT-TX))
      (updated-operation (merge vault-op {
        guardian-approvals: (if (is-vault-guardian tx-sender)
                        (unwrap-panic (as-max-len? (append (get guardian-approvals vault-op) tx-sender) u10))
                        (get guardian-approvals vault-op))
      }))
    )
    (asserts! (is-vault-guardian tx-sender) ERR-NOT-GUARDIAN)
    (map-set vault-operations operation-id updated-operation)
    (ok true)
  )
)

;; Execute a vault operation
(define-public (execute-vault-operation (operation-id uint))
  (let 
    (
      (vault-op (unwrap! (map-get? vault-operations operation-id) ERR-INVALID-VAULT-TX))
    )
    (asserts! (is-vault-guardian tx-sender) ERR-NOT-GUARDIAN)
    (asserts! (not (get completed vault-op)) ERR-INVALID-VAULT-TX)
    (asserts! 
      (>= (len (get guardian-approvals vault-op)) (var-get security-threshold)) 
      ERR-NOT-ENOUGH-APPROVALS
    )

    ;; Transfer STX and mark vault operation as completed
    (try! (stx-transfer? 
      (get withdrawal-amount vault-op) 
      tx-sender 
      (get beneficiary vault-op)
    ))

    (map-set vault-operations operation-id 
      (merge vault-op {completed: true})
    )
    (ok true)
  )
)

;; Create a secured withdrawal with time delay
(define-public (create-secured-withdrawal 
  (beneficiary principal) 
  (withdrawal-amount uint) 
  (security-delay uint)
)
  (let 
    (
      (operation-id (var-get vault-operation-count))
      (unlock-block (+ (var-get vault-block-height) security-delay))
    )
    (asserts! (is-vault-guardian tx-sender) ERR-NOT-GUARDIAN)

    (map-set secured-withdrawals operation-id {
      beneficiary: beneficiary,
      withdrawal-amount: withdrawal-amount,
      unlock-block: unlock-block,
      secured: false
    })

    (var-set vault-operation-count (+ operation-id u1))
    (ok operation-id)
  )
)

;; Secure the withdrawal for later execution
(define-public (secure-withdrawal (operation-id uint))
  (let 
    (
      (withdrawal 
        (unwrap! 
          (map-get? secured-withdrawals operation-id) 
          ERR-INVALID-VAULT-TX
        )
      )
    )
    (asserts! (is-vault-guardian tx-sender) ERR-NOT-GUARDIAN)

    (map-set secured-withdrawals operation-id 
      (merge withdrawal { secured: true })
    )
    (ok true)
  )
)

;; Execute secured withdrawal
(define-public (execute-secured-withdrawal (operation-id uint))
  (let 
    (
      (withdrawal 
        (unwrap! 
          (map-get? secured-withdrawals operation-id) 
          ERR-INVALID-VAULT-TX
        )
      )
    )
    ;; Check if withdrawal is secured and time delay has passed
    (asserts! (get secured withdrawal) ERR-INVALID-VAULT-TX)
    (asserts! 
      (>= (var-get vault-block-height) (get unlock-block withdrawal)) 
      ERR-INVALID-VAULT-TX
    )

    ;; Transfer funds securely
    (try! 
      (stx-transfer? 
        (get withdrawal-amount withdrawal) 
        tx-sender 
        (get beneficiary withdrawal)
      )
    )

    (ok true)
  )
)

;; Additional read-only functions for SafeStacks features
(define-read-only (get-daily-withdrawal-limit (guardian principal))
  (map-get? daily-withdrawal-limits guardian)
)

(define-read-only (get-secured-withdrawal (operation-id uint))
  (map-get? secured-withdrawals operation-id)
)