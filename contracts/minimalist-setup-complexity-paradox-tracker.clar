;; title: minimalist-setup-complexity-paradox-tracker
;; version: 1.0.0
;; summary: Tracks the ironic relationship between simplicity goals and tool complexity in productivity setups
;; description: Catalogs productivity applications and measures the paradox of complex systems built to achieve simplicity

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u501))
(define-constant ERR-APP-NOT-FOUND (err u502))
(define-constant ERR-INVALID-COMPLEXITY-SCORE (err u503))
(define-constant ERR-WORKFLOW-NOT-FOUND (err u504))
(define-constant ERR-MAXIMUM-APPS-REACHED (err u505))
(define-constant ERR-INVALID-MINIMALISM-RATING (err u506))
(define-constant ERR-METHODOLOGY-ALREADY-ABANDONED (err u507))

;; Constants for complexity calculations
(define-constant MAX-COMPLEXITY-SCORE u1000)
(define-constant MINIMALISM-THRESHOLD u200)
(define-constant MAX-APPS-PER-USER u200)
(define-constant PARADOX-MULTIPLIER u3)
(define-constant SIMPLICITY-GOAL u100)
(define-constant IRONY-AMPLIFIER u5)

;; Data variables
(define-data-var contract-owner principal tx-sender)
(define-data-var total-apps-tracked uint u0)
(define-data-var global-complexity-index uint u0)
(define-data-var total-abandoned-methodologies uint u0)
(define-data-var peak-irony-score uint u0)

;; Data maps
(define-map productivity-apps
  { app-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    description: (string-ascii 300),
    complexity-score: uint,
    promised-simplification: uint,
    actual-complexity: uint,
    time-invested: uint,
    abandonment-date: (optional uint),
    irony-rating: uint,
    is-abandoned: bool
  }
)

(define-map workflow-setups
  { setup-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    total-apps-used: uint,
    setup-time-hours: uint,
    maintenance-hours: uint,
    simplicity-goal-score: uint,
    actual-complexity-score: uint,
    paradox-index: uint,
    productivity-achieved: int,
    last-modified: uint
  }
)

(define-map user-paradox-stats
  { user: principal }
  {
    total-apps-installed: uint,
    total-apps-abandoned: uint,
    highest-complexity-score: uint,
    total-setup-hours: uint,
    minimalism-attempts: uint,
    current-paradox-level: uint,
    enlightenment-stage: (string-ascii 50)
  }
)

(define-map methodology-graveyard
  { user: principal, methodology-name: (string-ascii 50) }
  {
    adoption-date: uint,
    abandonment-date: uint,
    reason-for-abandonment: (string-ascii 200),
    complexity-introduced: uint,
    simplicity-promised: uint,
    disillusionment-score: uint
  }
)

(define-map digital-minimalism-tracker
  { tracker-id: uint }
  {
    owner: principal,
    goal: (string-ascii 200),
    tools-used-to-achieve-goal: uint,
    time-spent-optimizing: uint,
    complexity-created: uint,
    minimalism-achieved: uint,
    irony-level: uint,
    self-awareness: bool
  }
)

;; Read-only functions
(define-read-only (get-app-details (app-id uint))
  (map-get? productivity-apps { app-id: app-id })
)

(define-read-only (get-workflow-setup (setup-id uint))
  (map-get? workflow-setups { setup-id: setup-id })
)

(define-read-only (get-user-paradox-stats (user principal))
  (map-get? user-paradox-stats { user: user })
)

(define-read-only (calculate-paradox-index (simplicity-goal uint) (actual-complexity uint) (apps-count uint))
  (let (
    (complexity-ratio (if (> simplicity-goal u0) (/ actual-complexity simplicity-goal) u10))
    (app-multiplication-factor (* apps-count PARADOX-MULTIPLIER))
  )
    (min MAX-COMPLEXITY-SCORE (* complexity-ratio app-multiplication-factor))
  )
)

(define-read-only (calculate-irony-score (promised-simplification uint) (actual-complexity uint))
  (if (> actual-complexity promised-simplification)
    (min MAX-COMPLEXITY-SCORE (* (- actual-complexity promised-simplification) IRONY-AMPLIFIER))
    u0
  )
)

(define-read-only (get-total-apps-tracked)
  (var-get total-apps-tracked)
)

(define-read-only (get-global-complexity-index)
  (var-get global-complexity-index)
)

(define-read-only (get-peak-irony-score)
  (var-get peak-irony-score)
)

(define-read-only (get-methodology-graveyard-entry (user principal) (methodology-name (string-ascii 50)))
  (map-get? methodology-graveyard { user: user, methodology-name: methodology-name })
)

;; Private functions
(define-private (min (a uint) (b uint))
  (if (<= a b) a b)
)

(define-private (max (a uint) (b uint))
  (if (>= a b) a b)
)

(define-private (update-user-paradox-stats (user principal) (app-data { owner: principal, name: (string-ascii 100), description: (string-ascii 300), complexity-score: uint, promised-simplification: uint, actual-complexity: uint, time-invested: uint, abandonment-date: (optional uint), irony-rating: uint, is-abandoned: bool }))
  (let (
    (current-stats (default-to
      { total-apps-installed: u0, total-apps-abandoned: u0, highest-complexity-score: u0,
        total-setup-hours: u0, minimalism-attempts: u0, current-paradox-level: u0,
        enlightenment-stage: "blissful-ignorance" }
      (map-get? user-paradox-stats { user: user })
    ))
    (new-total-apps (+ (get total-apps-installed current-stats) u1))
    (new-abandon-count (if (get is-abandoned app-data) (+ (get total-apps-abandoned current-stats) u1) (get total-apps-abandoned current-stats)))
    (new-total-hours (+ (get total-setup-hours current-stats) (/ (get time-invested app-data) u60)))
  )
    (map-set user-paradox-stats { user: user }
      {
        total-apps-installed: new-total-apps,
        total-apps-abandoned: new-abandon-count,
        highest-complexity-score: (max (get complexity-score app-data) (get highest-complexity-score current-stats)),
        total-setup-hours: new-total-hours,
        minimalism-attempts: (get minimalism-attempts current-stats),
        current-paradox-level: (calculate-paradox-index SIMPLICITY-GOAL (get actual-complexity app-data) new-total-apps),
        enlightenment-stage: (if (> new-abandon-count u10) "experienced-sufferer" 
                           (if (> new-abandon-count u5) "growing-awareness"
                           "blissful-ignorance"))
      }
    )
    (ok true)
  )
)

(define-private (calculate-disillusionment-score (promised uint) (delivered uint) (time-invested uint))
  (let (
    (disappointment-ratio (if (> promised u0) (/ delivered promised) u10))
    (time-factor (min u100 (/ time-invested u10)))
  )
    (+ (* (- u100 disappointment-ratio) u10) time-factor)
  )
)

;; Public functions
(define-public (add-productivity-app (name (string-ascii 100)) (description (string-ascii 300)) (promised-simplification uint) (time-invested uint))
  (let (
    (app-id (+ (var-get total-apps-tracked) u1))
    (current-user-apps (get total-apps-installed (default-to { total-apps-installed: u0, total-apps-abandoned: u0, highest-complexity-score: u0, total-setup-hours: u0, minimalism-attempts: u0, current-paradox-level: u0, enlightenment-stage: "blissful-ignorance" } (map-get? user-paradox-stats { user: tx-sender }))))
    (complexity-score (* (len description) u2)) ;; Complexity based on description length
    (irony-score (calculate-irony-score promised-simplification complexity-score))
  )
    (asserts! (< current-user-apps MAX-APPS-PER-USER) ERR-MAXIMUM-APPS-REACHED)
    (asserts! (<= promised-simplification MAX-COMPLEXITY-SCORE) ERR-INVALID-COMPLEXITY-SCORE)
    
    (map-set productivity-apps { app-id: app-id }
      {
        owner: tx-sender,
        name: name,
        description: description,
        complexity-score: complexity-score,
        promised-simplification: promised-simplification,
        actual-complexity: complexity-score,
        time-invested: time-invested,
        abandonment-date: none,
        irony-rating: irony-score,
        is-abandoned: false
      }
    )
    
    (let ((app-data (unwrap! (map-get? productivity-apps { app-id: app-id }) ERR-APP-NOT-FOUND)))
      (unwrap! (update-user-paradox-stats tx-sender app-data) ERR-NOT-AUTHORIZED)
    )
    
    ;; Update global stats
    (var-set total-apps-tracked app-id)
    (var-set global-complexity-index (+ (var-get global-complexity-index) complexity-score))
    (var-set peak-irony-score (max (var-get peak-irony-score) irony-score))
    
    (ok app-id)
  )
)

(define-public (abandon-productivity-app (app-id uint) (reason (string-ascii 200)))
  (let (
    (app-data (unwrap! (map-get? productivity-apps { app-id: app-id }) ERR-APP-NOT-FOUND))
    (disillusionment (calculate-disillusionment-score 
                       (get promised-simplification app-data) 
                       (/ (get promised-simplification app-data) u2)
                       (get time-invested app-data)))
  )
    (asserts! (is-eq (get owner app-data) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (get is-abandoned app-data)) ERR-METHODOLOGY-ALREADY-ABANDONED)
    
    (let (
      (abandoned-app (merge app-data 
        {
          abandonment-date: (some stacks-block-height),
          is-abandoned: true
        }
      ))
    )
      (map-set productivity-apps { app-id: app-id } abandoned-app)
      (unwrap! (update-user-paradox-stats tx-sender abandoned-app) ERR-NOT-AUTHORIZED)
      
      ;; Update global abandonment count
      (var-set total-abandoned-methodologies (+ (var-get total-abandoned-methodologies) u1))
      
      (ok disillusionment)
    )
  )
)

(define-public (create-workflow-setup (name (string-ascii 100)) (apps-used uint) (setup-hours uint) (simplicity-goal uint))
  (let (
    (setup-id (+ (get total-apps-installed (default-to { total-apps-installed: u0, total-apps-abandoned: u0, highest-complexity-score: u0, total-setup-hours: u0, minimalism-attempts: u0, current-paradox-level: u0, enlightenment-stage: "blissful-ignorance" } (map-get? user-paradox-stats { user: tx-sender }))) u1))
    (actual-complexity (* apps-used u50)) ;; Each app adds 50 complexity points
    (paradox-index (calculate-paradox-index simplicity-goal actual-complexity apps-used))
  )
    (asserts! (<= simplicity-goal MAX-COMPLEXITY-SCORE) ERR-INVALID-MINIMALISM-RATING)
    
    (map-set workflow-setups { setup-id: setup-id }
      {
        owner: tx-sender,
        name: name,
        total-apps-used: apps-used,
        setup-time-hours: setup-hours,
        maintenance-hours: u0,
        simplicity-goal-score: simplicity-goal,
        actual-complexity-score: actual-complexity,
        paradox-index: paradox-index,
        productivity-achieved: (if (> paradox-index u500) -10 5),
        last-modified: stacks-block-height
      }
    )
    
    (ok setup-id)
  )
)

(define-public (record-methodology-abandonment (methodology-name (string-ascii 50)) (reason (string-ascii 200)) (complexity-introduced uint) (simplicity-promised uint))
  (let (
    (disillusionment-score (calculate-disillusionment-score simplicity-promised (/ simplicity-promised u3) complexity-introduced))
  )
    (asserts! (<= complexity-introduced MAX-COMPLEXITY-SCORE) ERR-INVALID-COMPLEXITY-SCORE)
    (asserts! (<= simplicity-promised MAX-COMPLEXITY-SCORE) ERR-INVALID-MINIMALISM-RATING)
    
    (map-set methodology-graveyard { user: tx-sender, methodology-name: methodology-name }
      {
        adoption-date: (- stacks-block-height u100), ;; Assume adopted 100 blocks ago
        abandonment-date: stacks-block-height,
        reason-for-abandonment: reason,
        complexity-introduced: complexity-introduced,
        simplicity-promised: simplicity-promised,
        disillusionment-score: disillusionment-score
      }
    )
    
    (var-set total-abandoned-methodologies (+ (var-get total-abandoned-methodologies) u1))
    
    (ok disillusionment-score)
  )
)

(define-public (track-minimalism-attempt (goal (string-ascii 200)) (tools-count uint) (time-spent uint))
  (let (
    (tracker-id (+ (var-get total-apps-tracked) u1000)) ;; Offset to avoid conflicts
    (complexity-created (* tools-count u25)) ;; Each tool adds complexity
    (irony-level (if (> tools-count u5) (* tools-count u20) u0)) ;; High irony for many tools
  )
    (map-set digital-minimalism-tracker { tracker-id: tracker-id }
      {
        owner: tx-sender,
        goal: goal,
        tools-used-to-achieve-goal: tools-count,
        time-spent-optimizing: time-spent,
        complexity-created: complexity-created,
        minimalism-achieved: (if (< tools-count u3) u80 u20),
        irony-level: irony-level,
        self-awareness: (> irony-level u100)
      }
    )
    
    ;; Update user stats to reflect new minimalism attempt
    (let (
      (current-stats (default-to { total-apps-installed: u0, total-apps-abandoned: u0, highest-complexity-score: u0, total-setup-hours: u0, minimalism-attempts: u0, current-paradox-level: u0, enlightenment-stage: "blissful-ignorance" } (map-get? user-paradox-stats { user: tx-sender })))
      (new-attempts (+ (get minimalism-attempts current-stats) u1))
    )
      (map-set user-paradox-stats { user: tx-sender }
        (merge current-stats { minimalism-attempts: new-attempts })
      )
    )
    
    (ok tracker-id)
  )
)

(define-public (update-app-complexity (app-id uint) (new-complexity uint))
  (let (
    (app-data (unwrap! (map-get? productivity-apps { app-id: app-id }) ERR-APP-NOT-FOUND))
    (new-irony-score (calculate-irony-score (get promised-simplification app-data) new-complexity))
  )
    (asserts! (is-eq (get owner app-data) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-complexity MAX-COMPLEXITY-SCORE) ERR-INVALID-COMPLEXITY-SCORE)
    
    (map-set productivity-apps { app-id: app-id }
      (merge app-data 
        {
          actual-complexity: new-complexity,
          irony-rating: new-irony-score
        }
      )
    )
    
    (var-set peak-irony-score (max (var-get peak-irony-score) new-irony-score))
    
    (ok new-irony-score)
  )
)

