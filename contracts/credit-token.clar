;; CreditToken.clar
;; SIP-010 Fungible Token for Hydropower Credits
;; This contract implements a fungible token representing hydropower credits.
;; It includes advanced features like minting with metadata, burning for retirement,
;; admin controls, pausing, minter management, and event emissions for traceability.

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PAUSED (err u101))
(define-constant ERR_INVALID_AMOUNT (err u102))
(define-constant ERR_INVALID_RECIPIENT (err u103))
(define-constant ERR_INVALID_MINTER (err u104))
(define-constant ERR_ALREADY_REGISTERED (err u105))
(define-constant ERR_METADATA_TOO_LONG (err u106))
(define-constant ERR_TRANSFER_FAILED (err u107))
(define-constant ERR_BURN_FAILED (err u108))
(define-constant ERR_NOT_OWNER (err u109))
(define-constant ERR_INSUFFICIENT_BALANCE (err u110))
(define-constant MAX_METADATA_LEN u500)

;; Data Variables
(define-data-var token-name (string-ascii 32) "HydroCredit")
(define-data-var token-symbol (string-ascii 10) "HYDRO")
(define-data-var token-decimals uint u6) ;; 6 decimals for fractional credits
(define-data-var total-supply uint u0)
(define-data-var contract-paused bool false)
(define-data-var admin principal CONTRACT_OWNER)

;; Data Maps
(define-map balances principal uint)
(define-map allowances { owner: principal, spender: principal } uint)
(define-map minters principal bool)
(define-map mint-records uint { amount: uint, recipient: principal, metadata: (string-utf8 500), timestamp: uint })

;; Private counter for mint records
(define-data-var mint-counter uint u0)

;; Traits
(define-trait ft-trait
  (
    (transfer (uint principal principal (optional (buff 34))) (response bool uint))
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 10) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
    (get-token-uri () (response (optional (string-ascii 256)) uint))
  )
)

;; Events (using print for logging in Clarity)
(define-private (emit-event (event-name (string-ascii 32)) (details (tuple (key (string-ascii 32)) (value (string-ascii 32)))))
  (print { event: event-name, details: details })
)

;; Admin Functions
(define-public (set-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR_UNAUTHORIZED)
    (var-set admin new-admin)
    (emit-event "admin-changed" { key: "new-admin", value: (unwrap-panic (principal-destruct? new-admin)) })
    (ok true)
  )
)

(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR_UNAUTHORIZED)
    (var-set contract-paused true)
    (emit-event "contract-paused" { key: "status", value: "paused" })
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR_UNAUTHORIZED)
    (var-set contract-paused false)
    (emit-event "contract-unpaused" { key: "status", value: "active" })
    (ok true)
  )
)

(define-public (add-minter (minter principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? minters minter)) ERR_ALREADY_REGISTERED)
    (map-set minters minter true)
    (emit-event "minter-added" { key: "minter", value: (unwrap-panic (principal-destruct? minter)) })
    (ok true)
  )
)

(define-public (remove-minter (minter principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR_UNAUTHORIZED)
    (map-set minters minter false)
    (emit-event "minter-removed" { key: "minter", value: (unwrap-panic (principal-destruct? minter)) })
    (ok true)
  )
)

;; Mint Function with Metadata
(define-public (mint (amount uint) (recipient principal) (metadata (string-utf8 500)))
  (let
    (
      (current-total (var-get total-supply))
      (current-balance (default-to u0 (map-get? balances recipient)))
    )
    (asserts! (not (var-get contract-paused)) ERR_PAUSED)
    (asserts! (is-some (map-get? minters tx-sender)) ERR_INVALID_MINTER)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (not (is-eq recipient CONTRACT_OWNER)) ERR_INVALID_RECIPIENT) ;; Prevent mint to owner for safety
    (asserts! (<= (len metadata) MAX_METADATA_LEN) ERR_METADATA_TOO_LONG)
    (map-set balances recipient (+ current-balance amount))
    (var-set total-supply (+ current-total amount))
    (let ((token-id (+ (var-get mint-counter) u1)))
      (map-set mint-records token-id { amount: amount, recipient: recipient, metadata: metadata, timestamp: block-height })
      (var-set mint-counter token-id)
      (emit-event "mint" { key: "token-id", value: (int-to-ascii token-id) })
    )
    (ok true)
  )
)

;; Transfer Function (SIP-010 compliant)
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (not (var-get contract-paused)) ERR_PAUSED)
    (asserts! (is-eq tx-sender sender) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (not (is-eq recipient CONTRACT_OWNER)) ERR_INVALID_RECIPIENT)
    (try! (transfer-internal amount sender recipient))
    (emit-event "transfer" { key: "amount", value: (int-to-ascii amount) })
    (ok true)
  )
)

(define-private (transfer-internal (amount uint) (sender principal) (recipient principal))
  (let
    (
      (sender-balance (default-to u0 (map-get? balances sender)))
      (recipient-balance (default-to u0 (map-get? balances recipient)))
    )
    (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
    (map-set balances sender (- sender-balance amount))
    (map-set balances recipient (+ recipient-balance amount))
    (ok true)
  )
)

;; Allowance Functions for Approved Transfers
(define-public (approve (spender principal) (amount uint))
  (begin
    (map-set allowances { owner: tx-sender, spender: spender } amount)
    (emit-event "approval" { key: "amount", value: (int-to-ascii amount) })
    (ok true)
  )
)

(define-public (transfer-from (owner principal) (recipient principal) (amount uint))
  (let
    (
      (allowance (default-to u0 (map-get? allowances { owner: owner, spender: tx-sender })))
    )
    (asserts! (not (var-get contract-paused)) ERR_PAUSED)
    (asserts! (>= allowance amount) ERR_UNAUTHORIZED)
    (try! (transfer-internal amount owner recipient))
    (map-set allowances { owner: owner, spender: tx-sender } (- allowance amount))
    (emit-event "transfer-from" { key: "amount", value: (int-to-ascii amount) })
    (ok true)
  )
)

;; Burn Function for Retiring Credits
(define-public (burn (amount uint))
  (let
    (
      (current-balance (default-to u0 (map-get? balances tx-sender)))
      (current-total (var-get total-supply))
    )
    (asserts! (not (var-get contract-paused)) ERR_PAUSED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (>= current-balance amount) ERR_INSUFFICIENT_BALANCE)
    (map-set balances tx-sender (- current-balance amount))
    (var-set total-supply (- current-total amount))
    (emit-event "burn" { key: "amount", value: (int-to-ascii amount) })
    (ok true)
  )
)

;; Read-Only Functions (SIP-010)
(define-read-only (get-name)
  (ok (var-get token-name))
)

(define-read-only (get-symbol)
  (ok (var-get token-symbol))
)

(define-read-only (get-decimals)
  (ok (var-get token-decimals))
)

(define-read-only (get-balance (account principal))
  (ok (default-to u0 (map-get? balances account)))
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-read-only (get-token-uri)
  (ok none)
)

(define-read-only (is-minter (account principal))
  (ok (default-to false (map-get? minters account)))
)

(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

(define-read-only (get-mint-record (token-id uint))
  (ok (map-get? mint-records token-id))
)

(define-read-only (get-allowance (owner principal) (spender principal))
  (ok (default-to u0 (map-get? allowances { owner: owner, spender: spender })))
)

;; Initialize minters (add deployer as initial minter)
(map-set minters CONTRACT_OWNER true)