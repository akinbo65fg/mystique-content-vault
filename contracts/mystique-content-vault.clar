;; mystique-content-vault: Digital Creation Registry
;; 
;; Revolutionary system for cataloging and managing digital creative works
;; Enables seamless ownership transfers, collaborative collections, and comprehensive asset tracking
;; Built on Clarity for enhanced security and complete transparency


;; Core System Error Definitions
(define-constant VAULT-ADMINISTRATOR tx-sender)
(define-constant ERROR-UNAUTHORIZED-ACCESS (err u306))
(define-constant ERROR-INSUFFICIENT-PRIVILEGES (err u307))
(define-constant ERROR-OPERATION-FORBIDDEN (err u308))
(define-constant ERROR-RESOURCE-NOT-LOCATED (err u301))
(define-constant ERROR-INVALID-PARAMETERS (err u304))
(define-constant ERROR-AUTHENTICATION-FAILED (err u305))
(define-constant ERROR-ENTRY-ALREADY-EXISTS (err u302))
(define-constant ERROR-INVALID-IDENTIFIER (err u303))

;; Global State Management Variables
(define-data-var quantum-vault-sequence uint u0)
(define-data-var collection-pool-sequence uint u0)

;; Primary Asset Storage Structure
(define-map quantum-vault
    {asset-uid: uint}
    {
        work-title: (string-ascii 64),
        artist-signature: (string-ascii 32),
        ownership-principal: principal,
        temporal-measurement: uint,
        genesis-timestamp: uint,
        category-classification: (string-ascii 32),
        metadata-descriptors: (list 8 (string-ascii 24))
    }
)

;; Collection Management Framework
(define-map collection-pool
    {pool-uid: uint}
    {
        pool-designation: (string-ascii 64),
        pool-description: (string-ascii 256),
        pool-architect: principal,
        thematic-category: (string-ascii 32),
        establishment-height: uint,
        modification-height: uint,
        contained-elements: uint,
        community-participation: bool
    }
)

;; Access Control Matrix
(define-map vault-access-matrix
    {asset-uid: uint, accessor-principal: principal}
    {access-authorization: bool}
)

;; Collection Participation Registry
(define-map pool-participation-registry
    {pool-uid: uint, member-principal: principal}
    {
        participation-status: bool,
        enrollment-height: uint,
        architect-designation: bool
    }
)

;; Asset-Collection Association Map
(define-map pool-asset-associations
    {pool-uid: uint, asset-uid: uint}
    {
        contributor-principal: principal,
        association-height: uint
    }
)

;; Permission Audit Trail
(define-map authorization-chronicle
    {asset-uid: uint, authorizer: principal, beneficiary: principal}
    {
        authorization-height: uint,
        revocation-height: uint,
        current-status: bool
    }
)

;; User Evaluation System
(define-map asset-evaluation-registry
    {asset-uid: uint, evaluator: principal}
    {
        evaluation-score: uint,
        evaluation-commentary: (optional (string-ascii 256)),
        recent-update-height: uint,
        initial-evaluation-height: uint
    }
)

;; Aggregated Evaluation Metrics
(define-map evaluation-analytics
    {asset-uid: uint}
    {
        total-evaluations: uint,
        most-recent-evaluation: uint
    }
)

;; Personal Collection Management
(define-map curator-collection-tracker
    {curator-principal: principal}
    {latest-collection-uid: uint}
)

;; Personal Collection Storage
(define-map personal-collection-vault
    {curator-principal: principal, collection-uid: uint}
    {
        collection-title: (string-ascii 64),
        collection-synopsis: (string-ascii 128),
        creation-height: uint,
        last-update-height: uint,
        element-quantity: uint,
        public-visibility: bool
    }
)

;; Collection Content Management
(define-map collection-content-registry
    {collection-curator: principal, collection-uid: uint, asset-uid: uint}
    {
        addition-height: uint,
        sequence-position: uint
    }
)

;; Internal Validation Functions

(define-private (validate-asset-existence (asset-uid uint))
    (is-some (map-get? quantum-vault {asset-uid: asset-uid}))
)

(define-private (confirm-ownership-authority (asset-uid uint) (principal-address principal))
    (match (map-get? quantum-vault {asset-uid: asset-uid})
        asset-record (is-eq (get ownership-principal asset-record) principal-address)
        false
    )
)

(define-private (extract-temporal-value (asset-uid uint))
    (default-to u0 
        (get temporal-measurement 
            (map-get? quantum-vault {asset-uid: asset-uid})
        )
    )
)

(define-private (validate-descriptor-tag (descriptor (string-ascii 24)))
    (and 
        (> (len descriptor) u0)
        (< (len descriptor) u25)
    )
)

(define-private (validate-descriptor-collection (descriptors (list 8 (string-ascii 24))))
    (and
        (> (len descriptors) u0)
        (<= (len descriptors) u8)
        (is-eq (len (filter validate-descriptor-tag descriptors)) (len descriptors))
    )
)

(define-private (retrieve-latest-collection-id (curator-principal principal))
    (get latest-collection-uid (default-to {latest-collection-uid: u0} 
        (map-get? curator-collection-tracker {curator-principal: curator-principal})))
)

(define-private (format-asset-reference (asset-uid uint))
    {asset-uid: asset-uid}
)

(define-private (process-pool-asset-inclusion (asset-reference {asset-uid: uint}))
    (let
        ((target-asset-uid (get asset-uid asset-reference)))
        (and 
            (validate-asset-existence target-asset-uid)
            (map-insert pool-asset-associations
                {pool-uid: (var-get collection-pool-sequence), asset-uid: target-asset-uid}
                {
                    contributor-principal: tx-sender,
                    association-height: block-height
                }
            )
        )
    )
)

;; Primary Asset Registration Function
(define-public (register-quantum-asset 
        (work-title (string-ascii 64))
        (artist-signature (string-ascii 32))
        (temporal-measurement uint)
        (category-classification (string-ascii 32))
        (metadata-descriptors (list 8 (string-ascii 24)))
    )
    (let
        ((next-asset-uid (+ (var-get quantum-vault-sequence) u1)))

        ;; Comprehensive Input Validation
        (asserts! (and (> (len work-title) u0) (< (len work-title) u65)) ERROR-INVALID-IDENTIFIER)
        (asserts! (and (> (len artist-signature) u0) (< (len artist-signature) u33)) ERROR-INVALID-IDENTIFIER)
        (asserts! (and (> temporal-measurement u0) (< temporal-measurement u10000)) ERROR-INVALID-PARAMETERS)
        (asserts! (and (> (len category-classification) u0) (< (len category-classification) u33)) ERROR-INVALID-IDENTIFIER)
        (asserts! (validate-descriptor-collection metadata-descriptors) ERROR-INVALID-IDENTIFIER)

        ;; Asset Registration Process
        (map-insert quantum-vault
            {asset-uid: next-asset-uid}
            {
                work-title: work-title,
                artist-signature: artist-signature,
                ownership-principal: tx-sender,
                temporal-measurement: temporal-measurement,
                genesis-timestamp: block-height,
                category-classification: category-classification,
                metadata-descriptors: metadata-descriptors
            }
        )

        ;; Initial Access Rights Assignment
        (map-insert vault-access-matrix
            {asset-uid: next-asset-uid, accessor-principal: tx-sender}
            {access-authorization: true}
        )

        ;; Update Global Sequence Counter
        (var-set quantum-vault-sequence next-asset-uid)
        (ok next-asset-uid)
    )
)

;; Asset Ownership Transfer Mechanism
(define-public (execute-ownership-transfer (asset-uid uint) (recipient-principal principal))
    (let
        ((asset-record (unwrap! (map-get? quantum-vault {asset-uid: asset-uid}) ERROR-RESOURCE-NOT-LOCATED)))

        ;; Authorization Verification
        (asserts! (validate-asset-existence asset-uid) ERROR-RESOURCE-NOT-LOCATED)
        (asserts! (is-eq (get ownership-principal asset-record) tx-sender) ERROR-AUTHENTICATION-FAILED)

        ;; Execute Ownership Update
        (map-set quantum-vault
            {asset-uid: asset-uid}
            (merge asset-record {ownership-principal: recipient-principal})
        )
        (ok true)
    )
)

;; Asset Removal Operation
(define-public (purge-vault-asset (asset-uid uint))
    (let
        ((asset-record (unwrap! (map-get? quantum-vault {asset-uid: asset-uid}) ERROR-RESOURCE-NOT-LOCATED)))

        ;; Authorization Verification
        (asserts! (validate-asset-existence asset-uid) ERROR-RESOURCE-NOT-LOCATED)
        (asserts! (is-eq (get ownership-principal asset-record) tx-sender) ERROR-AUTHENTICATION-FAILED)

        ;; Execute Asset Purge
        (map-delete quantum-vault {asset-uid: asset-uid})
        (map-delete vault-access-matrix {asset-uid: asset-uid, accessor-principal: tx-sender})
        (ok true)
    )
)

;; Asset Metadata Modification Function
(define-public (modify-asset-metadata 
        (asset-uid uint) 
        (updated-title (string-ascii 64)) 
        (updated-temporal-measurement uint) 
        (updated-classification (string-ascii 32)) 
        (updated-descriptors (list 8 (string-ascii 24)))
    )
    (let
        ((asset-record (unwrap! (map-get? quantum-vault {asset-uid: asset-uid}) ERROR-RESOURCE-NOT-LOCATED)))

        ;; Authorization and Validation
        (asserts! (validate-asset-existence asset-uid) ERROR-RESOURCE-NOT-LOCATED)
        (asserts! (is-eq (get ownership-principal asset-record) tx-sender) ERROR-AUTHENTICATION-FAILED)
        (asserts! (and (> (len updated-title) u0) (< (len updated-title) u65)) ERROR-INVALID-IDENTIFIER)
        (asserts! (and (> updated-temporal-measurement u0) (< updated-temporal-measurement u10000)) ERROR-INVALID-PARAMETERS)
        (asserts! (and (> (len updated-classification) u0) (< (len updated-classification) u33)) ERROR-INVALID-IDENTIFIER)
        (asserts! (validate-descriptor-collection updated-descriptors) ERROR-INVALID-IDENTIFIER)

        ;; Execute Metadata Update
        (map-set quantum-vault
            {asset-uid: asset-uid}
            (merge asset-record {
                work-title: updated-title,
                temporal-measurement: updated-temporal-measurement,
                category-classification: updated-classification,
                metadata-descriptors: updated-descriptors
            })
        )
        (ok true)
    )
)

;; Access Authorization Grant Function
(define-public (authorize-asset-access 
        (asset-uid uint)
        (target-principal principal)
    )
    (let
        ((asset-record (unwrap! (map-get? quantum-vault {asset-uid: asset-uid}) ERROR-RESOURCE-NOT-LOCATED)))

        ;; Authorization Verification
        (asserts! (validate-asset-existence asset-uid) ERROR-RESOURCE-NOT-LOCATED)
        (asserts! (is-eq (get ownership-principal asset-record) tx-sender) ERROR-AUTHENTICATION-FAILED)
        (asserts! (not (is-eq tx-sender target-principal)) ERROR-INVALID-IDENTIFIER)

        ;; Duplicate Authorization Check
        (asserts! (is-none (map-get? vault-access-matrix {asset-uid: asset-uid, accessor-principal: target-principal})) 
                 ERROR-ENTRY-ALREADY-EXISTS)

        ;; Grant Access Authorization
        (map-insert vault-access-matrix
            {asset-uid: asset-uid, accessor-principal: target-principal}
            {access-authorization: true}
        )

        ;; Record Authorization History
        (map-insert authorization-chronicle
            {asset-uid: asset-uid, authorizer: tx-sender, beneficiary: target-principal}
            {
                authorization-height: block-height,
                revocation-height: u0,
                current-status: true
            }
        )

        (ok true)
    )
)

;; Access Authorization Revocation Function
(define-public (revoke-asset-authorization 
        (asset-uid uint)
        (target-principal principal)
    )
    (let
        ((asset-record (unwrap! (map-get? quantum-vault {asset-uid: asset-uid}) ERROR-RESOURCE-NOT-LOCATED))
         (authorization-record (unwrap! (map-get? authorization-chronicle {asset-uid: asset-uid, authorizer: tx-sender, beneficiary: target-principal}) ERROR-RESOURCE-NOT-LOCATED)))

        ;; Authorization Verification
        (asserts! (validate-asset-existence asset-uid) ERROR-RESOURCE-NOT-LOCATED)
        (asserts! (is-eq (get ownership-principal asset-record) tx-sender) ERROR-AUTHENTICATION-FAILED)
        (asserts! (get current-status authorization-record) ERROR-UNAUTHORIZED-ACCESS)

        (ok true)
    )
)

;; Personal Collection Addition Function
(define-public (include-in-personal-collection 
        (collection-uid uint)
        (asset-uid uint)
    )
    (let
        ((collection-record (unwrap! (map-get? personal-collection-vault {curator-principal: tx-sender, collection-uid: collection-uid}) ERROR-RESOURCE-NOT-LOCATED))
         (asset-record (unwrap! (map-get? quantum-vault {asset-uid: asset-uid}) ERROR-RESOURCE-NOT-LOCATED))
         (access-privileges (default-to {access-authorization: false} (map-get? vault-access-matrix {asset-uid: asset-uid, accessor-principal: tx-sender}))))

        ;; Comprehensive Validation
        (asserts! (validate-asset-existence asset-uid) ERROR-RESOURCE-NOT-LOCATED)
        (asserts! (or 
                    (is-eq (get ownership-principal asset-record) tx-sender)
                    (get access-authorization access-privileges)
                  ) 
                ERROR-UNAUTHORIZED-ACCESS)

        ;; Duplicate Entry Prevention
        (asserts! (is-none (map-get? collection-content-registry {collection-curator: tx-sender, collection-uid: collection-uid, asset-uid: asset-uid})) 
                 ERROR-ENTRY-ALREADY-EXISTS)

        (ok true)
    )
)

;; Asset Evaluation Submission Function
(define-public (submit-asset-evaluation 
        (asset-uid uint)
        (evaluation-score uint)
        (evaluation-commentary (optional (string-ascii 256)))
    )
    (let
        ((asset-record (unwrap! (map-get? quantum-vault {asset-uid: asset-uid}) ERROR-RESOURCE-NOT-LOCATED))
         (access-privileges (default-to {access-authorization: false} (map-get? vault-access-matrix {asset-uid: asset-uid, accessor-principal: tx-sender})))
         (existing-evaluation (map-get? asset-evaluation-registry {asset-uid: asset-uid, evaluator: tx-sender})))

        ;; Authorization and Validation
        (asserts! (validate-asset-existence asset-uid) ERROR-RESOURCE-NOT-LOCATED)
        (asserts! (or 
                    (is-eq (get ownership-principal asset-record) tx-sender)
                    (get access-authorization access-privileges)
                  ) 
                ERROR-UNAUTHORIZED-ACCESS)
        (asserts! (and (>= evaluation-score u1) (<= evaluation-score u5)) ERROR-INVALID-IDENTIFIER)

        ;; Commentary Length Validation
        (if (is-some evaluation-commentary)
            (asserts! (and 
                        (> (len (default-to "" evaluation-commentary)) u0) 
                        (< (len (default-to "" evaluation-commentary)) u257)
                      ) 
                    ERROR-INVALID-IDENTIFIER)
            true
        )

        ;; Evaluation Storage Logic
        (if (is-some existing-evaluation)
            ;; Update Existing Evaluation
            (map-set asset-evaluation-registry
                {asset-uid: asset-uid, evaluator: tx-sender}
                {
                    evaluation-score: evaluation-score,
                    evaluation-commentary: evaluation-commentary,
                    recent-update-height: block-height,
                    initial-evaluation-height: (get initial-evaluation-height (unwrap! existing-evaluation ERROR-RESOURCE-NOT-LOCATED))
                }
            )
            ;; Create New Evaluation
            (map-insert asset-evaluation-registry
                {asset-uid: asset-uid, evaluator: tx-sender}
                {
                    evaluation-score: evaluation-score,
                    evaluation-commentary: evaluation-commentary,
                    recent-update-height: block-height,
                    initial-evaluation-height: block-height
                }
            )
        )

        ;; Update Evaluation Analytics
        (match (map-get? evaluation-analytics {asset-uid: asset-uid})
            current-analytics (map-set evaluation-analytics
                {asset-uid: asset-uid}
                (merge current-analytics {
                    total-evaluations: (if (is-some existing-evaluation) 
                                          (get total-evaluations current-analytics) 
                                          (+ (get total-evaluations current-analytics) u1)),
                    most-recent-evaluation: block-height
                })
            )
            (map-insert evaluation-analytics
                {asset-uid: asset-uid}
                {
                    total-evaluations: u1,
                    most-recent-evaluation: block-height
                }
            )
        )

        (ok true)
    )
)

;; Thematic Collection Creation Function
(define-public (establish-thematic-pool
        (pool-designation (string-ascii 64))
        (pool-description (string-ascii 256))
        (thematic-category (string-ascii 32))
        (founding-assets (list 20 uint))
        (enable-community-participation bool)
    )
    (let
        ((next-pool-uid (+ (var-get collection-pool-sequence) u1))
         (verified-assets (filter validate-asset-existence founding-assets)))

        ;; Input Validation
        (asserts! (and (> (len pool-designation) u0) (< (len pool-designation) u65)) ERROR-INVALID-IDENTIFIER)
        (asserts! (and (> (len pool-description) u0) (< (len pool-description) u257)) ERROR-INVALID-IDENTIFIER)
        (asserts! (and (> (len thematic-category) u0) (< (len thematic-category) u33)) ERROR-INVALID-IDENTIFIER)

        ;; Register Pool Architect
        (map-insert pool-participation-registry
            {pool-uid: next-pool-uid, member-principal: tx-sender}
            {
                participation-status: true,
                enrollment-height: block-height,
                architect-designation: true
            }
        )

        ;; Process Asset Inclusions
        (map process-pool-asset-inclusion (map format-asset-reference verified-assets))

        ;; Update Global Pool Sequence
        (var-set collection-pool-sequence next-pool-uid)

        (ok next-pool-uid)
    )
)

