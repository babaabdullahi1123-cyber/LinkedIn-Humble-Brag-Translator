;; Fake Motivation Post Generator
;; Creates inspirational quotes over stock photos of people climbing mountains

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-quota-exceeded (err u203))
(define-constant err-already-exists (err u204))

;; Data Variables
(define-data-var quote-counter uint u0)
(define-data-var total-quotes-generated uint u0)
(define-data-var daily-quota uint u10)
(define-data-var theme-counter uint u0)

;; Data Maps
(define-map generated-quotes
  uint
  {
    quote-text: (string-ascii 300),
    theme: (string-ascii 50),
    mountain-type: (string-ascii 50),
    generator: principal,
    timestamp: uint,
    likes: uint,
    shares: uint,
    cringe-rating: uint
  }
)

(define-map quote-templates
  uint
  {
    template: (string-ascii 300),
    category: (string-ascii 50),
    cringe-factor: uint,
    popularity: uint
  }
)

(define-map mountain-themes
  (string-ascii 50)
  {
    description: (string-ascii 200),
    metaphor-strength: uint,
    overuse-count: uint
  }
)

(define-map user-generation-history
  principal
  (list 50 uint)
)

(define-map daily-generation-count
  { user: principal, day: uint }
  uint
)

(define-map user-preferences
  principal
  {
    favorite-theme: (string-ascii 50),
    cringe-tolerance: uint,
    total-generated: uint
  }
)

;; Private Functions
(define-private (calculate-cringe-rating (theme-strength uint) (template-cringe uint))
  (/ (+ (* theme-strength u60) (* template-cringe u40)) u100)
)

(define-private (get-mountain-metaphor (mountain-type (string-ascii 50)))
  (if (is-eq mountain-type "everest")
    "reaching new heights of corporate synergy"
    (if (is-eq mountain-type "kilimanjaro")
      "climbing the ladder of success"
      (if (is-eq mountain-type "k2")
        "conquering the impossible"
        "ascending to greatness"
      )
    )
  )
)

(define-private (increment-theme-usage (theme (string-ascii 50)))
  (let
    (
      (current-theme (map-get? mountain-themes theme))
    )
    (match current-theme
      theme-data
      (map-set mountain-themes theme {
        description: (get description theme-data),
        metaphor-strength: (get metaphor-strength theme-data),
        overuse-count: (+ (get overuse-count theme-data) u1)
      })
      true
    )
  )
)

(define-private (check-daily-quota (user principal) (current-day uint))
  (let
    (
      (count (default-to u0 (map-get? daily-generation-count { user: user, day: current-day })))
    )
    (<= count (var-get daily-quota))
  )
)

(define-private (update-daily-count (user principal) (current-day uint))
  (let
    (
      (current-count (default-to u0 (map-get? daily-generation-count { user: user, day: current-day })))
    )
    (map-set daily-generation-count { user: user, day: current-day } (+ current-count u1))
  )
)

;; Public Functions
(define-public (generate-quote (theme (string-ascii 50)) (mountain-type (string-ascii 50)) (template-id uint))
  (let
    (
      (quote-id (+ (var-get quote-counter) u1))
      (current-day (/ stacks-block-height u144))
      (template (map-get? quote-templates template-id))
      (user-history (default-to (list) (map-get? user-generation-history tx-sender)))
    )
    (asserts! (check-daily-quota tx-sender current-day) err-quota-exceeded)
    (asserts! (is-some template) err-not-found)
    
    (let
      (
        (template-data (unwrap-panic template))
        (metaphor (get-mountain-metaphor mountain-type))
        (cringe-rating (calculate-cringe-rating u75 (get cringe-factor template-data)))
      )
      (map-set generated-quotes quote-id {
        quote-text: (get template template-data),
        theme: theme,
        mountain-type: mountain-type,
        generator: tx-sender,
        timestamp: stacks-block-height,
        likes: u0,
        shares: u0,
        cringe-rating: cringe-rating
      })
      
      (map-set user-generation-history tx-sender (unwrap-panic (as-max-len? (append user-history quote-id) u50)))
      (increment-theme-usage theme)
      (update-daily-count tx-sender current-day)
      (var-set quote-counter quote-id)
      (var-set total-quotes-generated (+ (var-get total-quotes-generated) u1))
      (ok quote-id)
    )
  )
)

(define-public (add-quote-template (template (string-ascii 300)) (category (string-ascii 50)) (cringe-factor uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= cringe-factor u100) err-invalid-input)
    (let
      (
        (template-id (+ (var-get theme-counter) u1))
      )
      (map-set quote-templates template-id {
        template: template,
        category: category,
        cringe-factor: cringe-factor,
        popularity: u0
      })
      (var-set theme-counter template-id)
      (ok template-id)
    )
  )
)

(define-public (register-mountain-theme (theme (string-ascii 50)) (description (string-ascii 200)) (strength uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= strength u100) err-invalid-input)
    (map-set mountain-themes theme {
      description: description,
      metaphor-strength: strength,
      overuse-count: u0
    })
    (ok true)
  )
)

(define-public (like-quote (quote-id uint))
  (let
    (
      (quote-data (map-get? generated-quotes quote-id))
    )
    (asserts! (is-some quote-data) err-not-found)
    (let
      (
        (quote (unwrap-panic quote-data))
      )
      (map-set generated-quotes quote-id (merge quote { likes: (+ (get likes quote) u1) }))
      (ok true)
    )
  )
)

(define-public (share-quote (quote-id uint))
  (let
    (
      (quote-data (map-get? generated-quotes quote-id))
    )
    (asserts! (is-some quote-data) err-not-found)
    (let
      (
        (quote (unwrap-panic quote-data))
      )
      (map-set generated-quotes quote-id (merge quote { shares: (+ (get shares quote) u1) }))
      (ok true)
    )
  )
)

(define-public (set-user-preferences (theme (string-ascii 50)) (cringe-tolerance uint))
  (begin
    (asserts! (<= cringe-tolerance u100) err-invalid-input)
    (let
      (
        (current-prefs (default-to { favorite-theme: "", cringe-tolerance: u50, total-generated: u0 } (map-get? user-preferences tx-sender)))
      )
      (map-set user-preferences tx-sender {
        favorite-theme: theme,
        cringe-tolerance: cringe-tolerance,
        total-generated: (get total-generated current-prefs)
      })
      (ok true)
    )
  )
)

;; Read-only Functions
(define-read-only (get-quote (quote-id uint))
  (ok (map-get? generated-quotes quote-id))
)

(define-read-only (get-template (template-id uint))
  (ok (map-get? quote-templates template-id))
)

(define-read-only (get-mountain-theme (theme (string-ascii 50)))
  (ok (map-get? mountain-themes theme))
)

(define-read-only (get-user-history (user principal))
  (ok (map-get? user-generation-history user))
)

(define-read-only (get-daily-count (user principal) (day uint))
  (ok (default-to u0 (map-get? daily-generation-count { user: user, day: day })))
)

(define-read-only (get-user-preferences (user principal))
  (ok (map-get? user-preferences user))
)

(define-read-only (get-quote-counter)
  (ok (var-get quote-counter))
)

(define-read-only (get-total-quotes-generated)
  (ok (var-get total-quotes-generated))
)

(define-read-only (get-daily-quota)
  (ok (var-get daily-quota))
)

(define-read-only (calculate-virality-score (likes uint) (shares uint) (cringe uint))
  (ok (/ (+ (* likes u3) (* shares u7) (* cringe u5)) u15))
)

