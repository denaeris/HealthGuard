;; title: HealthGuard
;; version: 1.0.0
;; summary: Healthcare resilience pool tokenizing pandemic preparedness infrastructure
;; description: A comprehensive smart contract for managing healthcare resilience pools,
;;              biodefense capabilities, and medical supply chain robustness through tokenization

;; traits
;;

;; token definitions
;; SIP-010 fungible token for HealthGuard resilience pool tokens
(define-fungible-token healthguard-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-pool-not-found (err u104))
(define-constant err-infrastructure-not-found (err u105))
(define-constant err-already-exists (err u106))
(define-constant err-pool-inactive (err u107))
(define-constant err-minimum-stake-not-met (err u108))

;; Minimum stake required for pool participation (1000 tokens)
(define-constant minimum-stake u1000000000)

;; data vars
;;
(define-data-var total-pools uint u0)
(define-data-var total-infrastructure-assets uint u0)
(define-data-var contract-paused bool false)

;; data maps
;;

;; Resilience pool information
(define-map resilience-pools
    { pool-id: uint }
    {
        name: (string-ascii 50),
        pool-type: (string-ascii 30),  ;; "pandemic-prep", "biodefense", "supply-chain"
        total-staked: uint,
        total-participants: uint,
        active: bool,
        created-at: uint,
        risk-score: uint  ;; 0-100 scale
    }
)

;; Infrastructure assets (hospitals, labs, supply depots, etc.)
(define-map infrastructure-assets
    { asset-id: uint }
    {
        name: (string-ascii 100),
        asset-type: (string-ascii 30),  ;; "hospital", "lab", "depot", "research-facility"
        location: (string-ascii 50),
        capacity: uint,
        pool-id: uint,
        valuation: uint,
        operational: bool,
        last-audit: uint
    }
)

;; User stakes in resilience pools
(define-map pool-stakes
    { user: principal, pool-id: uint }
    {
        amount: uint,
        staked-at: uint,
        rewards-earned: uint
    }
)

;; Pool managers (authorized to manage specific pools)
(define-map pool-managers
    { manager: principal, pool-id: uint }
    { authorized: bool }
)

;; Biodefense capability tracking
(define-map biodefense-capabilities
    { capability-id: uint }
    {
        name: (string-ascii 100),
        category: (string-ascii 30),  ;; "vaccine-prod", "diagnostic", "treatment", "surveillance"
        pool-id: uint,
        capacity-units: uint,
        readiness-level: uint  ;; 1-5 scale
    }
)

;; Supply chain metrics
(define-map supply-chain-metrics
    { pool-id: uint }
    {
        total-suppliers: uint,
        redundancy-level: uint,  ;; percentage
        avg-delivery-time: uint,  ;; in blocks
        reliability-score: uint  ;; 0-100
    }
)

;; User token balances (for tracking)
(define-map token-balances
    { user: principal }
    { balance: uint }
)

;; public functions
;;

;; Initialize a new resilience pool
(define-public (create-resilience-pool
    (name (string-ascii 50))
    (pool-type (string-ascii 30))
    (risk-score uint))
    (let
        (
            (new-pool-id (+ (var-get total-pools) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= risk-score u100) err-invalid-amount)

        (map-set resilience-pools
            { pool-id: new-pool-id }
            {
                name: name,
                pool-type: pool-type,
                total-staked: u0,
                total-participants: u0,
                active: true,
                created-at: stacks-block-height,
                risk-score: risk-score
            }
        )

        (var-set total-pools new-pool-id)
        (ok new-pool-id)
    )
)

;; Stake tokens in a resilience pool
(define-public (stake-in-pool (pool-id uint) (amount uint))
    (let
        (
            (pool (unwrap! (map-get? resilience-pools { pool-id: pool-id }) err-pool-not-found))
            (current-stake (default-to
                { amount: u0, staked-at: u0, rewards-earned: u0 }
                (map-get? pool-stakes { user: tx-sender, pool-id: pool-id })
            ))
        )
        (asserts! (not (var-get contract-paused)) err-not-authorized)
        (asserts! (get active pool) err-pool-inactive)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= amount minimum-stake) err-minimum-stake-not-met)

        ;; Mint tokens to represent the stake
        (try! (ft-mint? healthguard-token amount tx-sender))

        ;; Update pool stake
        (map-set pool-stakes
            { user: tx-sender, pool-id: pool-id }
            {
                amount: (+ (get amount current-stake) amount),
                staked-at: stacks-block-height,
                rewards-earned: (get rewards-earned current-stake)
            }
        )

        ;; Update pool totals
        (map-set resilience-pools
            { pool-id: pool-id }
            (merge pool {
                total-staked: (+ (get total-staked pool) amount),
                total-participants: (if (is-eq (get amount current-stake) u0)
                    (+ (get total-participants pool) u1)
                    (get total-participants pool))
            })
        )

        (ok true)
    )
)

;; Unstake tokens from a resilience pool
(define-public (unstake-from-pool (pool-id uint) (amount uint))
    (let
        (
            (pool (unwrap! (map-get? resilience-pools { pool-id: pool-id }) err-pool-not-found))
            (current-stake (unwrap!
                (map-get? pool-stakes { user: tx-sender, pool-id: pool-id })
                err-insufficient-balance
            ))
        )
        (asserts! (>= (get amount current-stake) amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Burn tokens
        (try! (ft-burn? healthguard-token amount tx-sender))

        ;; Update stake
        (map-set pool-stakes
            { user: tx-sender, pool-id: pool-id }
            (merge current-stake {
                amount: (- (get amount current-stake) amount)
            })
        )

        ;; Update pool totals
        (map-set resilience-pools
            { pool-id: pool-id }
            (merge pool {
                total-staked: (- (get total-staked pool) amount)
            })
        )

        (ok true)
    )
)

;; Add infrastructure asset to a pool
(define-public (add-infrastructure-asset
    (name (string-ascii 100))
    (asset-type (string-ascii 30))
    (location (string-ascii 50))
    (capacity uint)
    (pool-id uint)
    (valuation uint))
    (let
        (
            (new-asset-id (+ (var-get total-infrastructure-assets) u1))
            (pool (unwrap! (map-get? resilience-pools { pool-id: pool-id }) err-pool-not-found))
        )
        (asserts! (is-authorized-manager tx-sender pool-id) err-not-authorized)

        (map-set infrastructure-assets
            { asset-id: new-asset-id }
            {
                name: name,
                asset-type: asset-type,
                location: location,
                capacity: capacity,
                pool-id: pool-id,
                valuation: valuation,
                operational: true,
                last-audit: stacks-block-height
            }
        )

        (var-set total-infrastructure-assets new-asset-id)
        (ok new-asset-id)
    )
)

;; Register biodefense capability
(define-public (register-biodefense-capability
    (name (string-ascii 100))
    (category (string-ascii 30))
    (pool-id uint)
    (capacity-units uint)
    (readiness-level uint))
    (let
        (
            (capability-id (+ (var-get total-infrastructure-assets) u1))
            (pool (unwrap! (map-get? resilience-pools { pool-id: pool-id }) err-pool-not-found))
        )
        (asserts! (is-authorized-manager tx-sender pool-id) err-not-authorized)
        (asserts! (<= readiness-level u5) err-invalid-amount)
        (asserts! (> readiness-level u0) err-invalid-amount)

        (map-set biodefense-capabilities
            { capability-id: capability-id }
            {
                name: name,
                category: category,
                pool-id: pool-id,
                capacity-units: capacity-units,
                readiness-level: readiness-level
            }
        )

        (ok capability-id)
    )
)

;; Update supply chain metrics for a pool
(define-public (update-supply-chain-metrics
    (pool-id uint)
    (total-suppliers uint)
    (redundancy-level uint)
    (avg-delivery-time uint)
    (reliability-score uint))
    (let
        (
            (pool (unwrap! (map-get? resilience-pools { pool-id: pool-id }) err-pool-not-found))
        )
        (asserts! (is-authorized-manager tx-sender pool-id) err-not-authorized)
        (asserts! (<= redundancy-level u100) err-invalid-amount)
        (asserts! (<= reliability-score u100) err-invalid-amount)

        (map-set supply-chain-metrics
            { pool-id: pool-id }
            {
                total-suppliers: total-suppliers,
                redundancy-level: redundancy-level,
                avg-delivery-time: avg-delivery-time,
                reliability-score: reliability-score
            }
        )

        (ok true)
    )
)

;; Authorize pool manager
(define-public (authorize-pool-manager (manager principal) (pool-id uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set pool-managers
            { manager: manager, pool-id: pool-id }
            { authorized: true }
        )
        (ok true)
    )
)

;; Revoke pool manager
(define-public (revoke-pool-manager (manager principal) (pool-id uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set pool-managers
            { manager: manager, pool-id: pool-id }
            { authorized: false }
        )
        (ok true)
    )
)

;; Update infrastructure asset status
(define-public (update-infrastructure-status
    (asset-id uint)
    (operational bool))
    (let
        (
            (asset (unwrap! (map-get? infrastructure-assets { asset-id: asset-id }) err-infrastructure-not-found))
        )
        (asserts! (is-authorized-manager tx-sender (get pool-id asset)) err-not-authorized)

        (map-set infrastructure-assets
            { asset-id: asset-id }
            (merge asset {
                operational: operational,
                last-audit: stacks-block-height
            })
        )

        (ok true)
    )
)

;; Pause/unpause contract
(define-public (set-contract-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set contract-paused paused)
        (ok true)
    )
)

;; Toggle pool active status
(define-public (set-pool-active (pool-id uint) (active bool))
    (let
        (
            (pool (unwrap! (map-get? resilience-pools { pool-id: pool-id }) err-pool-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set resilience-pools
            { pool-id: pool-id }
            (merge pool { active: active })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get pool information
(define-read-only (get-pool-info (pool-id uint))
    (map-get? resilience-pools { pool-id: pool-id })
)

;; Get user stake in pool
(define-read-only (get-user-stake (user principal) (pool-id uint))
    (map-get? pool-stakes { user: user, pool-id: pool-id })
)

;; Get infrastructure asset details
(define-read-only (get-infrastructure-asset (asset-id uint))
    (map-get? infrastructure-assets { asset-id: asset-id })
)

;; Get biodefense capability
(define-read-only (get-biodefense-capability (capability-id uint))
    (map-get? biodefense-capabilities { capability-id: capability-id })
)

;; Get supply chain metrics
(define-read-only (get-supply-chain-metrics (pool-id uint))
    (map-get? supply-chain-metrics { pool-id: pool-id })
)

;; Get total number of pools
(define-read-only (get-total-pools)
    (ok (var-get total-pools))
)

;; Get total infrastructure assets
(define-read-only (get-total-infrastructure-assets)
    (ok (var-get total-infrastructure-assets))
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
    (ok (var-get contract-paused))
)

;; Get token balance
(define-read-only (get-balance (user principal))
    (ok (ft-get-balance healthguard-token user))
)

;; Get total token supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply healthguard-token))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;

;; Check if user is authorized manager for a pool
(define-private (is-authorized-manager (user principal) (pool-id uint))
    (if (is-eq user contract-owner)
        true
        (default-to false
            (get authorized (map-get? pool-managers { manager: user, pool-id: pool-id }))
        )
    )
)

;; Calculate pool health score based on multiple factors
(define-private (calculate-pool-health (pool-id uint))
    (let
        (
            (pool (unwrap! (map-get? resilience-pools { pool-id: pool-id }) u0))
            (metrics (map-get? supply-chain-metrics { pool-id: pool-id }))
        )
        (if (is-some metrics)
            (let
                (
                    (supply-metrics (unwrap-panic metrics))
                    (risk-factor (- u100 (get risk-score pool)))
                    (reliability (get reliability-score supply-metrics))
                )
                (/ (+ risk-factor reliability) u2)
            )
            (- u100 (get risk-score pool))
        )
    )
)
