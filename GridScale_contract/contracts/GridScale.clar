;; title: GridScale
;; version: 1.0.0
;; summary: Energy infrastructure token for smart grid deployment, battery storage, and transmission modernization
;; description: A comprehensive smart contract managing energy infrastructure investments through tokenization,
;;              supporting smart grid projects, battery storage facilities, and transmission infrastructure upgrades.

;; traits
;;

;; token definitions
;; SIP-010 compliant fungible token
(define-fungible-token gridscale-token)

;; constants
;;
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))
(define-constant ERR-INVALID-AMOUNT (err u102))
(define-constant ERR-PROJECT-NOT-FOUND (err u103))
(define-constant ERR-PROJECT-ALREADY-EXISTS (err u104))
(define-constant ERR-PROJECT-NOT-ACTIVE (err u105))
(define-constant ERR-INSUFFICIENT-FUNDING (err u106))
(define-constant ERR-ALREADY-INVESTED (err u107))
(define-constant ERR-TRANSFER-FAILED (err u108))

;; Project types
(define-constant PROJECT-TYPE-SMART-GRID u1)
(define-constant PROJECT-TYPE-BATTERY-STORAGE u2)
(define-constant PROJECT-TYPE-TRANSMISSION u3)

;; Token decimals (6 decimals)
(define-constant TOKEN-DECIMALS u1000000)

;; data vars
;;
(define-data-var token-name (string-ascii 32) "GridScale Token")
(define-data-var token-symbol (string-ascii 10) "GRID")
(define-data-var token-uri (optional (string-utf8 256)) none)
(define-data-var total-supply uint u0)
(define-data-var project-counter uint u0)

;; data maps
;;
;; Token balances
(define-map balances principal uint)

;; Infrastructure projects
(define-map projects
    uint
    {
        name: (string-ascii 100),
        project-type: uint,
        description: (string-utf8 500),
        owner: principal,
        target-funding: uint,
        current-funding: uint,
        capacity-mw: uint,  ;; Capacity in megawatts
        location: (string-ascii 100),
        is-active: bool,
        completion-percentage: uint,
        created-at: uint
    }
)

;; Project investments tracking
(define-map project-investments
    { project-id: uint, investor: principal }
    { amount: uint, timestamp: uint }
)

;; Investor portfolios
(define-map investor-projects
    principal
    (list 100 uint)  ;; List of project IDs
)

;; public functions
;;

;; Initialize the contract with initial token supply
(define-public (initialize (initial-supply uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (var-get total-supply) u0) ERR-NOT-AUTHORIZED)
        (try! (ft-mint? gridscale-token initial-supply CONTRACT-OWNER))
        (var-set total-supply initial-supply)
        (map-set balances CONTRACT-OWNER initial-supply)
        (ok true)
    )
)

;; SIP-010 Transfer function
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (try! (ft-transfer? gridscale-token amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

;; Mint new tokens (only contract owner)
(define-public (mint (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (try! (ft-mint? gridscale-token amount recipient))
        (var-set total-supply (+ (var-get total-supply) amount))
        (ok true)
    )
)

;; Register a new infrastructure project
(define-public (register-project
    (name (string-ascii 100))
    (project-type uint)
    (description (string-utf8 500))
    (target-funding uint)
    (capacity-mw uint)
    (location (string-ascii 100)))
    (let
        (
            (project-id (+ (var-get project-counter) u1))
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (or (is-eq project-type PROJECT-TYPE-SMART-GRID)
                     (or (is-eq project-type PROJECT-TYPE-BATTERY-STORAGE)
                         (is-eq project-type PROJECT-TYPE-TRANSMISSION))) ERR-INVALID-AMOUNT)
        (asserts! (> target-funding u0) ERR-INVALID-AMOUNT)
        (asserts! (> capacity-mw u0) ERR-INVALID-AMOUNT)

        (map-set projects project-id {
            name: name,
            project-type: project-type,
            description: description,
            owner: tx-sender,
            target-funding: target-funding,
            current-funding: u0,
            capacity-mw: capacity-mw,
            location: location,
            is-active: true,
            completion-percentage: u0,
            created-at: block-height
        })

        (var-set project-counter project-id)
        (ok project-id)
    )
)

;; Invest in a project using GRID tokens
(define-public (invest-in-project (project-id uint) (amount uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
            (investor-balance (ft-get-balance gridscale-token tx-sender))
            (current-projects (default-to (list) (map-get? investor-projects tx-sender)))
        )
        (asserts! (get is-active project) ERR-PROJECT-NOT-ACTIVE)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (asserts! (>= investor-balance amount) ERR-INSUFFICIENT-BALANCE)

        ;; Transfer tokens to project owner
        (try! (ft-transfer? gridscale-token amount tx-sender (get owner project)))

        ;; Update project funding
        (map-set projects project-id
            (merge project { current-funding: (+ (get current-funding project) amount) })
        )

        ;; Record investment
        (map-set project-investments
            { project-id: project-id, investor: tx-sender }
            { amount: amount, timestamp: block-height }
        )

        ;; Update investor's project list if not already invested
        (if (is-none (index-of current-projects project-id))
            (map-set investor-projects tx-sender (unwrap-panic (as-max-len? (append current-projects project-id) u100)))
            true
        )

        (ok true)
    )
)

;; Update project completion percentage (only project owner or contract owner)
(define-public (update-project-progress (project-id uint) (completion-percentage uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
        )
        (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-eq tx-sender (get owner project))) ERR-NOT-AUTHORIZED)
        (asserts! (<= completion-percentage u100) ERR-INVALID-AMOUNT)

        (map-set projects project-id
            (merge project { completion-percentage: completion-percentage })
        )
        (ok true)
    )
)

;; Toggle project active status (only contract owner)
(define-public (toggle-project-status (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

        (map-set projects project-id
            (merge project { is-active: (not (get is-active project)) })
        )
        (ok true)
    )
)

;; Distribute rewards to project investors (only contract owner)
(define-public (distribute-rewards (project-id uint) (investor principal) (reward-amount uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (map-get? project-investments { project-id: project-id, investor: investor })) ERR-PROJECT-NOT-FOUND)
        (try! (ft-transfer? gridscale-token reward-amount CONTRACT-OWNER investor))
        (ok true)
    )
)

;; read only functions
;;

;; SIP-010 get-name
(define-read-only (get-name)
    (ok (var-get token-name))
)

;; SIP-010 get-symbol
(define-read-only (get-symbol)
    (ok (var-get token-symbol))
)

;; SIP-010 get-decimals
(define-read-only (get-decimals)
    (ok u6)
)

;; SIP-010 get-balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance gridscale-token account))
)

;; SIP-010 get-total-supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply gridscale-token))
)

;; SIP-010 get-token-uri
(define-read-only (get-token-uri)
    (ok (var-get token-uri))
)

;; Get project details
(define-read-only (get-project (project-id uint))
    (ok (map-get? projects project-id))
)

;; Get investment details
(define-read-only (get-investment (project-id uint) (investor principal))
    (ok (map-get? project-investments { project-id: project-id, investor: investor }))
)

;; Get investor's projects
(define-read-only (get-investor-projects (investor principal))
    (ok (map-get? investor-projects investor))
)

;; Get project funding progress percentage
(define-read-only (get-funding-progress (project-id uint))
    (match (map-get? projects project-id)
        project (ok (/ (* (get current-funding project) u100) (get target-funding project)))
        ERR-PROJECT-NOT-FOUND
    )
)

;; Get total project count
(define-read-only (get-project-count)
    (ok (var-get project-counter))
)

;; Get project type name
(define-read-only (get-project-type-name (project-type uint))
    (if (is-eq project-type PROJECT-TYPE-SMART-GRID)
        (ok "Smart Grid")
        (if (is-eq project-type PROJECT-TYPE-BATTERY-STORAGE)
            (ok "Battery Storage")
            (if (is-eq project-type PROJECT-TYPE-TRANSMISSION)
                (ok "Transmission Modernization")
                ERR-INVALID-AMOUNT
            )
        )
    )
)

;; Check if project is fully funded
(define-read-only (is-project-fully-funded (project-id uint))
    (match (map-get? projects project-id)
        project (ok (>= (get current-funding project) (get target-funding project)))
        ERR-PROJECT-NOT-FOUND
    )
)

;; Get total capacity across all projects
(define-read-only (get-total-capacity)
    (ok u0)  ;; This would require iteration in a production environment
)

;; private functions
;;

;; Helper function to validate project type
(define-private (is-valid-project-type (project-type uint))
    (or (is-eq project-type PROJECT-TYPE-SMART-GRID)
        (or (is-eq project-type PROJECT-TYPE-BATTERY-STORAGE)
            (is-eq project-type PROJECT-TYPE-TRANSMISSION)))
)
