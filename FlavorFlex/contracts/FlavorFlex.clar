;; FlavorFlex Smart Contract
;; Dynamic taste profile switching system with advanced culinary tracking
;; Version 1.0.0

;; ============================================================================
;; Error Constants
;; ============================================================================
(define-constant ERR-NO-AUTH (err u100))
(define-constant ERR-BAD-FLAVOR (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-SAME-ONE (err u103))
(define-constant ERR-ID-EXISTS (err u104))
(define-constant ERR-HALTED (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-EMPTY-NAME (err u107))

;; ============================================================================
;; Data Variables
;; ============================================================================

;; Top chef who controls the system
(define-data-var chef principal tx-sender)

;; Currently active taste profile
(define-data-var active-taste uint u1)

;; Total number of taste profiles created
(define-data-var taste-count uint u3)

;; System halt status for emergency stops
(define-data-var halted bool false)

;; Total revenue generated from all cooking sessions
(define-data-var total-revenue uint u0)

;; Reputation score of the chef
(define-data-var chef-reputation uint u100)

;; ============================================================================
;; Data Maps
;; ============================================================================

;; Taste profile definitions with metadata
(define-map tastes
  uint
  {
    tag: (string-ascii 50),
    notes: (string-ascii 200),
    live: bool,
    added: uint,
    uses: uint,
    rating: uint
  }
)

;; Detailed cooking session logs
(define-map cooks
  uint
  {
    taste-id: uint,
    cooker: principal,
    when: uint,
    score: uint,
    ingredient-a: uint,
    ingredient-b: uint,
    quality: uint
  }
)

;; Chef performance metrics
(define-map chef-stats
  principal
  {
    total-cooks: uint,
    best-score: uint,
    avg-quality: uint,
    last-cook: uint
  }
)

;; User favorite taste profiles
(define-map user-favorites
  principal
  (list 10 uint)
)

;; ============================================================================
;; Counters
;; ============================================================================

;; Total number of cooking sessions
(define-data-var cook-count uint u0)

;; ============================================================================
;; Initial Setup
;; ============================================================================

;; Initialize default taste profiles
(map-set tastes u1 {
  tag: "mild-zen",
  notes: "Gentle balanced flavors with subtle aromatics and natural sweetness",
  live: true,
  added: block-height,
  uses: u0,
  rating: u85
})

(map-set tastes u2 {
  tag: "bold-fire", 
  notes: "Intense explosive taste with powerful spices and deep umami layers",
  live: false,
  added: block-height,
  uses: u0,
  rating: u92
})

(map-set tastes u3 {
  tag: "wild-fusion",
  notes: "Unexpected flavor combinations blending cultures and techniques",
  live: false,
  added: block-height,
  uses: u0,
  rating: u78
})

;; ============================================================================
;; Private Helper Functions
;; ============================================================================

;; Verify chef authorization
(define-private (auth-check (who principal))
  (is-eq who (var-get chef))
)

;; Check if system is operational
(define-private (system-check)
  (not (var-get halted))
)

;; Calculate quality score based on ingredients
(define-private (calc-quality (a uint) (b uint))
  (let
    (
      (sum (+ a b))
      (avg (/ sum u2))
    )
    (if (> avg u50)
      u100
      (* avg u2)
    )
  )
)

;; Update chef statistics after cooking
(define-private (update-chef-stats (cooker principal) (score uint) (quality uint))
  (let
    (
      (current-stats (default-to 
        { total-cooks: u0, best-score: u0, avg-quality: u0, last-cook: u0 }
        (map-get? chef-stats cooker)))
      (new-total (+ (get total-cooks current-stats) u1))
      (new-best (if (> score (get best-score current-stats)) score (get best-score current-stats)))
      (new-avg (/ (+ (* (get avg-quality current-stats) (get total-cooks current-stats)) quality) new-total))
    )
    (map-set chef-stats cooker {
      total-cooks: new-total,
      best-score: new-best,
      avg-quality: new-avg,
      last-cook: block-height
    })
  )
)

;; ============================================================================
;; Read-Only Functions
;; ============================================================================

;; Get currently active taste profile
(define-read-only (get-active)
  (var-get active-taste)
)

;; Get specific taste profile details
(define-read-only (get-taste (id uint))
  (map-get? tastes id)
)

;; List all taste profiles
(define-read-only (list-tastes)
  (list
    (get-taste u1)
    (get-taste u2)
    (get-taste u3)
  )
)

;; Get cooking session details
(define-read-only (get-cook (id uint))
  (map-get? cooks id)
)

;; Get total number of cooking sessions
(define-read-only (total-cooks)
  (var-get cook-count)
)

;; Get current chef
(define-read-only (who-chef)
  (var-get chef)
)

;; Check if system is halted
(define-read-only (is-halted)
  (var-get halted)
)

;; Get total taste profiles
(define-read-only (get-taste-count)
  (var-get taste-count)
)

;; Get total revenue
(define-read-only (get-revenue)
  (var-get total-revenue)
)

;; Get chef reputation
(define-read-only (get-reputation)
  (var-get chef-reputation)
)

;; Get chef statistics
(define-read-only (get-chef-stats (cooker principal))
  (map-get? chef-stats cooker)
)

;; Get user's favorite tastes
(define-read-only (get-favorites (user principal))
  (default-to (list) (map-get? user-favorites user))
)

;; ============================================================================
;; Public Functions - Chef Only
;; ============================================================================

;; Switch to different taste profile
(define-public (flip (new-id uint))
  (let
    (
      (who tx-sender)
      (now (var-get active-taste))
      (data (map-get? tastes new-id))
    )
    (asserts! (auth-check who) ERR-NO-AUTH)
    (asserts! (system-check) ERR-HALTED)
    (asserts! (is-some data) ERR-NOT-FOUND)
    (asserts! (not (is-eq now new-id)) ERR-SAME-ONE)
    
    ;; Deactivate current taste
    (match (map-get? tastes now)
      curr (map-set tastes now 
        (merge curr { live: false }))
      false
    )
    
    ;; Activate new taste and increment usage
    (match data
      fresh (map-set tastes new-id
        (merge fresh { 
          live: true,
          uses: (+ (get uses fresh) u1)
        }))
      false
    )
    
    ;; Update active taste
    (var-set active-taste new-id)
    
    (ok new-id)
  )
)

;; Add new taste profile
(define-public (add-taste (id uint) (tag (string-ascii 50)) (notes (string-ascii 200)))
  (let
    (
      (who tx-sender)
    )
    (asserts! (auth-check who) ERR-NO-AUTH)
    (asserts! (> (len tag) u0) ERR-EMPTY-NAME)
    (asserts! (is-none (map-get? tastes id)) ERR-ID-EXISTS)
    
    (map-set tastes id {
      tag: tag,
      notes: notes,
      live: false,
      added: block-height,
      uses: u0,
      rating: u50
    })
    
    ;; Increment taste count
    (var-set taste-count (+ (var-get taste-count) u1))
    
    (ok id)
  )
)

;; Update taste rating
(define-public (rate-taste (id uint) (rating uint))
  (let
    (
      (who tx-sender)
      (taste-data (map-get? tastes id))
    )
    (asserts! (auth-check who) ERR-NO-AUTH)
    (asserts! (is-some taste-data) ERR-NOT-FOUND)
    (asserts! (<= rating u100) ERR-INVALID-AMOUNT)
    
    (match taste-data
      data (map-set tastes id (merge data { rating: rating }))
      false
    )
    
    (ok true)
  )
)

;; Transfer chef role to new address
(define-public (hand-off (new-chef principal))
  (let
    (
      (who tx-sender)
    )
    (asserts! (auth-check who) ERR-NO-AUTH)
    (var-set chef new-chef)
    (ok new-chef)
  )
)

;; Halt all system operations
(define-public (halt)
  (let
    (
      (who tx-sender)
    )
    (asserts! (auth-check who) ERR-NO-AUTH)
    (var-set halted true)
    (ok true)
  )
)

;; Resume system operations
(define-public (go)
  (let
    (
      (who tx-sender)
    )
    (asserts! (auth-check who) ERR-NO-AUTH)
    (var-set halted false)
    (ok true)
  )
)

;; ============================================================================
;; Public Functions - Anyone
;; ============================================================================

;; Cook with current taste profile
(define-public (cook (amt-x uint) (amt-y uint))
  (let
    (
      (now (var-get active-taste))
      (id (+ (var-get cook-count) u1))
      (result (mix now amt-x amt-y))
      (quality (calc-quality amt-x amt-y))
    )
    (asserts! (system-check) ERR-HALTED)
    (asserts! (> amt-x u0) ERR-INVALID-AMOUNT)
    (asserts! (> amt-y u0) ERR-INVALID-AMOUNT)
    
    ;; Increment cook count
    (var-set cook-count id)
    
    ;; Log cooking session
    (map-set cooks id {
      taste-id: now,
      cooker: tx-sender,
      when: block-height,
      score: result,
      ingredient-a: amt-x,
      ingredient-b: amt-y,
      quality: quality
    })
    
    ;; Update chef stats
    (update-chef-stats tx-sender result quality)
    
    ;; Update revenue
    (var-set total-revenue (+ (var-get total-revenue) quality))
    
    (ok result)
  )
)

;; Add taste to user favorites
(define-public (add-favorite (taste-id uint))
  (let
    (
      (user tx-sender)
      (current-favs (get-favorites user))
      (taste-exists (is-some (map-get? tastes taste-id)))
    )
    (asserts! taste-exists ERR-NOT-FOUND)
    (asserts! (< (len current-favs) u10) ERR-INVALID-AMOUNT)
    
    (map-set user-favorites user (unwrap-panic (as-max-len? (append current-favs taste-id) u10)))
    (ok true)
  )
)

;; ============================================================================
;; Private Calculation Functions
;; ============================================================================

;; Calculate result based on active taste profile
(define-private (mix (taste uint) (x uint) (y uint))
  (if (is-eq taste u1)
    ;; Mild-zen: simple addition
    (+ x y)
    (if (is-eq taste u2)
      ;; Bold-fire: exponential multiplication
      (* x (* y y))
      ;; Wild-fusion: complex formula
      (+ (* x u2) (/ y u2))
    )
  )
)