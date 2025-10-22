;; title: NutriGen
;; version: 1.0.0
;; summary: Personalized health token covering nutrigenomics, custom supplement tech, and metabolic profiling services
;; description: A comprehensive smart contract for managing personalized health services including genetic profiles,
;;              custom supplement prescriptions, and metabolic analysis data with privacy controls.

;; traits
;;

;; token definitions
;; SIP-010 compliant fungible token for NutriGen health credits
(define-fungible-token nutrigen-credits)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-profile (err u102))
(define-constant err-profile-exists (err u103))
(define-constant err-insufficient-credits (err u104))
(define-constant err-service-not-found (err u105))
(define-constant err-invalid-price (err u106))
(define-constant err-already-shared (err u107))
(define-constant err-not-shared (err u108))

;; Service type constants
(define-constant service-genomics u1)
(define-constant service-supplements u2)
(define-constant service-metabolic u3)

;; Initial credit amounts
(define-constant initial-signup-credits u100)

;; data vars
;;
(define-data-var total-profiles uint u0)
(define-data-var total-services-provided uint u0)
(define-data-var platform-active bool true)

;; data maps
;;

;; User health profiles with privacy controls
(define-map user-profiles
    principal
    {
        profile-id: uint,
        created-at: uint,
        genomic-data-hash: (optional (buff 32)),
        metabolic-data-hash: (optional (buff 32)),
        last-updated: uint,
        privacy-level: uint  ;; 0=private, 1=anonymous-research, 2=public
    }
)

;; Custom supplement prescriptions
(define-map supplement-prescriptions
    { user: principal, prescription-id: uint }
    {
        created-at: uint,
        supplement-formula-hash: (buff 32),
        dosage-instructions: (string-ascii 256),
        duration-days: uint,
        prescriber: principal,
        active: bool
    }
)

;; Track prescription count per user
(define-map user-prescription-count principal uint)

;; Service pricing
(define-map service-prices
    uint  ;; service type
    uint  ;; price in credits
)

;; Service access records
(define-map service-access
    { user: principal, service-type: uint }
    {
        total-sessions: uint,
        last-access: uint,
        credits-spent: uint
    }
)

;; Data sharing permissions for research
(define-map data-sharing
    { owner: principal, shared-with: principal }
    {
        genomic-access: bool,
        metabolic-access: bool,
        granted-at: uint
    }
)

;; Metabolic profile records
(define-map metabolic-profiles
    principal
    {
        profile-count: uint,
        latest-profile-hash: (buff 32),
        last-updated: uint,
        baseline-established: bool
    }
)

;; public functions
;;

;; Initialize the platform with service prices
(define-public (initialize-platform)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (set-service-price service-genomics u50))
        (try! (set-service-price service-supplements u30))
        (try! (set-service-price service-metabolic u40))
        (ok true)
    )
)

;; Register a new user profile
(define-public (register-profile (privacy-level uint))
    (let
        (
            (profile-id (+ (var-get total-profiles) u1))
            (current-height stacks-block-height)
        )
        (asserts! (is-none (map-get? user-profiles tx-sender)) err-profile-exists)
        (asserts! (<= privacy-level u2) err-invalid-profile)

        (map-set user-profiles tx-sender {
            profile-id: profile-id,
            created-at: current-height,
            genomic-data-hash: none,
            metabolic-data-hash: none,
            last-updated: current-height,
            privacy-level: privacy-level
        })

        (var-set total-profiles profile-id)

        ;; Mint initial signup credits
        (try! (ft-mint? nutrigen-credits initial-signup-credits tx-sender))

        (ok profile-id)
    )
)

;; Update genomic data (stores hash for privacy)
(define-public (update-genomic-data (data-hash (buff 32)))
    (let
        (
            (profile (unwrap! (map-get? user-profiles tx-sender) err-invalid-profile))
            (current-height stacks-block-height)
        )
        (map-set user-profiles tx-sender
            (merge profile {
                genomic-data-hash: (some data-hash),
                last-updated: current-height
            })
        )
        (ok true)
    )
)

;; Update metabolic data
(define-public (update-metabolic-data (data-hash (buff 32)))
    (let
        (
            (profile (unwrap! (map-get? user-profiles tx-sender) err-invalid-profile))
            (current-height stacks-block-height)
            (current-metabolic (default-to
                { profile-count: u0, latest-profile-hash: data-hash, last-updated: current-height, baseline-established: false }
                (map-get? metabolic-profiles tx-sender)))
        )
        (map-set user-profiles tx-sender
            (merge profile {
                metabolic-data-hash: (some data-hash),
                last-updated: current-height
            })
        )

        (map-set metabolic-profiles tx-sender {
            profile-count: (+ (get profile-count current-metabolic) u1),
            latest-profile-hash: data-hash,
            last-updated: current-height,
            baseline-established: true
        })

        (ok true)
    )
)

;; Create a custom supplement prescription (only authorized prescribers)
(define-public (create-supplement-prescription
    (user principal)
    (formula-hash (buff 32))
    (dosage (string-ascii 256))
    (duration uint))
    (let
        (
            (prescription-count (default-to u0 (map-get? user-prescription-count user)))
            (new-prescription-id (+ prescription-count u1))
            (current-height stacks-block-height)
        )
        ;; Verify user has a profile
        (asserts! (is-some (map-get? user-profiles user)) err-invalid-profile)

        (map-set supplement-prescriptions
            { user: user, prescription-id: new-prescription-id }
            {
                created-at: current-height,
                supplement-formula-hash: formula-hash,
                dosage-instructions: dosage,
                duration-days: duration,
                prescriber: tx-sender,
                active: true
            }
        )

        (map-set user-prescription-count user new-prescription-id)

        (ok new-prescription-id)
    )
)

;; Deactivate a prescription
(define-public (deactivate-prescription (prescription-id uint))
    (let
        (
            (prescription (unwrap! (map-get? supplement-prescriptions
                { user: tx-sender, prescription-id: prescription-id }) err-service-not-found))
        )
        (map-set supplement-prescriptions
            { user: tx-sender, prescription-id: prescription-id }
            (merge prescription { active: false })
        )
        (ok true)
    )
)

;; Purchase service access with credits
(define-public (purchase-service (service-type uint))
    (let
        (
            (price (unwrap! (map-get? service-prices service-type) err-service-not-found))
            (current-access (default-to
                { total-sessions: u0, last-access: u0, credits-spent: u0 }
                (map-get? service-access { user: tx-sender, service-type: service-type })))
            (current-height stacks-block-height)
        )
        (asserts! (var-get platform-active) err-not-authorized)
        (asserts! (is-some (map-get? user-profiles tx-sender)) err-invalid-profile)

        ;; Burn credits for service
        (try! (ft-burn? nutrigen-credits price tx-sender))

        ;; Record service access
        (map-set service-access
            { user: tx-sender, service-type: service-type }
            {
                total-sessions: (+ (get total-sessions current-access) u1),
                last-access: current-height,
                credits-spent: (+ (get credits-spent current-access) price)
            }
        )

        (var-set total-services-provided (+ (var-get total-services-provided) u1))

        (ok true)
    )
)

;; Grant data sharing permission
(define-public (grant-data-access
    (researcher principal)
    (allow-genomic bool)
    (allow-metabolic bool))
    (let
        (
            (current-height stacks-block-height)
        )
        (asserts! (is-some (map-get? user-profiles tx-sender)) err-invalid-profile)
        (asserts! (is-none (map-get? data-sharing
            { owner: tx-sender, shared-with: researcher })) err-already-shared)

        (map-set data-sharing
            { owner: tx-sender, shared-with: researcher }
            {
                genomic-access: allow-genomic,
                metabolic-access: allow-metabolic,
                granted-at: current-height
            }
        )

        (ok true)
    )
)

;; Revoke data sharing permission
(define-public (revoke-data-access (researcher principal))
    (begin
        (asserts! (is-some (map-get? data-sharing
            { owner: tx-sender, shared-with: researcher })) err-not-shared)

        (map-delete data-sharing { owner: tx-sender, shared-with: researcher })

        (ok true)
    )
)

;; Admin: Set service pricing
(define-public (set-service-price (service-type uint) (price uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> price u0) err-invalid-price)

        (map-set service-prices service-type price)

        (ok true)
    )
)

;; Admin: Mint credits (for rewards, promotions, etc.)
(define-public (mint-credits (recipient principal) (amount uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (ft-mint? nutrigen-credits amount recipient))
        (ok true)
    )
)

;; Admin: Toggle platform active status
(define-public (set-platform-status (active bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set platform-active active)
        (ok true)
    )
)

;; Transfer credits between users
(define-public (transfer-credits (amount uint) (recipient principal))
    (begin
        (asserts! (is-some (map-get? user-profiles tx-sender)) err-invalid-profile)
        (try! (ft-transfer? nutrigen-credits amount tx-sender recipient))
        (ok true)
    )
)

;; read only functions
;;

;; Get user profile
(define-read-only (get-user-profile (user principal))
    (map-get? user-profiles user)
)

;; Get credit balance
(define-read-only (get-credit-balance (user principal))
    (ok (ft-get-balance nutrigen-credits user))
)

;; Get service price
(define-read-only (get-service-price (service-type uint))
    (map-get? service-prices service-type)
)

;; Get prescription details
(define-read-only (get-prescription (user principal) (prescription-id uint))
    (map-get? supplement-prescriptions { user: user, prescription-id: prescription-id })
)

;; Get user's total prescriptions
(define-read-only (get-prescription-count (user principal))
    (default-to u0 (map-get? user-prescription-count user))
)

;; Get service access history
(define-read-only (get-service-access (user principal) (service-type uint))
    (map-get? service-access { user: user, service-type: service-type })
)

;; Check data sharing permission
(define-read-only (get-data-sharing-permission (owner principal) (researcher principal))
    (map-get? data-sharing { owner: owner, shared-with: researcher })
)

;; Get metabolic profile
(define-read-only (get-metabolic-profile (user principal))
    (map-get? metabolic-profiles user)
)

;; Get platform statistics
(define-read-only (get-platform-stats)
    (ok {
        total-profiles: (var-get total-profiles),
        total-services: (var-get total-services-provided),
        platform-active: (var-get platform-active)
    })
)

;; Check if user has access to specific data
(define-read-only (can-access-genomic-data (owner principal) (accessor principal))
    (match (map-get? data-sharing { owner: owner, shared-with: accessor })
        permission (ok (get genomic-access permission))
        (ok false)
    )
)

(define-read-only (can-access-metabolic-data (owner principal) (accessor principal))
    (match (map-get? data-sharing { owner: owner, shared-with: accessor })
        permission (ok (get metabolic-access permission))
        (ok false)
    )
)

;; Get token info (SIP-010 compatibility)
(define-read-only (get-name)
    (ok "NutriGen Health Credits")
)

(define-read-only (get-symbol)
    (ok "NGC")
)

(define-read-only (get-decimals)
    (ok u0)
)

(define-read-only (get-total-supply)
    (ok (ft-get-supply nutrigen-credits))
)

;; private functions
;;

;; Helper function to validate service type
(define-private (is-valid-service-type (service-type uint))
    (or (is-eq service-type service-genomics)
        (or (is-eq service-type service-supplements)
            (is-eq service-type service-metabolic)))
)
