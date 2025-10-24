;; LogisLink - Supply Chain Tracking Smart Contract
;; A decentralized supply chain tracker secured by Bitcoin through Stacks

;; Constants
(define-constant contract-creator tx-sender)
(define-constant err-creator-only (err u100))
(define-constant err-cargo-not-found (err u101))
(define-constant err-permission-denied (err u102))
(define-constant err-cargo-exists (err u103))
(define-constant err-invalid-state (err u104))

;; Data Variables
(define-data-var cargo-index uint u0)

;; Cargo State Options
(define-constant STATE-CREATED u0)
(define-constant STATE-MOVING u1)
(define-constant STATE-COMPLETED u2)
(define-constant STATE-VALIDATED u3)

;; Data Maps
(define-map cargo-registry
    { cargo-id: uint }
    {
        cargo-description: (string-ascii 100),
        creator: principal,
        current-handler: principal,
        state: uint,
        creation-time: uint,
        modification-time: uint,
        origin-address: (string-ascii 100),
        target-address: (string-ascii 100)
    }
)

(define-map cargo-timeline
    { cargo-id: uint, entry: uint }
    {
        handler: principal,
        state: uint,
        coordinates: (string-ascii 100),
        entry-time: uint,
        comment: (string-ascii 256)
    }
)

(define-map cargo-entry-tracker
    { cargo-id: uint }
    { entries: uint }
)

(define-map trusted-partners
    { partner: principal, creator: principal }
    { trusted: bool }
)

;; Read-only functions
(define-read-only (fetch-cargo (cargo-id uint))
    (map-get? cargo-registry { cargo-id: cargo-id })
)

(define-read-only (fetch-entry (cargo-id uint) (entry uint))
    (map-get? cargo-timeline { cargo-id: cargo-id, entry: entry })
)

(define-read-only (fetch-entry-count (cargo-id uint))
    (default-to { entries: u0 } (map-get? cargo-entry-tracker { cargo-id: cargo-id }))
)

(define-read-only (check-partner-trust (partner principal) (creator principal))
    (default-to false (get trusted (map-get? trusted-partners { partner: partner, creator: creator })))
)

;; Private functions
(define-private (add-entry-count (cargo-id uint))
    (let
        (
            (current-entries (get entries (fetch-entry-count cargo-id)))
            (new-entries (+ current-entries u1))
        )
        (map-set cargo-entry-tracker
            { cargo-id: cargo-id }
            { entries: new-entries }
        )
        new-entries
    )
)

;; Public functions
(define-public (register-cargo (cargo-description (string-ascii 100)) (origin-address (string-ascii 100)) (target-address (string-ascii 100)))
    (let
        (
            (cargo-id (var-get cargo-index))
            (current-height stacks-block-height)
        )
        ;; Create cargo entry
        (map-set cargo-registry
            { cargo-id: cargo-id }
            {
                cargo-description: cargo-description,
                creator: tx-sender,
                current-handler: tx-sender,
                state: STATE-CREATED,
                creation-time: current-height,
                modification-time: current-height,
                origin-address: origin-address,
                target-address: target-address
            }
        )
        ;; Initialize entry tracker
        (map-set cargo-entry-tracker
            { cargo-id: cargo-id }
            { entries: u0 }
        )
        ;; Record initial timeline entry
        (map-set cargo-timeline
            { cargo-id: cargo-id, entry: u0 }
            {
                handler: tx-sender,
                state: STATE-CREATED,
                coordinates: origin-address,
                entry-time: current-height,
                comment: "Cargo registered and created"
            }
        )
        ;; Increment entry count
        (add-entry-count cargo-id)
        ;; Increment cargo index
        (var-set cargo-index (+ cargo-id u1))
        (ok cargo-id)
    )
)

(define-public (modify-cargo-state (cargo-id uint) (new-state uint) (coordinates (string-ascii 100)) (comment (string-ascii 256)))
    (let
        (
            (cargo-info (unwrap! (fetch-cargo cargo-id) err-cargo-not-found))
            (next-entry (get entries (fetch-entry-count cargo-id)))
            (current-height stacks-block-height)
        )
        ;; Check if caller is current handler or trusted partner
        (asserts! (or 
            (is-eq tx-sender (get current-handler cargo-info))
            (check-partner-trust tx-sender (get creator cargo-info))
        ) err-permission-denied)
        
        ;; Validate state
        (asserts! (<= new-state STATE-VALIDATED) err-invalid-state)
        
        ;; Update cargo
        (map-set cargo-registry
            { cargo-id: cargo-id }
            (merge cargo-info {
                state: new-state,
                modification-time: current-height
            })
        )
        
        ;; Add timeline entry
        (map-set cargo-timeline
            { cargo-id: cargo-id, entry: next-entry }
            {
                handler: tx-sender,
                state: new-state,
                coordinates: coordinates,
                entry-time: current-height,
                comment: comment
            }
        )
        
        ;; Increment entry count
        (add-entry-count cargo-id)
        (ok true)
    )
)

(define-public (transfer-cargo (cargo-id uint) (new-handler principal) (coordinates (string-ascii 100)) (comment (string-ascii 256)))
    (let
        (
            (cargo-info (unwrap! (fetch-cargo cargo-id) err-cargo-not-found))
            (next-entry (get entries (fetch-entry-count cargo-id)))
            (current-height stacks-block-height)
        )
        ;; Check if caller is current handler or trusted partner
        (asserts! (or 
            (is-eq tx-sender (get current-handler cargo-info))
            (check-partner-trust tx-sender (get creator cargo-info))
        ) err-permission-denied)
        
        ;; Update cargo handler
        (map-set cargo-registry
            { cargo-id: cargo-id }
            (merge cargo-info {
                current-handler: new-handler,
                modification-time: current-height,
                state: STATE-MOVING
            })
        )
        
        ;; Add timeline entry
        (map-set cargo-timeline
            { cargo-id: cargo-id, entry: next-entry }
            {
                handler: new-handler,
                state: STATE-MOVING,
                coordinates: coordinates,
                entry-time: current-height,
                comment: comment
            }
        )
        
        ;; Increment entry count
        (add-entry-count cargo-id)
        (ok true)
    )
)

(define-public (add-trusted-partner (partner principal))
    (begin
        (map-set trusted-partners
            { partner: partner, creator: tx-sender }
            { trusted: true }
        )
        (ok true)
    )
)

(define-public (remove-trusted-partner (partner principal))
    (begin
        (map-set trusted-partners
            { partner: partner, creator: tx-sender }
            { trusted: false }
        )
        (ok true)
    )
)