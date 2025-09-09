;; SpaceColony - Intergalactic Resource Distribution System
;; A decentralized system for distributing mining rewards to colonist shareholders

;; Constants
(define-constant COLONY_COMMANDER tx-sender)
(define-constant ERR_COMMANDER_ONLY (err u300))
(define-constant ERR_NOT_COLONIST (err u301))
(define-constant ERR_INSUFFICIENT_SHARES (err u302))
(define-constant ERR_ALREADY_HARVESTED (err u303))
(define-constant ERR_NO_RESOURCES (err u304))
(define-constant ERR_INVALID_SHARES (err u305))
(define-constant ERR_MINING_SITE_NOT_FOUND (err u306))

;; Data Variables
(define-data-var total-colony-shares uint u1000000)
(define-data-var mining-site-id uint u0)

;; Data Maps
(define-map colonist-shares principal uint)
(define-map mining-sites uint {
    total-crystals: uint,
    crystals-per-share: uint,
    discovered-at: uint,
    is-operational: bool
})
(define-map resource-harvests {site-id: uint, colonist: principal} bool)

;; Private Functions
(define-private (calculate-colonist-yield (colonist principal) (site-id uint))
    (let (
        (colonist-ownership (default-to u0 (map-get? colonist-shares colonist)))
        (site-data (unwrap! (map-get? mining-sites site-id) (err ERR_MINING_SITE_NOT_FOUND)))
    )
    (ok (* colonist-ownership (get crystals-per-share site-data)))
    )
)

(define-private (is-colony-commander)
    (is-eq tx-sender COLONY_COMMANDER)
)

;; Public Functions

;; Assign shares to a colonist
(define-public (assign-colonist-shares (colonist principal) (share-amount uint))
    (begin
        (asserts! (is-colony-commander) ERR_COMMANDER_ONLY)
        (asserts! (> share-amount u0) ERR_INVALID_SHARES)
        (ok (map-set colonist-shares colonist share-amount))
    )
)

;; Trade shares between colonists
(define-public (trade-shares (recipient principal) (share-amount uint))
    (let (
        (sender-shares (default-to u0 (map-get? colonist-shares tx-sender)))
    )
    (asserts! (>= sender-shares share-amount) ERR_INSUFFICIENT_SHARES)
    (asserts! (> share-amount u0) ERR_INVALID_SHARES)
    
    (map-set colonist-shares tx-sender (- sender-shares share-amount))
    (map-set colonist-shares recipient (+ (default-to u0 (map-get? colonist-shares recipient)) share-amount))
    (ok true)
    )
)

;; Establish a new mining site
(define-public (establish-mining-site (total-crystals uint))
    (let (
        (new-site-id (+ (var-get mining-site-id) u1))
        (crystals-per-colony-share (/ total-crystals (var-get total-colony-shares)))
    )
    (asserts! (is-colony-commander) ERR_COMMANDER_ONLY)
    (asserts! (> total-crystals u0) ERR_INVALID_SHARES)
    
    (var-set mining-site-id new-site-id)
    (map-set mining-sites new-site-id {
        total-crystals: total-crystals,
        crystals-per-share: crystals-per-colony-share,
        discovered-at: stacks-block-height,
        is-operational: true
    })
    (ok new-site-id)
    )
)

;; Harvest resources from a mining site
(define-public (harvest-resources (site-id uint))
    (let (
        (colonist-ownership (default-to u0 (map-get? colonist-shares tx-sender)))
        (site-data (unwrap! (map-get? mining-sites site-id) ERR_MINING_SITE_NOT_FOUND))
        (already-harvested (default-to false (map-get? resource-harvests {site-id: site-id, colonist: tx-sender})))
        (crystal-yield (unwrap! (calculate-colonist-yield tx-sender site-id) ERR_NO_RESOURCES))
    )
    (asserts! (> colonist-ownership u0) ERR_NOT_COLONIST)
    (asserts! (not already-harvested) ERR_ALREADY_HARVESTED)
    (asserts! (get is-operational site-data) ERR_MINING_SITE_NOT_FOUND)
    (asserts! (> crystal-yield u0) ERR_NO_RESOURCES)
    
    (map-set resource-harvests {site-id: site-id, colonist: tx-sender} true)
    (ok crystal-yield)
    )
)

;; Shutdown a mining site
(define-public (shutdown-site (site-id uint))
    (let (
        (site-data (unwrap! (map-get? mining-sites site-id) ERR_MINING_SITE_NOT_FOUND))
    )
    (asserts! (is-colony-commander) ERR_COMMANDER_ONLY)
    
    (map-set mining-sites site-id (merge site-data {is-operational: false}))
    (ok true)
    )
)

;; Read-only Functions

;; Get colonist's share allocation
(define-read-only (get-colonist-shares (colonist principal))
    (default-to u0 (map-get? colonist-shares colonist))
)

;; Get mining site information
(define-read-only (get-mining-site (site-id uint))
    (map-get? mining-sites site-id)
)

;; Check if resources have been harvested
(define-read-only (has-harvested-resources (site-id uint) (colonist principal))
    (default-to false (map-get? resource-harvests {site-id: site-id, colonist: colonist}))
)

;; Get total colony shares
(define-read-only (get-total-colony-shares)
    (var-get total-colony-shares)
)

;; Get current mining site ID
(define-read-only (get-current-site-id)
    (var-get mining-site-id)
)

;; Calculate potential crystal yield for a colonist
(define-read-only (get-potential-yield (colonist principal) (site-id uint))
    (calculate-colonist-yield colonist site-id)
)