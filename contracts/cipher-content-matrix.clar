;; Cipher-Content-Matrix: Advanced Digital Rights and Content Organization Protocol
;; 
;; Revolutionary framework for managing encrypted digital content relationships
;; Enables creators to establish content matrices with complex permission structures
;; Built on Clarity blockchain technology for immutable content governance


;; Administrative constants and system error definitions
(define-constant PROTOCOL_AUTHORITY tx-sender)  
(define-constant ACCESS_VIOLATION (err u306)) 
(define-constant AUTHORITY_REQUIRED (err u307))
(define-constant OPERATION_BLOCKED (err u308))  
(define-constant RESOURCE_MISSING (err u301))
(define-constant INVALID_PARAMETERS (err u304)) 
(define-constant AUTHENTICATION_FAILED (err u305)) 
(define-constant ENTRY_CONFLICT (err u302)) 
(define-constant NAMING_ERROR (err u303)) 

;; Global system state tracking variables
(define-data-var total-content-entries uint u0)  
(define-data-var active-matrix-count uint u0)   

;; Content entry registry with comprehensive metadata tracking
(define-map content-registry
    {entry-id: uint}
    {
        content-name: (string-ascii 64),
        artist-identifier: (string-ascii 32),
        ownership-principal: principal,
        temporal-length: uint,
        creation-height: uint,
        content-category: (string-ascii 32),
        metadata-labels: (list 8 (string-ascii 24))
    }
)

;; Access control mapping for content viewing permissions
(define-map viewing-rights
    {entry-id: uint, viewer-principal: principal}
    {access-enabled: bool}
)

;; Matrix cluster definitions for organizing related content
(define-map matrix-clusters
    {matrix-id: uint}
    {
        cluster-title: (string-ascii 64),
        cluster-overview: (string-ascii 256),
        cluster-creator: principal,
        thematic-genre: (string-ascii 32),
        birth-block: uint,
        modification-block: uint,
        content-quantity: uint,
        collaboration-enabled: bool
    }
)

;; Matrix membership tracking for participants
(define-map matrix-membership
    {matrix-id: uint, member-principal: principal}
    {
        membership-active: bool,
        join-block: uint,
        founder-status: bool
    }
)

;; Content-to-matrix relationship mapping
(define-map matrix-content-links
    {matrix-id: uint, entry-id: uint}
    {
        linking-principal: principal,
        link-creation-block: uint
    }
)

;; Permission grant/revoke history tracking
(define-map access-audit-trail
    {entry-id: uint, granting-principal: principal, receiving-principal: principal}
    {
        permission-grant-block: uint,
        permission-revoke-block: uint,
        currently-active: bool
    }
)

;; User review and rating system
(define-map content-evaluations
    {entry-id: uint, evaluator-principal: principal}
    {
        numerical-rating: uint,
        written-commentary: (optional (string-ascii 256)),
        recent-update-block: uint,
        initial-review-block: uint
    }
)

;; Aggregated feedback statistics
(define-map evaluation-statistics
    {entry-id: uint}
    {
        total-evaluations: uint,
        most-recent-evaluation-block: uint
    }
)

;; Personal library system for content organization
(define-map user-collections
    {collection-owner: principal, collection-id: uint}
    {
        collection-header: (string-ascii 64),
        collection-summary: (string-ascii 128),
        creation-block: uint,
        last-update-block: uint,
        contained-items: uint,
        public-visibility: bool
    }
)

;; User collection counter tracking
(define-map collection-counters
    {owner-principal: principal}
    {latest-collection-id: uint}
)

;; Collection item membership mapping
(define-map collection-contents
    {collection-owner: principal, collection-id: uint, entry-id: uint}
    {
        addition-block: uint,
        sort-position: uint
    }
)

;; Private utility function to verify content existence
(define-private (content-entry-exists (entry-id uint))
    (is-some (map-get? content-registry {entry-id: entry-id}))
)

;; Private utility to validate ownership credentials
(define-private (verify-ownership-rights (entry-id uint) (checking-principal principal))
    (match (map-get? content-registry {entry-id: entry-id})
        entry-details (is-eq (get ownership-principal entry-details) checking-principal)
        false
    )
)

;; Private utility to extract temporal length from content entry
(define-private (extract-content-duration (entry-id uint))
    (default-to u0 
        (get temporal-length 
            (map-get? content-registry {entry-id: entry-id})
        )
    )
)

;; Private validation function for metadata tag format
(define-private (validate-metadata-tag (tag-string (string-ascii 24)))
    (and 
        (> (len tag-string) u0)
        (< (len tag-string) u25)
    )
)

;; Private validation function for complete tag list
(define-private (validate-metadata-collection (tag-list (list 8 (string-ascii 24))))
    (and
        (> (len tag-list) u0)
        (<= (len tag-list) u8)
        (is-eq (len (filter validate-metadata-tag tag-list)) (len tag-list))
    )
)

;; Private utility to get most recent collection identifier
(define-private (fetch-latest-collection-id (owner-principal principal))
    (get latest-collection-id (default-to {latest-collection-id: u0} 
        (map-get? collection-counters {owner-principal: owner-principal})))
)

;; Private helper for bulk content processing
(define-private (format-content-identifier (entry-id uint))
    {entry-id: entry-id}
)

;; Private function for adding content to matrix during bulk operations
(define-private (bulk-matrix-content-addition (content-data {entry-id: uint}))
    (let
        ((entry-id (get entry-id content-data)))
        (and 
            (content-entry-exists entry-id)
            (map-insert matrix-content-links
                {matrix-id: (var-get active-matrix-count), entry-id: entry-id}
                {
                    linking-principal: tx-sender,
                    link-creation-block: block-height
                }
            )
        )
    )
)

;; Primary function to register new digital content
(define-public (establish-content-entry 
        (content-name (string-ascii 64))
        (artist-identifier (string-ascii 32))
        (temporal-length uint)
        (content-category (string-ascii 32))
        (metadata-labels (list 8 (string-ascii 24)))
    )
    (let
        ((fresh-entry-id (+ (var-get total-content-entries) u1)))

        ;; Comprehensive input validation checks
        (asserts! (and (> (len content-name) u0) (< (len content-name) u65)) NAMING_ERROR)
        (asserts! (and (> (len artist-identifier) u0) (< (len artist-identifier) u33)) NAMING_ERROR)
        (asserts! (and (> temporal-length u0) (< temporal-length u10000)) INVALID_PARAMETERS)
        (asserts! (and (> (len content-category) u0) (< (len content-category) u33)) NAMING_ERROR)
        (asserts! (validate-metadata-collection metadata-labels) NAMING_ERROR)

        ;; Register content in primary registry
        (map-insert content-registry
            {entry-id: fresh-entry-id}
            {
                content-name: content-name,
                artist-identifier: artist-identifier,
                ownership-principal: tx-sender,
                temporal-length: temporal-length,
                creation-height: block-height,
                content-category: content-category,
                metadata-labels: metadata-labels
            }
        )

        ;; Initialize owner viewing permissions
        (map-insert viewing-rights
            {entry-id: fresh-entry-id, viewer-principal: tx-sender}
            {access-enabled: true}
        )

        ;; Update global counter and return identifier
        (var-set total-content-entries fresh-entry-id)
        (ok fresh-entry-id)
    )
)

;; Function to permanently delete content from registry
(define-public (purge-content-entry (entry-id uint))
    (let
        ((entry-details (unwrap! (map-get? content-registry {entry-id: entry-id}) RESOURCE_MISSING)))

        ;; Authentication and existence validation
        (asserts! (content-entry-exists entry-id) RESOURCE_MISSING)
        (asserts! (is-eq (get ownership-principal entry-details) tx-sender) AUTHENTICATION_FAILED)

        ;; Execute content removal
        (map-delete content-registry {entry-id: entry-id})
        (map-delete viewing-rights {entry-id: entry-id, viewer-principal: tx-sender})
        (ok true)
    )
)

;; Function to transfer ownership rights to new principal
(define-public (migrate-ownership-rights (entry-id uint) (destination-principal principal))
    (let
        ((entry-details (unwrap! (map-get? content-registry {entry-id: entry-id}) RESOURCE_MISSING)))

        ;; Ownership verification and existence check
        (asserts! (content-entry-exists entry-id) RESOURCE_MISSING)
        (asserts! (is-eq (get ownership-principal entry-details) tx-sender) AUTHENTICATION_FAILED)

        ;; Execute ownership transfer
        (map-set content-registry
            {entry-id: entry-id}
            (merge entry-details {ownership-principal: destination-principal})
        )
        (ok true)
    )
)

;; Function to modify existing content metadata and properties
(define-public (revise-content-metadata 
        (entry-id uint) 
        (updated-name (string-ascii 64)) 
        (updated-length uint) 
        (updated-category (string-ascii 32)) 
        (updated-labels (list 8 (string-ascii 24)))
    )
    (let
        ((entry-details (unwrap! (map-get? content-registry {entry-id: entry-id}) RESOURCE_MISSING)))

        ;; Comprehensive validation suite
        (asserts! (content-entry-exists entry-id) RESOURCE_MISSING)
        (asserts! (is-eq (get ownership-principal entry-details) tx-sender) AUTHENTICATION_FAILED)
        (asserts! (and (> (len updated-name) u0) (< (len updated-name) u65)) NAMING_ERROR)
        (asserts! (and (> updated-length u0) (< updated-length u10000)) INVALID_PARAMETERS)
        (asserts! (and (> (len updated-category) u0) (< (len updated-category) u33)) NAMING_ERROR)
        (asserts! (validate-metadata-collection updated-labels) NAMING_ERROR)

        ;; Apply metadata updates
        (map-set content-registry
            {entry-id: entry-id}
            (merge entry-details {
                content-name: updated-name,
                temporal-length: updated-length,
                content-category: updated-category,
                metadata-labels: updated-labels
            })
        )
        (ok true)
    )
)

;; Function to incorporate content into personal collection
(define-public (incorporate-into-collection 
        (collection-id uint)
        (entry-id uint)
    )
    (let
        ((collection-details (unwrap! (map-get? user-collections {collection-owner: tx-sender, collection-id: collection-id}) RESOURCE_MISSING))
         (entry-details (unwrap! (map-get? content-registry {entry-id: entry-id}) RESOURCE_MISSING))
         (access-status (default-to {access-enabled: false} (map-get? viewing-rights {entry-id: entry-id, viewer-principal: tx-sender}))))

        ;; Multi-layer validation checks
        (asserts! (content-entry-exists entry-id) RESOURCE_MISSING)
        (asserts! (or 
                    (is-eq (get ownership-principal entry-details) tx-sender)
                    (get access-enabled access-status)
                  ) 
                ACCESS_VIOLATION)

        ;; Prevent duplicate entries
        (asserts! (is-none (map-get? collection-contents {collection-owner: tx-sender, collection-id: collection-id, entry-id: entry-id})) 
                 ENTRY_CONFLICT)

        (ok true)
    )
)

;; Function to establish viewing permissions for content
(define-public (authorize-content-access 
        (entry-id uint)
        (target-principal principal)
    )
    (let
        ((entry-details (unwrap! (map-get? content-registry {entry-id: entry-id}) RESOURCE_MISSING)))

        ;; Authorization and validation checks
        (asserts! (content-entry-exists entry-id) RESOURCE_MISSING)
        (asserts! (is-eq (get ownership-principal entry-details) tx-sender) AUTHENTICATION_FAILED)
        (asserts! (not (is-eq tx-sender target-principal)) NAMING_ERROR)

        ;; Prevent duplicate authorizations
        (asserts! (is-none (map-get? viewing-rights {entry-id: entry-id, viewer-principal: target-principal})) 
                 ENTRY_CONFLICT)

        ;; Grant viewing access
        (map-insert viewing-rights
            {entry-id: entry-id, viewer-principal: target-principal}
            {access-enabled: true}
        )

        ;; Document access grant in audit trail
        (map-insert access-audit-trail
            {entry-id: entry-id, granting-principal: tx-sender, receiving-principal: target-principal}
            {
                permission-grant-block: block-height,
                permission-revoke-block: u0,
                currently-active: true
            }
        )

        (ok true)
    )
)

;; Function to withdraw previously granted access permissions
(define-public (withdraw-content-access 
        (entry-id uint)
        (target-principal principal)
    )
    (let
        ((entry-details (unwrap! (map-get? content-registry {entry-id: entry-id}) RESOURCE_MISSING))
         (access-record (unwrap! (map-get? access-audit-trail {entry-id: entry-id, granting-principal: tx-sender, receiving-principal: target-principal}) RESOURCE_MISSING)))

        ;; Access withdrawal validation
        (asserts! (content-entry-exists entry-id) RESOURCE_MISSING)
        (asserts! (is-eq (get ownership-principal entry-details) tx-sender) AUTHENTICATION_FAILED)
        (asserts! (get currently-active access-record) ACCESS_VIOLATION)

        (ok true)
    )
)

;; Function to submit evaluation and rating for content
(define-public (register-content-evaluation 
        (entry-id uint)
        (numerical-rating uint)
        (written-commentary (optional (string-ascii 256)))
    )
    (let
        ((entry-details (unwrap! (map-get? content-registry {entry-id: entry-id}) RESOURCE_MISSING))
         (access-status (default-to {access-enabled: false} (map-get? viewing-rights {entry-id: entry-id, viewer-principal: tx-sender})))
         (prior-evaluation (map-get? content-evaluations {entry-id: entry-id, evaluator-principal: tx-sender})))

        ;; Comprehensive access and parameter validation
        (asserts! (content-entry-exists entry-id) RESOURCE_MISSING)
        (asserts! (or 
                    (is-eq (get ownership-principal entry-details) tx-sender)
                    (get access-enabled access-status)
                  ) 
                ACCESS_VIOLATION)
        (asserts! (and (>= numerical-rating u1) (<= numerical-rating u5)) NAMING_ERROR)

        ;; Validate commentary length if provided
        (if (is-some written-commentary)
            (asserts! (and 
                        (> (len (default-to "" written-commentary)) u0) 
                        (< (len (default-to "" written-commentary)) u257)
                      ) 
                    NAMING_ERROR)
            true
        )

        ;; Process evaluation submission or update
        (if (is-some prior-evaluation)
            ;; Modify existing evaluation
            (map-set content-evaluations
                {entry-id: entry-id, evaluator-principal: tx-sender}
                {
                    numerical-rating: numerical-rating,
                    written-commentary: written-commentary,
                    recent-update-block: block-height,
                    initial-review-block: (get initial-review-block (unwrap! prior-evaluation RESOURCE_MISSING))
                }
            )
            ;; Register new evaluation
            (map-insert content-evaluations
                {entry-id: entry-id, evaluator-principal: tx-sender}
                {
                    numerical-rating: numerical-rating,
                    written-commentary: written-commentary,
                    recent-update-block: block-height,
                    initial-review-block: block-height
                }
            )
        )

        ;; Maintain evaluation statistics
        (match (map-get? evaluation-statistics {entry-id: entry-id})
            current-stats (map-set evaluation-statistics
                {entry-id: entry-id}
                (merge current-stats {
                    total-evaluations: (if (is-some prior-evaluation) 
                                          (get total-evaluations current-stats) 
                                          (+ (get total-evaluations current-stats) u1)),
                    most-recent-evaluation-block: block-height
                })
            )
            (map-insert evaluation-statistics
                {entry-id: entry-id}
                {
                    total-evaluations: u1,
                    most-recent-evaluation-block: block-height
                }
            )
        )

        (ok true)
    )
)

;; Function to establish thematic content matrix cluster
(define-public (establish-thematic-matrix
        (cluster-title (string-ascii 64))
        (cluster-overview (string-ascii 256))
        (thematic-genre (string-ascii 32))
        (seed-content-list (list 20 uint))
        (collaboration-enabled bool)
    )
    (let
        ((fresh-matrix-id (+ (var-get active-matrix-count) u1))
         (verified-content-list (filter content-entry-exists seed-content-list)))

        ;; Input parameter validation suite
        (asserts! (and (> (len cluster-title) u0) (< (len cluster-title) u65)) NAMING_ERROR)
        (asserts! (and (> (len cluster-overview) u0) (< (len cluster-overview) u257)) NAMING_ERROR)
        (asserts! (and (> (len thematic-genre) u0) (< (len thematic-genre) u33)) NAMING_ERROR)

        ;; Establish matrix creator membership
        (map-insert matrix-membership
            {matrix-id: fresh-matrix-id, member-principal: tx-sender}
            {
                membership-active: true,
                join-block: block-height,
                founder-status: true
            }
        )

        ;; Process verified content additions to matrix
        (map bulk-matrix-content-addition (map format-content-identifier verified-content-list))

        ;; Update global matrix counter
        (var-set active-matrix-count fresh-matrix-id)

        (ok fresh-matrix-id)
    )
)

