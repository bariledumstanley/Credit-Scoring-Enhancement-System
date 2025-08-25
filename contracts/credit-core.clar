;; Credit Scoring Enhancement - Core Contract
;; Manages user profiles, credit scores, and data aggregation

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-USER-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-USER-EXISTS (err u103))
(define-constant ERR-INSUFFICIENT-DATA (err u104))

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MIN-SCORE u300)
(define-constant MAX-SCORE u850)
(define-constant DEFAULT-SCORE u500)

;; Data structures
(define-map users
  { user-id: (string-ascii 50) }
  {
    principal: principal,
    name: (string-ascii 100),
    registration-date: uint,
    current-score: uint,
    last-updated: uint,
    data-sources: uint,
    is-active: bool
  }
)

(define-map user-scores
  { user-id: (string-ascii 50) }
  {
    payment-score: uint,
    employment-score: uint,
    social-score: uint,
    education-score: uint,
    utility-score: uint,
    rental-score: uint
  }
)

(define-map score-history
  { user-id: (string-ascii 50), timestamp: uint }
  {
    score: uint,
    change-reason: (string-ascii 100),
    data-source: (string-ascii 50)
  }
)

;; Data variables
(define-data-var total-users uint u0)
(define-data-var score-calculations uint u0)

;; Public functions

;; Register a new user
(define-public (register-user (user-id (string-ascii 50)) (name (string-ascii 100)))
  (let ((caller tx-sender))
    (asserts! (> (len user-id) u0) ERR-INVALID-INPUT)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? users { user-id: user-id })) ERR-USER-EXISTS)

    (map-set users
      { user-id: user-id }
      {
        principal: caller,
        name: name,
        registration-date: block-height,
        current-score: DEFAULT-SCORE,
        last-updated: block-height,
        data-sources: u0,
        is-active: true
      }
    )

    (map-set user-scores
      { user-id: user-id }
      {
        payment-score: u0,
        employment-score: u0,
        social-score: u0,
        education-score: u0,
        utility-score: u0,
        rental-score: u0
      }
    )

    (var-set total-users (+ (var-get total-users) u1))
    (ok user-id)
  )
)

;; Update user score components
(define-public (update-score-component
  (user-id (string-ascii 50))
  (component (string-ascii 20))
  (score uint)
)
  (let (
    (user-data (unwrap! (map-get? users { user-id: user-id }) ERR-USER-NOT-FOUND))
    (current-scores (unwrap! (map-get? user-scores { user-id: user-id }) ERR-USER-NOT-FOUND))
  )
    (asserts! (or (is-eq tx-sender (get principal user-data)) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
    (asserts! (<= score u100) ERR-INVALID-INPUT)

    (let ((updated-scores
      (if (is-eq component "payment")
        (merge current-scores { payment-score: score })
        (if (is-eq component "employment")
          (merge current-scores { employment-score: score })
          (if (is-eq component "social")
            (merge current-scores { social-score: score })
            (if (is-eq component "education")
              (merge current-scores { education-score: score })
              (if (is-eq component "utility")
                (merge current-scores { utility-score: score })
                (if (is-eq component "rental")
                  (merge current-scores { rental-score: score })
                  current-scores
                )
              )
            )
          )
        )
      )
    ))
      (map-set user-scores { user-id: user-id } updated-scores)
      (try! (calculate-credit-score user-id))
      (ok true)
    )
  )
)

;; Calculate comprehensive credit score
(define-public (calculate-credit-score (user-id (string-ascii 50)))
  (let (
    (user-data (unwrap! (map-get? users { user-id: user-id }) ERR-USER-NOT-FOUND))
    (scores (unwrap! (map-get? user-scores { user-id: user-id }) ERR-USER-NOT-FOUND))
  )
    (asserts! (or (is-eq tx-sender (get principal user-data)) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)

    (let (
      ;; Weight factors for each component
      (payment-weight u40)  ;; 40% - Payment history (utility + rental)
      (employment-weight u25) ;; 25% - Employment stability
      (social-weight u15)   ;; 15% - Social indicators
      (education-weight u10) ;; 10% - Educational background
      (account-weight u10)  ;; 10% - Account management

      ;; Calculate weighted scores
      (payment-component (/ (* (+ (get utility-score scores) (get rental-score scores)) payment-weight) u200))
      (employment-component (/ (* (get employment-score scores) employment-weight) u100))
      (social-component (/ (* (get social-score scores) social-weight) u100))
      (education-component (/ (* (get education-score scores) education-weight) u100))
      (account-component (/ (* (get payment-score scores) account-weight) u100))

      ;; Sum all components
      (raw-score (+ payment-component employment-component social-component education-component account-component))

      ;; Scale to credit score range (300-850)
      (scaled-score (+ MIN-SCORE (/ (* raw-score (- MAX-SCORE MIN-SCORE)) u100)))

      ;; Ensure score is within bounds
      (final-score
        (if (< scaled-score MIN-SCORE)
          MIN-SCORE
          (if (> scaled-score MAX-SCORE)
            MAX-SCORE
            scaled-score
          )
        )
      )
    )
      ;; Update user record
      (map-set users
        { user-id: user-id }
        (merge user-data {
          current-score: final-score,
          last-updated: block-height
        })
      )

      ;; Record score history
      (map-set score-history
        { user-id: user-id, timestamp: block-height }
        {
          score: final-score,
          change-reason: "Score recalculation",
          data-source: "core-system"
        }
      )

      (var-set score-calculations (+ (var-get score-calculations) u1))
      (ok final-score)
    )
  )
)

;; Deactivate user account
(define-public (deactivate-user (user-id (string-ascii 50)))
  (let ((user-data (unwrap! (map-get? users { user-id: user-id }) ERR-USER-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get principal user-data)) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)

    (map-set users
      { user-id: user-id }
      (merge user-data { is-active: false })
    )
    (ok true)
  )
)

;; Read-only functions

;; Get user profile
(define-read-only (get-user-profile (user-id (string-ascii 50)))
  (map-get? users { user-id: user-id })
)

;; Get current credit score
(define-read-only (get-credit-score (user-id (string-ascii 50)))
  (match (map-get? users { user-id: user-id })
    user-data (ok (get current-score user-data))
    ERR-USER-NOT-FOUND
  )
)

;; Get detailed score breakdown
(define-read-only (get-score-breakdown (user-id (string-ascii 50)))
  (map-get? user-scores { user-id: user-id })
)

;; Get score history for a user
(define-read-only (get-score-history (user-id (string-ascii 50)) (timestamp uint))
  (map-get? score-history { user-id: user-id, timestamp: timestamp })
)

;; Check if user exists and is active
(define-read-only (is-user-active (user-id (string-ascii 50)))
  (match (map-get? users { user-id: user-id })
    user-data (get is-active user-data)
    false
  )
)

;; Get total number of users
(define-read-only (get-total-users)
  (var-get total-users)
)

;; Get total score calculations performed
(define-read-only (get-total-calculations)
  (var-get score-calculations)
)

;; Validate score range
(define-read-only (is-valid-score (score uint))
  (and (>= score MIN-SCORE) (<= score MAX-SCORE))
)

;; Get score rating based on numeric score
(define-read-only (get-score-rating (score uint))
  (if (>= score u800) "Excellent"
    (if (>= score u740) "Very Good"
      (if (>= score u670) "Good"
        (if (>= score u580) "Fair"
          "Poor"
        )
      )
    )
  )
)

;; Administrative functions

;; Update contract settings (owner only)
(define-public (update-user-status (user-id (string-ascii 50)) (active bool))
  (let ((user-data (unwrap! (map-get? users { user-id: user-id }) ERR-USER-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set users
      { user-id: user-id }
      (merge user-data { is-active: active })
    )
    (ok true)
  )
)

;; Emergency score override (owner only)
(define-public (override-score (user-id (string-ascii 50)) (new-score uint) (reason (string-ascii 100)))
  (let ((user-data (unwrap! (map-get? users { user-id: user-id }) ERR-USER-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= new-score MIN-SCORE) (<= new-score MAX-SCORE)) ERR-INVALID-INPUT)

    (map-set users
      { user-id: user-id }
      (merge user-data {
        current-score: new-score,
        last-updated: block-height
      })
    )

    (map-set score-history
      { user-id: user-id, timestamp: block-height }
      {
        score: new-score,
        change-reason: reason,
        data-source: "admin-override"
      }
    )
    (ok true)
  )
)
