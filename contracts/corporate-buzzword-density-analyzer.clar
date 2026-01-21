;; Corporate Buzzword Density Analyzer
;; Measures synergy-per-sentence ratio and thought-leadership quotient

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var analysis-counter uint u0)
(define-data-var total-analyses uint u0)
(define-data-var synergy-threshold uint u50)
(define-data-var thought-leadership-threshold uint u75)

;; Data Maps
(define-map analyses
  uint
  {
    post-content: (string-ascii 500),
    author: principal,
    synergy-score: uint,
    thought-leadership-score: uint,
    buzzword-count: uint,
    sentence-count: uint,
    synergy-per-sentence: uint,
    timestamp: uint,
    analysis-status: (string-ascii 20)
  }
)

(define-map user-analyses
  principal
  (list 100 uint)
)

(define-map buzzword-library
  (string-ascii 50)
  { weight: uint, category: (string-ascii 30) }
)

(define-map user-stats
  principal
  {
    total-posts: uint,
    average-synergy: uint,
    average-thought-leadership: uint,
    highest-buzzword-count: uint
  }
)

;; Private Functions
(define-private (calculate-synergy-ratio (buzzword-count uint) (sentence-count uint))
  (if (is-eq sentence-count u0)
    u0
    (/ (* buzzword-count u100) sentence-count)
  )
)

(define-private (calculate-thought-leadership (synergy-score uint) (buzzword-count uint))
  (if (is-eq buzzword-count u0)
    u0
    (/ (* synergy-score u150) (+ buzzword-count u1))
  )
)

(define-private (determine-status (synergy-score uint) (thought-leadership-score uint))
  (if (and (>= synergy-score (var-get synergy-threshold))
           (>= thought-leadership-score (var-get thought-leadership-threshold)))
    "legendary-cringe"
    (if (>= synergy-score (var-get synergy-threshold))
      "high-synergy"
      (if (>= thought-leadership-score (var-get thought-leadership-threshold))
        "thought-leader"
        "authentic"
      )
    )
  )
)

(define-private (update-user-stats (author principal) (synergy uint) (thought-leadership uint) (buzzword-count uint))
  (let
    (
      (current-stats (default-to
        { total-posts: u0, average-synergy: u0, average-thought-leadership: u0, highest-buzzword-count: u0 }
        (map-get? user-stats author)
      ))
      (new-total (+ (get total-posts current-stats) u1))
      (new-avg-synergy (/ (+ (* (get average-synergy current-stats) (get total-posts current-stats)) synergy) new-total))
      (new-avg-tl (/ (+ (* (get average-thought-leadership current-stats) (get total-posts current-stats)) thought-leadership) new-total))
      (new-highest (if (> buzzword-count (get highest-buzzword-count current-stats)) buzzword-count (get highest-buzzword-count current-stats)))
    )
    (map-set user-stats author {
      total-posts: new-total,
      average-synergy: new-avg-synergy,
      average-thought-leadership: new-avg-tl,
      highest-buzzword-count: new-highest
    })
  )
)

;; Public Functions
(define-public (analyze-post (post-content (string-ascii 500)) (buzzword-count uint) (sentence-count uint))
  (let
    (
      (analysis-id (+ (var-get analysis-counter) u1))
      (synergy-score (calculate-synergy-ratio buzzword-count sentence-count))
      (tl-score (calculate-thought-leadership synergy-score buzzword-count))
      (status (determine-status synergy-score tl-score))
      (current-user-analyses (default-to (list) (map-get? user-analyses tx-sender)))
    )
    (asserts! (> sentence-count u0) err-invalid-input)
    (asserts! (<= buzzword-count u1000) err-invalid-input)
    
    (map-set analyses analysis-id {
      post-content: post-content,
      author: tx-sender,
      synergy-score: synergy-score,
      thought-leadership-score: tl-score,
      buzzword-count: buzzword-count,
      sentence-count: sentence-count,
      synergy-per-sentence: synergy-score,
      timestamp: stacks-block-height,
      analysis-status: status
    })
    
    (map-set user-analyses tx-sender (unwrap-panic (as-max-len? (append current-user-analyses analysis-id) u100)))
    (update-user-stats tx-sender synergy-score tl-score buzzword-count)
    (var-set analysis-counter analysis-id)
    (var-set total-analyses (+ (var-get total-analyses) u1))
    (ok analysis-id)
  )
)

(define-public (register-buzzword (word (string-ascii 50)) (weight uint) (category (string-ascii 30)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= weight u100) err-invalid-input)
    (map-set buzzword-library word { weight: weight, category: category })
    (ok true)
  )
)

(define-public (update-thresholds (synergy uint) (thought-leadership uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= synergy u100) err-invalid-input)
    (asserts! (<= thought-leadership u100) err-invalid-input)
    (var-set synergy-threshold synergy)
    (var-set thought-leadership-threshold thought-leadership)
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-analysis (analysis-id uint))
  (ok (map-get? analyses analysis-id))
)

(define-read-only (get-user-analyses (user principal))
  (ok (map-get? user-analyses user))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats user))
)

(define-read-only (get-buzzword-info (word (string-ascii 50)))
  (ok (map-get? buzzword-library word))
)

(define-read-only (get-analysis-counter)
  (ok (var-get analysis-counter))
)

(define-read-only (get-total-analyses)
  (ok (var-get total-analyses))
)

(define-read-only (get-thresholds)
  (ok {
    synergy: (var-get synergy-threshold),
    thought-leadership: (var-get thought-leadership-threshold)
  })
)

(define-read-only (calculate-cringe-level (synergy-score uint) (tl-score uint))
  (ok (+ (* synergy-score u2) tl-score))
)

