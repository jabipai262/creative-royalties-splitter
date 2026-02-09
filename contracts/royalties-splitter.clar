;; Creative Royalties Splitter Contract
;; Automatically distributes income among co-creators based on predefined percentage splits

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-percentage (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-duplicate-beneficiary (err u106))
(define-constant err-max-beneficiaries (err u107))
(define-constant err-total-not-hundred (err u108))
(define-constant err-beneficiary-exists (err u109))
(define-constant err-beneficiary-not-found (err u110))
(define-constant err-cannot-remove-last (err u111))
(define-constant err-agreement-inactive (err u112))
(define-constant err-zero-beneficiaries (err u113))

(define-constant max-beneficiaries u50)
(define-constant basis-points-total u10000) ;; 100% = 10000 basis points
(define-constant min-percentage u100) ;; 1% minimum

;; Data Variables
(define-data-var agreement-nonce uint u0)

;; Data Maps
(define-map split-agreements
  { agreement-id: uint }
  {
    owner: principal,
    name: (string-ascii 50),
    total-received: uint,
    total-withdrawn: uint,
    beneficiary-count: uint,
    is-active: bool,
    created-at: uint
  }
)

(define-map beneficiaries
  { agreement-id: uint, beneficiary: principal }
  {
    percentage: uint,
    total-earned: uint,
    total-withdrawn: uint,
    pending-balance: uint,
    is-active: bool
  }
)

(define-map beneficiary-list
  { agreement-id: uint, index: uint }
  { beneficiary: principal }
)

(define-map deposit-history
  { agreement-id: uint, deposit-id: uint }
  {
    amount: uint,
    depositor: principal,
    block-height: uint
  }
)

(define-map deposit-nonce
  { agreement-id: uint }
  { nonce: uint }
)

(define-map withdrawal-history
  { agreement-id: uint, beneficiary: principal, withdrawal-id: uint }
  {
    amount: uint,
    block-height: uint
  }
)

(define-map withdrawal-nonce
  { agreement-id: uint, beneficiary: principal }
  { nonce: uint }
)

;; Private Functions
(define-private (calculate-share (amount uint) (percentage uint))
  (/ (* amount percentage) basis-points-total)
)

(define-private (is-agreement-owner (agreement-id uint) (caller principal))
  (match (map-get? split-agreements { agreement-id: agreement-id })
    agreement (is-eq (get owner agreement) caller)
    false
  )
)

(define-private (beneficiary-exists (agreement-id uint) (beneficiary principal))
  (is-some (map-get? beneficiaries { agreement-id: agreement-id, beneficiary: beneficiary }))
)

(define-private (validate-total-percentage (agreement-id uint))
  (let
    (
      (agreement (unwrap! (map-get? split-agreements { agreement-id: agreement-id }) false))
      (count (get beneficiary-count agreement))
    )
    (let
      (
        (total (fold sum-percentages (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20 u21 u22 u23 u24 u25 u26 u27 u28 u29 u30 u31 u32 u33 u34 u35 u36 u37 u38 u39 u40 u41 u42 u43 u44 u45 u46 u47 u48 u49) { agreement-id: agreement-id, count: count, total: u0 }))
      )
      (is-eq (get total total) basis-points-total)
    )
  )
)

(define-private (sum-percentages (index uint) (state { agreement-id: uint, count: uint, total: uint }))
  (let
    (
      (agreement-id (get agreement-id state))
      (count (get count state))
      (current-total (get total state))
    )
    (if (< index count)
      (match (map-get? beneficiary-list { agreement-id: agreement-id, index: index })
        entry
          (match (map-get? beneficiaries { agreement-id: agreement-id, beneficiary: (get beneficiary entry) })
            ben-data 
              (if (get is-active ben-data)
                { agreement-id: agreement-id, count: count, total: (+ current-total (get percentage ben-data)) }
                state
              )
            state
          )
        state
      )
      state
    )
  )
)

;; Read-Only Functions
(define-read-only (get-agreement (agreement-id uint))
  (map-get? split-agreements { agreement-id: agreement-id })
)

(define-read-only (get-beneficiary-info (agreement-id uint) (beneficiary principal))
  (map-get? beneficiaries { agreement-id: agreement-id, beneficiary: beneficiary })
)

(define-read-only (get-pending-balance (agreement-id uint) (beneficiary principal))
  (match (map-get? beneficiaries { agreement-id: agreement-id, beneficiary: beneficiary })
    ben-data (ok (get pending-balance ben-data))
    err-not-found
  )
)

(define-read-only (get-total-agreements)
  (var-get agreement-nonce)
)

(define-read-only (get-beneficiary-at-index (agreement-id uint) (index uint))
  (map-get? beneficiary-list { agreement-id: agreement-id, index: index })
)

(define-read-only (get-deposit-info (agreement-id uint) (deposit-id uint))
  (map-get? deposit-history { agreement-id: agreement-id, deposit-id: deposit-id })
)

(define-read-only (get-withdrawal-info (agreement-id uint) (beneficiary principal) (withdrawal-id uint))
  (map-get? withdrawal-history { agreement-id: agreement-id, beneficiary: beneficiary, withdrawal-id: withdrawal-id })
)

;; Public Functions
(define-public (create-split-agreement (name (string-ascii 50)) (beneficiary-principals (list 50 principal)) (percentages (list 50 uint)))
  (let
    (
      (new-id (+ (var-get agreement-nonce) u1))
      (ben-count (len beneficiary-principals))
    )
    (asserts! (> ben-count u0) err-zero-beneficiaries)
    (asserts! (<= ben-count max-beneficiaries) err-max-beneficiaries)
    (asserts! (is-eq (len beneficiary-principals) (len percentages)) err-invalid-percentage)
    
    (map-set split-agreements
      { agreement-id: new-id }
      {
        owner: tx-sender,
        name: name,
        total-received: u0,
        total-withdrawn: u0,
        beneficiary-count: ben-count,
        is-active: true,
        created-at: stacks-block-height
      }
    )
    
    (map-set deposit-nonce { agreement-id: new-id } { nonce: u0 })
    
    (try! (fold add-beneficiary-helper
      (zip beneficiary-principals percentages)
      (ok { agreement-id: new-id, index: u0 })
    ))
    
    (asserts! (validate-total-percentage new-id) err-total-not-hundred)
    
    (var-set agreement-nonce new-id)
    (ok new-id)
  )
)

(define-private (add-beneficiary-helper (entry { principal: principal, percentage: uint }) (result (response { agreement-id: uint, index: uint } uint)))
  (match result
    data
      (let
        (
          (agreement-id (get agreement-id data))
          (index (get index data))
          (ben-principal (get principal entry))
          (percentage (get percentage entry))
        )
        (begin
          (asserts! (>= percentage min-percentage) err-invalid-percentage)
          (asserts! (<= percentage basis-points-total) err-invalid-percentage)
          
          (map-set beneficiaries
            { agreement-id: agreement-id, beneficiary: ben-principal }
            {
              percentage: percentage,
              total-earned: u0,
              total-withdrawn: u0,
              pending-balance: u0,
              is-active: true
            }
          )
          
          (map-set beneficiary-list
            { agreement-id: agreement-id, index: index }
            { beneficiary: ben-principal }
          )
          
          (map-set withdrawal-nonce
            { agreement-id: agreement-id, beneficiary: ben-principal }
            { nonce: u0 }
          )
          
          (ok { agreement-id: agreement-id, index: (+ index u1) })
        )
      )
    error (err error)
  )
)

(define-private (zip (list-a (list 50 principal)) (list-b (list 50 uint)))
  (map make-tuple list-a list-b)
)

(define-private (make-tuple (principal-val principal) (uint-val uint))
  { principal: principal-val, percentage: uint-val }
)

(define-public (deposit-to-split (agreement-id uint) (amount uint))
  (let
    (
      (agreement (unwrap! (map-get? split-agreements { agreement-id: agreement-id }) err-not-found))
      (current-deposit-nonce (default-to { nonce: u0 } (map-get? deposit-nonce { agreement-id: agreement-id })))
      (new-deposit-id (+ (get nonce current-deposit-nonce) u1))
    )
    (asserts! (get is-active agreement) err-agreement-inactive)
    (asserts! (> amount u0) err-invalid-amount)
    
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    (map-set split-agreements
      { agreement-id: agreement-id }
      (merge agreement { total-received: (+ (get total-received agreement) amount) })
    )
    
    (map-set deposit-history
      { agreement-id: agreement-id, deposit-id: new-deposit-id }
      {
        amount: amount,
        depositor: tx-sender,
        block-height: stacks-block-height
      }
    )
    
    (map-set deposit-nonce
      { agreement-id: agreement-id }
      { nonce: new-deposit-id }
    )
    
    (try! (distribute-to-beneficiaries agreement-id amount (get beneficiary-count agreement)))
    
    (ok true)
  )
)

(define-private (distribute-to-beneficiaries (agreement-id uint) (amount uint) (count uint))
  (fold distribute-helper
    (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20 u21 u22 u23 u24 u25 u26 u27 u28 u29 u30 u31 u32 u33 u34 u35 u36 u37 u38 u39 u40 u41 u42 u43 u44 u45 u46 u47 u48 u49)
    (ok { agreement-id: agreement-id, amount: amount, count: count })
  )
)

(define-private (distribute-helper (index uint) (result (response { agreement-id: uint, amount: uint, count: uint } uint)))
  (match result
    data
      (let
        (
          (agreement-id (get agreement-id data))
          (amount (get amount data))
          (count (get count data))
        )
        (if (< index count)
          (match (map-get? beneficiary-list { agreement-id: agreement-id, index: index })
            entry
              (let
                (
                  (ben-principal (get beneficiary entry))
                )
                (match (map-get? beneficiaries { agreement-id: agreement-id, beneficiary: ben-principal })
                  ben-data
                    (if (get is-active ben-data)
                      (let
                        (
                          (share (calculate-share amount (get percentage ben-data)))
                        )
                        (map-set beneficiaries
                          { agreement-id: agreement-id, beneficiary: ben-principal }
                          (merge ben-data {
                            total-earned: (+ (get total-earned ben-data) share),
                            pending-balance: (+ (get pending-balance ben-data) share)
                          })
                        )
                        (ok data)
                      )
                      (ok data)
                    )
                  (ok data)
                )
              )
            (ok data)
          )
          (ok data)
        )
      )
    error (err error)
  )
)

(define-public (withdraw-balance (agreement-id uint))
  (let
    (
      (ben-data (unwrap! (map-get? beneficiaries { agreement-id: agreement-id, beneficiary: tx-sender }) err-not-found))
      (balance (get pending-balance ben-data))
      (current-withdrawal-nonce (default-to { nonce: u0 } (map-get? withdrawal-nonce { agreement-id: agreement-id, beneficiary: tx-sender })))
      (new-withdrawal-id (+ (get nonce current-withdrawal-nonce) u1))
    )
    (asserts! (> balance u0) err-insufficient-balance)
    
    (try! (as-contract (stx-transfer? balance tx-sender (unwrap! (some tx-sender) err-unauthorized))))
    
    (map-set beneficiaries
      { agreement-id: agreement-id, beneficiary: tx-sender }
      (merge ben-data {
        total-withdrawn: (+ (get total-withdrawn ben-data) balance),
        pending-balance: u0
      })
    )
    
    (match (map-get? split-agreements { agreement-id: agreement-id })
      agreement
        (map-set split-agreements
          { agreement-id: agreement-id }
          (merge agreement { total-withdrawn: (+ (get total-withdrawn agreement) balance) })
        )
      false
    )
    
    (map-set withdrawal-history
      { agreement-id: agreement-id, beneficiary: tx-sender, withdrawal-id: new-withdrawal-id }
      {
        amount: balance,
        block-height: stacks-block-height
      }
    )
    
    (map-set withdrawal-nonce
      { agreement-id: agreement-id, beneficiary: tx-sender }
      { nonce: new-withdrawal-id }
    )
    
    (ok balance)
  )
)

(define-public (update-split-percentage (agreement-id uint) (beneficiary principal) (new-percentage uint))
  (let
    (
      (ben-data (unwrap! (map-get? beneficiaries { agreement-id: agreement-id, beneficiary: beneficiary }) err-beneficiary-not-found))
    )
    (asserts! (is-agreement-owner agreement-id tx-sender) err-unauthorized)
    (asserts! (>= new-percentage min-percentage) err-invalid-percentage)
    (asserts! (<= new-percentage basis-points-total) err-invalid-percentage)
    
    (map-set beneficiaries
      { agreement-id: agreement-id, beneficiary: beneficiary }
      (merge ben-data { percentage: new-percentage })
    )
    
    (asserts! (validate-total-percentage agreement-id) err-total-not-hundred)
    
    (ok true)
  )
)

(define-public (add-beneficiary (agreement-id uint) (beneficiary principal) (percentage uint))
  (let
    (
      (agreement (unwrap! (map-get? split-agreements { agreement-id: agreement-id }) err-not-found))
      (current-count (get beneficiary-count agreement))
    )
    (asserts! (is-agreement-owner agreement-id tx-sender) err-unauthorized)
    (asserts! (< current-count max-beneficiaries) err-max-beneficiaries)
    (asserts! (not (beneficiary-exists agreement-id beneficiary)) err-beneficiary-exists)
    (asserts! (>= percentage min-percentage) err-invalid-percentage)
    (asserts! (<= percentage basis-points-total) err-invalid-percentage)
    
    (map-set beneficiaries
      { agreement-id: agreement-id, beneficiary: beneficiary }
      {
        percentage: percentage,
        total-earned: u0,
        total-withdrawn: u0,
        pending-balance: u0,
        is-active: true
      }
    )
    
    (map-set beneficiary-list
      { agreement-id: agreement-id, index: current-count }
      { beneficiary: beneficiary }
    )
    
    (map-set withdrawal-nonce
      { agreement-id: agreement-id, beneficiary: beneficiary }
      { nonce: u0 }
    )
    
    (map-set split-agreements
      { agreement-id: agreement-id }
      (merge agreement { beneficiary-count: (+ current-count u1) })
    )
    
    (asserts! (validate-total-percentage agreement-id) err-total-not-hundred)
    
    (ok true)
  )
)

(define-public (remove-beneficiary (agreement-id uint) (beneficiary principal))
  (let
    (
      (agreement (unwrap! (map-get? split-agreements { agreement-id: agreement-id }) err-not-found))
      (ben-data (unwrap! (map-get? beneficiaries { agreement-id: agreement-id, beneficiary: beneficiary }) err-beneficiary-not-found))
    )
    (asserts! (is-agreement-owner agreement-id tx-sender) err-unauthorized)
    (asserts! (> (get beneficiary-count agreement) u1) err-cannot-remove-last)
    (asserts! (get is-active ben-data) err-beneficiary-not-found)
    
    (map-set beneficiaries
      { agreement-id: agreement-id, beneficiary: beneficiary }
      (merge ben-data { is-active: false, percentage: u0 })
    )
    
    (ok true)
  )
)

(define-public (transfer-ownership (agreement-id uint) (new-owner principal))
  (let
    (
      (agreement (unwrap! (map-get? split-agreements { agreement-id: agreement-id }) err-not-found))
    )
    (asserts! (is-agreement-owner agreement-id tx-sender) err-unauthorized)
    
    (map-set split-agreements
      { agreement-id: agreement-id }
      (merge agreement { owner: new-owner })
    )
    
    (ok true)
  )
)

(define-public (deactivate-agreement (agreement-id uint))
  (let
    (
      (agreement (unwrap! (map-get? split-agreements { agreement-id: agreement-id }) err-not-found))
    )
    (asserts! (is-agreement-owner agreement-id tx-sender) err-unauthorized)
    
    (map-set split-agreements
      { agreement-id: agreement-id }
      (merge agreement { is-active: false })
    )
    
    (ok true)
  )
)

(define-public (reactivate-agreement (agreement-id uint))
  (let
    (
      (agreement (unwrap! (map-get? split-agreements { agreement-id: agreement-id }) err-not-found))
    )
    (asserts! (is-agreement-owner agreement-id tx-sender) err-unauthorized)
    
    (map-set split-agreements
      { agreement-id: agreement-id }
      (merge agreement { is-active: true })
    )
    
    (ok true)
  )
)

;; title: royalties-splitter
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

