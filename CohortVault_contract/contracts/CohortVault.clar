;; title: CohortVault
;; version: 1.0.0
;; summary: Demographic-indexed synthetic protocol for tracking population aging and generational wealth
;; description: This contract enables tokenized exposure to age cohort economic patterns,
;;              tracking wealth transfers, demographic shifts, and cohort-specific metrics

;; traits
;;

;; token definitions
;; SIP-010 fungible token for cohort shares
(define-fungible-token cohort-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-cohort (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-cohort-exists (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-transfer-failed (err u107))

;; Define age cohort ranges
(define-constant cohort-gen-z u1)      ;; Born 1997-2012 (ages 12-27)
(define-constant cohort-millennial u2)  ;; Born 1981-1996 (ages 28-43)
(define-constant cohort-gen-x u3)      ;; Born 1965-1980 (ages 44-59)
(define-constant cohort-boomer u4)     ;; Born 1946-1964 (ages 60-78)
(define-constant cohort-silent u5)     ;; Born 1928-1945 (ages 79+)

;; data vars
;;
(define-data-var total-cohorts uint u0)
(define-data-var protocol-paused bool false)
(define-data-var total-wealth-tracked uint u0)

;; data maps
;;

;; Track cohort metadata and economic data
(define-map cohorts
  { cohort-id: uint }
  {
    name: (string-ascii 50),
    birth-year-start: uint,
    birth-year-end: uint,
    total-wealth: uint,
    population-size: uint,
    wealth-per-capita: uint,
    active: bool,
    created-at: uint
  }
)

;; Track user positions in specific cohorts
(define-map user-positions
  { user: principal, cohort-id: uint }
  {
    shares: uint,
    entry-wealth-index: uint,
    total-invested: uint,
    last-updated: uint
  }
)

;; Track wealth transfers between cohorts
(define-map wealth-transfers
  { from-cohort: uint, to-cohort: uint }
  {
    total-transferred: uint,
    transfer-count: uint,
    last-transfer-block: uint
  }
)

;; Track cohort performance metrics
(define-map cohort-metrics
  { cohort-id: uint, metric-period: uint }
  {
    wealth-growth: int,
    population-change: int,
    net-transfers: int,
    recorded-at: uint
  }
)

;; Track user balances
(define-map token-balances
  { user: principal }
  { balance: uint }
)

;; public functions
;;

;; Initialize a new age cohort
(define-public (create-cohort (cohort-id uint) (name (string-ascii 50))
                              (birth-year-start uint) (birth-year-end uint)
                              (population-size uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? cohorts { cohort-id: cohort-id })) err-cohort-exists)
    (asserts! (< birth-year-start birth-year-end) err-invalid-cohort)

    (map-set cohorts
      { cohort-id: cohort-id }
      {
        name: name,
        birth-year-start: birth-year-start,
        birth-year-end: birth-year-end,
        total-wealth: u0,
        population-size: population-size,
        wealth-per-capita: u0,
        active: true,
        created-at: stacks-block-height
      }
    )

    (var-set total-cohorts (+ (var-get total-cohorts) u1))
    (ok cohort-id)
  )
)

;; Update cohort wealth data (oracle or admin function)
(define-public (update-cohort-wealth (cohort-id uint) (new-wealth uint))
  (let
    (
      (cohort (unwrap! (map-get? cohorts { cohort-id: cohort-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get active cohort) err-invalid-cohort)

    (let
      (
        (population (get population-size cohort))
        (wealth-per-cap (if (> population u0) (/ new-wealth population) u0))
      )
      (map-set cohorts
        { cohort-id: cohort-id }
        (merge cohort {
          total-wealth: new-wealth,
          wealth-per-capita: wealth-per-cap
        })
      )

      (var-set total-wealth-tracked
        (+ (- (var-get total-wealth-tracked) (get total-wealth cohort)) new-wealth))

      (ok new-wealth)
    )
  )
)

;; Invest in a specific cohort (mint cohort tokens)
(define-public (invest-in-cohort (cohort-id uint) (amount uint))
  (let
    (
      (cohort (unwrap! (map-get? cohorts { cohort-id: cohort-id }) err-not-found))
      (current-position (default-to
        { shares: u0, entry-wealth-index: u0, total-invested: u0, last-updated: u0 }
        (map-get? user-positions { user: tx-sender, cohort-id: cohort-id })
      ))
    )
    (asserts! (not (var-get protocol-paused)) err-unauthorized)
    (asserts! (get active cohort) err-invalid-cohort)
    (asserts! (> amount u0) err-invalid-amount)

    ;; Mint cohort tokens to user
    (try! (ft-mint? cohort-token amount tx-sender))

    ;; Update user position
    (map-set user-positions
      { user: tx-sender, cohort-id: cohort-id }
      {
        shares: (+ (get shares current-position) amount),
        entry-wealth-index: (get wealth-per-capita cohort),
        total-invested: (+ (get total-invested current-position) amount),
        last-updated: stacks-block-height
      }
    )

    (ok amount)
  )
)

;; Withdraw from cohort position (burn cohort tokens)
(define-public (withdraw-from-cohort (cohort-id uint) (amount uint))
  (let
    (
      (cohort (unwrap! (map-get? cohorts { cohort-id: cohort-id }) err-not-found))
      (position (unwrap! (map-get? user-positions { user: tx-sender, cohort-id: cohort-id })
                         err-not-found))
    )
    (asserts! (>= (get shares position) amount) err-insufficient-balance)
    (asserts! (> amount u0) err-invalid-amount)

    ;; Burn cohort tokens
    (try! (ft-burn? cohort-token amount tx-sender))

    ;; Update position
    (map-set user-positions
      { user: tx-sender, cohort-id: cohort-id }
      (merge position {
        shares: (- (get shares position) amount),
        last-updated: stacks-block-height
      })
    )

    (ok amount)
  )
)

;; Record wealth transfer between cohorts (inheritance, gifts, etc.)
(define-public (record-wealth-transfer (from-cohort uint) (to-cohort uint) (amount uint))
  (let
    (
      (from-data (unwrap! (map-get? cohorts { cohort-id: from-cohort }) err-not-found))
      (to-data (unwrap! (map-get? cohorts { cohort-id: to-cohort }) err-not-found))
      (transfer-record (default-to
        { total-transferred: u0, transfer-count: u0, last-transfer-block: u0 }
        (map-get? wealth-transfers { from-cohort: from-cohort, to-cohort: to-cohort })
      ))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (get active from-data) (get active to-data)) err-invalid-cohort)
    (asserts! (> amount u0) err-invalid-amount)

    ;; Update transfer record
    (map-set wealth-transfers
      { from-cohort: from-cohort, to-cohort: to-cohort }
      {
        total-transferred: (+ (get total-transferred transfer-record) amount),
        transfer-count: (+ (get transfer-count transfer-record) u1),
        last-transfer-block: stacks-block-height
      }
    )

    ;; Adjust cohort wealth
    (try! (update-cohort-wealth from-cohort
      (if (>= (get total-wealth from-data) amount)
        (- (get total-wealth from-data) amount)
        u0)))
    (try! (update-cohort-wealth to-cohort (+ (get total-wealth to-data) amount)))

    (ok amount)
  )
)

;; Record cohort performance metrics for a period
(define-public (record-cohort-metrics (cohort-id uint) (metric-period uint)
                                      (wealth-growth int) (population-change int))
  (let
    (
      (cohort (unwrap! (map-get? cohorts { cohort-id: cohort-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get active cohort) err-invalid-cohort)

    (map-set cohort-metrics
      { cohort-id: cohort-id, metric-period: metric-period }
      {
        wealth-growth: wealth-growth,
        population-change: population-change,
        net-transfers: 0, ;; Calculate separately from transfer records
        recorded-at: stacks-block-height
      }
    )

    (ok true)
  )
)

;; Transfer cohort tokens between users
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-unauthorized)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? cohort-token amount sender recipient))
    (ok true)
  )
)

;; Pause/unpause protocol (emergency)
(define-public (set-protocol-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set protocol-paused paused)
    (ok paused)
  )
)

;; Deactivate a cohort
(define-public (deactivate-cohort (cohort-id uint))
  (let
    (
      (cohort (unwrap! (map-get? cohorts { cohort-id: cohort-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set cohorts
      { cohort-id: cohort-id }
      (merge cohort { active: false })
    )
    (ok true)
  )
)

;; read only functions
;;

;; Get cohort information
(define-read-only (get-cohort (cohort-id uint))
  (ok (map-get? cohorts { cohort-id: cohort-id }))
)

;; Get user position in a cohort
(define-read-only (get-user-position (user principal) (cohort-id uint))
  (ok (map-get? user-positions { user: user, cohort-id: cohort-id }))
)

;; Get wealth transfer data between cohorts
(define-read-only (get-wealth-transfer (from-cohort uint) (to-cohort uint))
  (ok (map-get? wealth-transfers { from-cohort: from-cohort, to-cohort: to-cohort }))
)

;; Get cohort metrics for a period
(define-read-only (get-cohort-metrics (cohort-id uint) (metric-period uint))
  (ok (map-get? cohort-metrics { cohort-id: cohort-id, metric-period: metric-period }))
)

;; Get token balance
(define-read-only (get-balance (user principal))
  (ok (ft-get-balance cohort-token user))
)

;; Get total supply
(define-read-only (get-total-supply)
  (ok (ft-get-supply cohort-token))
)

;; Get protocol status
(define-read-only (get-protocol-status)
  (ok {
    total-cohorts: (var-get total-cohorts),
    protocol-paused: (var-get protocol-paused),
    total-wealth-tracked: (var-get total-wealth-tracked)
  })
)

;; Calculate user's cohort position value
(define-read-only (calculate-position-value (user principal) (cohort-id uint))
  (let
    (
      (position (unwrap! (map-get? user-positions { user: user, cohort-id: cohort-id })
                         err-not-found))
      (cohort (unwrap! (map-get? cohorts { cohort-id: cohort-id }) err-not-found))
    )
    (ok {
      shares: (get shares position),
      current-wealth-index: (get wealth-per-capita cohort),
      entry-wealth-index: (get entry-wealth-index position),
      estimated-value: (* (get shares position) (get wealth-per-capita cohort))
    })
  )
)

;; Get contract owner
(define-read-only (get-owner)
  (ok contract-owner)
)

;; private functions
;;

;; Helper function to validate cohort ID
(define-private (is-valid-cohort (cohort-id uint))
  (is-some (map-get? cohorts { cohort-id: cohort-id }))
)
