;; Glassblowing Kiln Scheduler Smart Contract
;; Manages kiln firing schedules, annealing cycles, artwork tracking, and studio access coordination

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-schedule-conflict (err u105))
(define-constant err-invalid-status (err u106))

;; Data Variables
(define-data-var kiln-counter uint u0)
(define-data-var firing-counter uint u0)
(define-data-var artwork-counter uint u0)
(define-data-var maintenance-counter uint u0)

;; Kiln Registry
(define-map kilns
    { kiln-id: uint }
    {
        studio: principal,
        kiln-name: (string-ascii 50),
        kiln-type: (string-ascii 30),
        max-temp-celsius: uint,
        capacity-cubic-ft: uint,
        location: (string-ascii 100),
        status: (string-ascii 20),
        total-firings: uint,
        operational-hours: uint,
        last-maintenance: uint,
        created-at: uint
    }
)

;; Firing Schedules
(define-map firing-schedules
    { firing-id: uint }
    {
        kiln-id: uint,
        artist: principal,
        start-time: uint,
        estimated-duration: uint,
        actual-end-time: uint,
        firing-type: (string-ascii 30),
        target-temp: uint,
        ramp-rate-per-hour: uint,
        hold-time: uint,
        status: (string-ascii 20),
        energy-consumed-kwh: uint,
        notes: (string-ascii 200)
    }
)

;; Annealing Cycles
(define-map annealing-cycles
    { firing-id: uint }
    {
        anneal-temp: uint,
        cool-rate-per-hour: uint,
        total-anneal-time: uint,
        phase-count: uint,
        current-phase: uint,
        stress-relief-complete: bool,
        cycle-notes: (string-ascii 200)
    }
)

;; Artwork Tracking
(define-map artworks
    { artwork-id: uint }
    {
        artist: principal,
        firing-id: uint,
        artwork-title: (string-ascii 100),
        glass-type: (string-ascii 50),
        technique: (string-ascii 50),
        dimensions: (string-ascii 50),
        weight-kg: uint,
        creation-date: uint,
        firing-date: uint,
        completion-date: uint,
        status: (string-ascii 20)
    }
)

;; Studio Access
(define-map studio-permissions
    { kiln-id: uint, user: principal }
    { can-schedule: bool, can-operate: bool, access-level: (string-ascii 20) }
)

;; Maintenance Logs
(define-map maintenance-logs
    { log-id: uint }
    {
        kiln-id: uint,
        technician: principal,
        maintenance-date: uint,
        maintenance-type: (string-ascii 50),
        issues-found: (string-ascii 200),
        repairs-made: (string-ascii 200),
        next-maintenance-due: uint,
        safety-certified: bool
    }
)

;; Read-only functions

(define-read-only (get-kiln (kiln-id uint))
    (ok (map-get? kilns { kiln-id: kiln-id }))
)

(define-read-only (get-firing-schedule (firing-id uint))
    (ok (map-get? firing-schedules { firing-id: firing-id }))
)

(define-read-only (get-annealing-cycle (firing-id uint))
    (ok (map-get? annealing-cycles { firing-id: firing-id }))
)

(define-read-only (get-artwork (artwork-id uint))
    (ok (map-get? artworks { artwork-id: artwork-id }))
)

(define-read-only (get-maintenance-log (log-id uint))
    (ok (map-get? maintenance-logs { log-id: log-id }))
)

(define-read-only (check-studio-permission (kiln-id uint) (user principal))
    (ok (map-get? studio-permissions { kiln-id: kiln-id, user: user }))
)

(define-read-only (get-kiln-counter)
    (ok (var-get kiln-counter))
)

(define-read-only (get-firing-counter)
    (ok (var-get firing-counter))
)

(define-read-only (get-artwork-counter)
    (ok (var-get artwork-counter))
)

;; Private functions

(define-private (has-kiln-access (kiln-id uint) (user principal))
    (let ((kiln (unwrap! (map-get? kilns { kiln-id: kiln-id }) false)))
        (or
            (is-eq user (get studio kiln))
            (is-eq user contract-owner)
            (match (map-get? studio-permissions { kiln-id: kiln-id, user: user })
                perm (get can-operate perm)
                false
            )
        )
    )
)

(define-private (can-schedule-firing (kiln-id uint) (user principal))
    (let ((kiln (unwrap! (map-get? kilns { kiln-id: kiln-id }) false)))
        (or
            (is-eq user (get studio kiln))
            (is-eq user contract-owner)
            (match (map-get? studio-permissions { kiln-id: kiln-id, user: user })
                perm (get can-schedule perm)
                false
            )
        )
    )
)

;; Public functions

;; Register new kiln
(define-public (register-kiln
    (kiln-name (string-ascii 50))
    (kiln-type (string-ascii 30))
    (max-temp-celsius uint)
    (capacity-cubic-ft uint)
    (location (string-ascii 100)))
    (let
        (
            (new-kiln-id (+ (var-get kiln-counter) u1))
        )
        (asserts! (> max-temp-celsius u0) err-invalid-input)
        (asserts! (> capacity-cubic-ft u0) err-invalid-input)
        
        (map-set kilns
            { kiln-id: new-kiln-id }
            {
                studio: tx-sender,
                kiln-name: kiln-name,
                kiln-type: kiln-type,
                max-temp-celsius: max-temp-celsius,
                capacity-cubic-ft: capacity-cubic-ft,
                location: location,
                status: "available",
                total-firings: u0,
                operational-hours: u0,
                last-maintenance: block-height,
                created-at: block-height
            }
        )
        
        (var-set kiln-counter new-kiln-id)
        (ok new-kiln-id)
    )
)

;; Schedule firing
(define-public (schedule-firing
    (kiln-id uint)
    (start-time uint)
    (estimated-duration uint)
    (firing-type (string-ascii 30))
    (target-temp uint)
    (ramp-rate-per-hour uint)
    (hold-time uint)
    (notes (string-ascii 200)))
    (let
        (
            (new-firing-id (+ (var-get firing-counter) u1))
            (kiln (unwrap! (map-get? kilns { kiln-id: kiln-id }) err-not-found))
        )
        (asserts! (can-schedule-firing kiln-id tx-sender) err-unauthorized)
        (asserts! (is-eq (get status kiln) "available") err-schedule-conflict)
        (asserts! (<= target-temp (get max-temp-celsius kiln)) err-invalid-input)
        (asserts! (> estimated-duration u0) err-invalid-input)
        
        (map-set firing-schedules
            { firing-id: new-firing-id }
            {
                kiln-id: kiln-id,
                artist: tx-sender,
                start-time: start-time,
                estimated-duration: estimated-duration,
                actual-end-time: u0,
                firing-type: firing-type,
                target-temp: target-temp,
                ramp-rate-per-hour: ramp-rate-per-hour,
                hold-time: hold-time,
                status: "scheduled",
                energy-consumed-kwh: u0,
                notes: notes
            }
        )
        
        (map-set kilns
            { kiln-id: kiln-id }
            (merge kiln { status: "reserved" })
        )
        
        (var-set firing-counter new-firing-id)
        (ok new-firing-id)
    )
)

;; Start firing
(define-public (start-firing (firing-id uint))
    (let
        (
            (firing (unwrap! (map-get? firing-schedules { firing-id: firing-id }) err-not-found))
            (kiln-id (get kiln-id firing))
            (kiln (unwrap! (map-get? kilns { kiln-id: kiln-id }) err-not-found))
        )
        (asserts! (has-kiln-access kiln-id tx-sender) err-unauthorized)
        (asserts! (is-eq (get status firing) "scheduled") err-invalid-status)
        
        (map-set firing-schedules
            { firing-id: firing-id }
            (merge firing { status: "in-progress" })
        )
        
        (map-set kilns
            { kiln-id: kiln-id }
            (merge kiln { status: "firing" })
        )
        (ok true)
    )
)

;; Complete firing
(define-public (complete-firing (firing-id uint) (energy-consumed-kwh uint))
    (let
        (
            (firing (unwrap! (map-get? firing-schedules { firing-id: firing-id }) err-not-found))
            (kiln-id (get kiln-id firing))
            (kiln (unwrap! (map-get? kilns { kiln-id: kiln-id }) err-not-found))
            (duration (- block-height (get start-time firing)))
            (new-total-firings (+ (get total-firings kiln) u1))
            (new-operational-hours (+ (get operational-hours kiln) duration))
        )
        (asserts! (has-kiln-access kiln-id tx-sender) err-unauthorized)
        (asserts! (is-eq (get status firing) "in-progress") err-invalid-status)
        
        (map-set firing-schedules
            { firing-id: firing-id }
            (merge firing {
                actual-end-time: block-height,
                status: "completed",
                energy-consumed-kwh: energy-consumed-kwh
            })
        )
        
        (map-set kilns
            { kiln-id: kiln-id }
            (merge kiln {
                status: "annealing",
                total-firings: new-total-firings,
                operational-hours: new-operational-hours
            })
        )
        (ok true)
    )
)

;; Configure annealing cycle
(define-public (configure-annealing
    (firing-id uint)
    (anneal-temp uint)
    (cool-rate-per-hour uint)
    (total-anneal-time uint)
    (phase-count uint)
    (notes (string-ascii 200)))
    (let
        (
            (firing (unwrap! (map-get? firing-schedules { firing-id: firing-id }) err-not-found))
            (kiln-id (get kiln-id firing))
        )
        (asserts! (has-kiln-access kiln-id tx-sender) err-unauthorized)
        (asserts! (> total-anneal-time u0) err-invalid-input)
        
        (map-set annealing-cycles
            { firing-id: firing-id }
            {
                anneal-temp: anneal-temp,
                cool-rate-per-hour: cool-rate-per-hour,
                total-anneal-time: total-anneal-time,
                phase-count: phase-count,
                current-phase: u0,
                stress-relief-complete: false,
                cycle-notes: notes
            }
        )
        (ok true)
    )
)

;; Complete annealing
(define-public (complete-annealing (firing-id uint))
    (let
        (
            (firing (unwrap! (map-get? firing-schedules { firing-id: firing-id }) err-not-found))
            (kiln-id (get kiln-id firing))
            (kiln (unwrap! (map-get? kilns { kiln-id: kiln-id }) err-not-found))
            (anneal (unwrap! (map-get? annealing-cycles { firing-id: firing-id }) err-not-found))
        )
        (asserts! (has-kiln-access kiln-id tx-sender) err-unauthorized)
        
        (map-set annealing-cycles
            { firing-id: firing-id }
            (merge anneal { stress-relief-complete: true })
        )
        
        (map-set kilns
            { kiln-id: kiln-id }
            (merge kiln { status: "available" })
        )
        (ok true)
    )
)

;; Create artwork record
(define-public (create-artwork
    (firing-id uint)
    (artwork-title (string-ascii 100))
    (glass-type (string-ascii 50))
    (technique (string-ascii 50))
    (dimensions (string-ascii 50))
    (weight-kg uint))
    (let
        (
            (new-artwork-id (+ (var-get artwork-counter) u1))
            (firing (unwrap! (map-get? firing-schedules { firing-id: firing-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get artist firing)) err-unauthorized)
        
        (map-set artworks
            { artwork-id: new-artwork-id }
            {
                artist: tx-sender,
                firing-id: firing-id,
                artwork-title: artwork-title,
                glass-type: glass-type,
                technique: technique,
                dimensions: dimensions,
                weight-kg: weight-kg,
                creation-date: block-height,
                firing-date: (get start-time firing),
                completion-date: u0,
                status: "in-production"
            }
        )
        
        (var-set artwork-counter new-artwork-id)
        (ok new-artwork-id)
    )
)

;; Complete artwork
(define-public (complete-artwork (artwork-id uint))
    (let
        (
            (artwork (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get artist artwork)) err-unauthorized)
        
        (map-set artworks
            { artwork-id: artwork-id }
            (merge artwork {
                completion-date: block-height,
                status: "completed"
            })
        )
        (ok true)
    )
)

;; Grant studio access
(define-public (grant-studio-access
    (kiln-id uint)
    (user principal)
    (can-schedule bool)
    (can-operate bool)
    (access-level (string-ascii 20)))
    (let
        (
            (kiln (unwrap! (map-get? kilns { kiln-id: kiln-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get studio kiln)) err-unauthorized)
        
        (map-set studio-permissions
            { kiln-id: kiln-id, user: user }
            { can-schedule: can-schedule, can-operate: can-operate, access-level: access-level }
        )
        (ok true)
    )
)

;; Log maintenance
(define-public (log-maintenance
    (kiln-id uint)
    (maintenance-type (string-ascii 50))
    (issues-found (string-ascii 200))
    (repairs-made (string-ascii 200))
    (next-maintenance-due uint)
    (safety-certified bool))
    (let
        (
            (new-log-id (+ (var-get maintenance-counter) u1))
            (kiln (unwrap! (map-get? kilns { kiln-id: kiln-id }) err-not-found))
        )
        (asserts! (has-kiln-access kiln-id tx-sender) err-unauthorized)
        
        (map-set maintenance-logs
            { log-id: new-log-id }
            {
                kiln-id: kiln-id,
                technician: tx-sender,
                maintenance-date: block-height,
                maintenance-type: maintenance-type,
                issues-found: issues-found,
                repairs-made: repairs-made,
                next-maintenance-due: next-maintenance-due,
                safety-certified: safety-certified
            }
        )
        
        (map-set kilns
            { kiln-id: kiln-id }
            (merge kiln { last-maintenance: block-height })
        )
        
        (var-set maintenance-counter new-log-id)
        (ok new-log-id)
    )
)

;; Update kiln status
(define-public (update-kiln-status (kiln-id uint) (new-status (string-ascii 20)))
    (let
        (
            (kiln (unwrap! (map-get? kilns { kiln-id: kiln-id }) err-not-found))
        )
        (asserts! (has-kiln-access kiln-id tx-sender) err-unauthorized)
        
        (map-set kilns
            { kiln-id: kiln-id }
            (merge kiln { status: new-status })
        )
        (ok true)
    )
)

