(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_STATUS (err u103))
(define-constant ERR_INVALID_SCORE (err u104))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u105))
(define-constant ERR_ALREADY_VOTED (err u106))
(define-constant ERR_PROPOSAL_EXPIRED (err u107))
(define-constant ERR_INSUFFICIENT_VOTES (err u108))
(define-constant PROPOSAL_DURATION u1008)
(define-constant REQUIRED_SIGNATURES u3)

(define-constant ERR_INVALID_RATING (err u109))
(define-constant ERR_SELF_RATING (err u110))
(define-constant ERR_DUPLICATE_RATING (err u111))

(define-constant EARLY_WARNING_PERIOD u200)
(define-constant URGENT_WARNING_PERIOD u50)
(define-constant ERR_RENEWAL_NOT_DUE (err u112))
(define-constant ERR_CERTIFICATION_EXPIRED (err u113))

(define-constant ERR_TRANSFER_PENDING (err u114))
(define-constant ERR_NOT_CURRENT_OWNER (err u115))

(define-data-var next-transfer-id uint u1)

(define-data-var next-rating-id uint u1)

(define-data-var next-proposal-id uint u1)
(define-data-var next-certification-id uint u1)
(define-data-var next-audit-id uint u1)

(define-map certifiers
    principal
    bool
)
(define-map auditors
    principal
    bool
)

(define-map certifications
    uint
    {
        producer: principal,
        certifier: principal,
        product-type: (string-ascii 50),
        certification-date: uint,
        expiry-date: uint,
        status: (string-ascii 20),
        score: uint,
        location: (string-ascii 100),
        standards-met: (list 10 (string-ascii 50)),
    }
)

(define-map audits
    uint
    {
        certification-id: uint,
        auditor: principal,
        audit-date: uint,
        findings: (string-ascii 500),
        compliance-score: uint,
        recommendations: (string-ascii 500),
        next-audit-date: uint,
    }
)

(define-map producer-certifications
    principal
    (list 50 uint)
)
(define-map certification-audits
    uint
    (list 20 uint)
)

(define-public (add-certifier (certifier principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (ok (map-set certifiers certifier true))
    )
)

(define-public (add-auditor (auditor principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (ok (map-set auditors auditor true))
    )
)

(define-public (remove-certifier (certifier principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (ok (map-delete certifiers certifier))
    )
)

(define-public (remove-auditor (auditor principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (ok (map-delete auditors auditor))
    )
)

(define-public (issue-certification
        (producer principal)
        (product-type (string-ascii 50))
        (expiry-date uint)
        (score uint)
        (location (string-ascii 100))
        (standards-met (list 10 (string-ascii 50)))
    )
    (let (
            (certification-id (var-get next-certification-id))
            (current-certifications (default-to (list) (map-get? producer-certifications producer)))
        )
        (asserts! (default-to false (map-get? certifiers tx-sender))
            ERR_UNAUTHORIZED
        )
        (asserts! (<= score u100) ERR_INVALID_SCORE)
        (asserts! (> expiry-date stacks-block-height) ERR_INVALID_STATUS)

        (map-set certifications certification-id {
            producer: producer,
            certifier: tx-sender,
            product-type: product-type,
            certification-date: stacks-block-height,
            expiry-date: expiry-date,
            status: "active",
            score: score,
            location: location,
            standards-met: standards-met,
        })

        (map-set producer-certifications producer
            (unwrap-panic (as-max-len? (append current-certifications certification-id) u50))
        )

        (var-set next-certification-id (+ certification-id u1))
        (ok certification-id)
    )
)

(define-public (update-certification-status
        (certification-id uint)
        (new-status (string-ascii 20))
    )
    (let ((certification (unwrap! (map-get? certifications certification-id) ERR_NOT_FOUND)))
        (asserts! (is-eq tx-sender (get certifier certification))
            ERR_UNAUTHORIZED
        )

        (map-set certifications certification-id
            (merge certification { status: new-status })
        )
        (ok true)
    )
)

(define-public (conduct-audit
        (certification-id uint)
        (findings (string-ascii 500))
        (compliance-score uint)
        (recommendations (string-ascii 500))
        (next-audit-date uint)
    )
    (let (
            (audit-id (var-get next-audit-id))
            (certification (unwrap! (map-get? certifications certification-id) ERR_NOT_FOUND))
            (current-audits (default-to (list) (map-get? certification-audits certification-id)))
        )
        (asserts! (default-to false (map-get? auditors tx-sender))
            ERR_UNAUTHORIZED
        )
        (asserts! (<= compliance-score u100) ERR_INVALID_SCORE)

        (map-set audits audit-id {
            certification-id: certification-id,
            auditor: tx-sender,
            audit-date: stacks-block-height,
            findings: findings,
            compliance-score: compliance-score,
            recommendations: recommendations,
            next-audit-date: next-audit-date,
        })

        (map-set certification-audits certification-id
            (unwrap-panic (as-max-len? (append current-audits audit-id) u20))
        )

        (var-set next-audit-id (+ audit-id u1))
        (ok audit-id)
    )
)

(define-public (revoke-certification (certification-id uint))
    (let ((certification (unwrap! (map-get? certifications certification-id) ERR_NOT_FOUND)))
        (asserts! (is-eq tx-sender (get certifier certification))
            ERR_UNAUTHORIZED
        )

        (map-set certifications certification-id
            (merge certification { status: "revoked" })
        )
        (ok true)
    )
)

(define-read-only (get-certification (certification-id uint))
    (map-get? certifications certification-id)
)

(define-read-only (get-audit (audit-id uint))
    (map-get? audits audit-id)
)

(define-read-only (get-producer-certifications (producer principal))
    (map-get? producer-certifications producer)
)

(define-read-only (get-certification-audits (certification-id uint))
    (map-get? certification-audits certification-id)
)

(define-read-only (is-certifier (address principal))
    (default-to false (map-get? certifiers address))
)

(define-read-only (is-auditor (address principal))
    (default-to false (map-get? auditors address))
)

(define-read-only (is-certification-valid (certification-id uint))
    (match (map-get? certifications certification-id)
        certification (and
            (is-eq (get status certification) "active")
            (> (get expiry-date certification) stacks-block-height)
        )
        false
    )
)

(define-read-only (get-certification-score (certification-id uint))
    (match (map-get? certifications certification-id)
        certification (some (get score certification))
        none
    )
)

(define-read-only (get-latest-audit-score (certification-id uint))
    (match (map-get? certification-audits certification-id)
        audit-list (match (element-at audit-list (- (len audit-list) u1))
            latest-audit-id (match (map-get? audits latest-audit-id)
                audit (some (get compliance-score audit))
                none
            )
            none
        )
        none
    )
)

(define-read-only (get-contract-info)
    {
        total-certifications: (- (var-get next-certification-id) u1),
        total-audits: (- (var-get next-audit-id) u1),
        contract-owner: CONTRACT_OWNER,
    }
)

(define-map authority-members
    principal
    bool
)
(define-map proposal-votes
    {
        proposal-id: uint,
        voter: principal,
    }
    bool
)

(define-map proposals
    uint
    {
        proposer: principal,
        action-type: (string-ascii 20),
        target: principal,
        created-at: uint,
        executed: bool,
        votes-for: uint,
        votes-against: uint,
        description: (string-ascii 200),
    }
)

(define-public (add-authority-member (member principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (ok (map-set authority-members member true))
    )
)

(define-public (create-proposal
        (action-type (string-ascii 20))
        (target principal)
        (description (string-ascii 200))
    )
    (let ((proposal-id (var-get next-proposal-id)))
        (asserts! (default-to false (map-get? authority-members tx-sender))
            ERR_UNAUTHORIZED
        )

        (map-set proposals proposal-id {
            proposer: tx-sender,
            action-type: action-type,
            target: target,
            created-at: stacks-block-height,
            executed: false,
            votes-for: u0,
            votes-against: u0,
            description: description,
        })

        (var-set next-proposal-id (+ proposal-id u1))
        (ok proposal-id)
    )
)

(define-public (vote-on-proposal
        (proposal-id uint)
        (support bool)
    )
    (let (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
            (vote-key {
                proposal-id: proposal-id,
                voter: tx-sender,
            })
        )
        (asserts! (default-to false (map-get? authority-members tx-sender))
            ERR_UNAUTHORIZED
        )
        (asserts! (is-none (map-get? proposal-votes vote-key)) ERR_ALREADY_VOTED)
        (asserts!
            (< stacks-block-height
                (+ (get created-at proposal) PROPOSAL_DURATION)
            )
            ERR_PROPOSAL_EXPIRED
        )

        (map-set proposal-votes vote-key true)

        (map-set proposals proposal-id
            (merge proposal {
                votes-for: (if support
                    (+ (get votes-for proposal) u1)
                    (get votes-for proposal)
                ),
                votes-against: (if support
                    (get votes-against proposal)
                    (+ (get votes-against proposal) u1)
                ),
            })
        )
        (ok true)
    )
)

(define-public (execute-proposal (proposal-id uint))
    (let ((proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND)))
        (asserts! (>= (get votes-for proposal) REQUIRED_SIGNATURES)
            ERR_INSUFFICIENT_VOTES
        )
        (asserts! (not (get executed proposal)) ERR_ALREADY_EXISTS)

        (map-set proposals proposal-id (merge proposal { executed: true }))
        (ok true)
    )
)

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (has-voted
        (proposal-id uint)
        (voter principal)
    )
    (is-some (map-get? proposal-votes {
        proposal-id: proposal-id,
        voter: voter,
    }))
)

(define-read-only (is-authority-member (member principal))
    (default-to false (map-get? authority-members member))
)

(define-map ratings
    uint
    {
        certification-id: uint,
        rater: principal,
        rating: uint,
        comment: (string-ascii 200),
        timestamp: uint,
    }
)

(define-map certification-ratings
    uint
    (list 100 uint)
)
(define-map user-certification-ratings
    {
        user: principal,
        certification-id: uint,
    }
    bool
)

(define-public (submit-rating
        (certification-id uint)
        (rating uint)
        (comment (string-ascii 200))
    )
    (let (
            (rating-id (var-get next-rating-id))
            (certification (unwrap! (map-get? certifications certification-id) ERR_NOT_FOUND))
            (current-ratings (default-to (list) (map-get? certification-ratings certification-id)))
            (rating-key {
                user: tx-sender,
                certification-id: certification-id,
            })
        )
        (asserts! (and (>= rating u1) (<= rating u5)) ERR_INVALID_RATING)
        (asserts! (not (is-eq tx-sender (get producer certification)))
            ERR_SELF_RATING
        )
        (asserts! (is-none (map-get? user-certification-ratings rating-key))
            ERR_DUPLICATE_RATING
        )
        (asserts! (is-eq (get status certification) "active") ERR_INVALID_STATUS)

        (map-set ratings rating-id {
            certification-id: certification-id,
            rater: tx-sender,
            rating: rating,
            comment: comment,
            timestamp: stacks-block-height,
        })

        (map-set certification-ratings certification-id
            (unwrap-panic (as-max-len? (append current-ratings rating-id) u100))
        )

        (map-set user-certification-ratings rating-key true)
        (var-set next-rating-id (+ rating-id u1))
        (ok rating-id)
    )
)

(define-read-only (get-rating (rating-id uint))
    (map-get? ratings rating-id)
)

(define-read-only (get-certification-average-rating (certification-id uint))
    (match (map-get? certification-ratings certification-id)
        rating-list (let ((total-ratings (len rating-list)))
            (if (> total-ratings u0)
                (some (/ (fold calculate-rating-sum rating-list u0) total-ratings))
                none
            )
        )
        none
    )
)

(define-read-only (get-producer-reputation (producer principal))
    (match (map-get? producer-certifications producer)
        cert-list (some (calculate-producer-average producer cert-list))
        none
    )
)

(define-private (calculate-rating-sum
        (rating-id uint)
        (sum uint)
    )
    (match (map-get? ratings rating-id)
        rating (+ sum (get rating rating))
        sum
    )
)

(define-private (calculate-producer-average
        (producer principal)
        (cert-list (list 50 uint))
    )
    (fold calc-cert-avg cert-list {
        total: u0,
        count: u0,
        result: u0,
    })
)

(define-private (calc-cert-avg
        (cert-id uint)
        (acc {
            total: uint,
            count: uint,
            result: uint,
        })
    )
    (match (get-certification-average-rating cert-id)
        avg-rating
        {
            total: (+ (get total acc) avg-rating),
            count: (+ (get count acc) u1),
            result: (if (> (+ (get count acc) u1) u0)
                (/ (+ (get total acc) avg-rating) (+ (get count acc) u1))
                u0
            ),
        }
        acc
    )
)


(define-map renewal-requests
    uint
    {
        certification-id: uint,
        requester: principal,
        request-date: uint,
        approved: bool,
        new-expiry-date: uint,
        renewal-fee-paid: bool,
    }
)

(define-data-var next-renewal-id uint u1)
(define-map certification-renewals
    uint
    (list 10 uint)
)

(define-public (request-renewal
        (certification-id uint)
        (new-expiry-date uint)
    )
    (let (
            (renewal-id (var-get next-renewal-id))
            (certification (unwrap! (map-get? certifications certification-id) ERR_NOT_FOUND))
            (current-renewals (default-to (list) (map-get? certification-renewals certification-id)))
        )
        (asserts! (is-eq tx-sender (get producer certification)) ERR_UNAUTHORIZED)
        (asserts!
            (<= stacks-block-height
                (+ (get expiry-date certification) URGENT_WARNING_PERIOD)
            )
            ERR_RENEWAL_NOT_DUE
        )
        (asserts! (> new-expiry-date (get expiry-date certification))
            ERR_INVALID_STATUS
        )

        (map-set renewal-requests renewal-id {
            certification-id: certification-id,
            requester: tx-sender,
            request-date: stacks-block-height,
            approved: false,
            new-expiry-date: new-expiry-date,
            renewal-fee-paid: true,
        })

        (map-set certification-renewals certification-id
            (unwrap-panic (as-max-len? (append current-renewals renewal-id) u10))
        )

        (var-set next-renewal-id (+ renewal-id u1))
        (ok renewal-id)
    )
)

(define-public (approve-renewal (renewal-id uint))
    (let (
            (renewal-request (unwrap! (map-get? renewal-requests renewal-id) ERR_NOT_FOUND))
            (certification-id (get certification-id renewal-request))
            (certification (unwrap! (map-get? certifications certification-id) ERR_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender (get certifier certification))
            ERR_UNAUTHORIZED
        )
        (asserts! (not (get approved renewal-request)) ERR_ALREADY_EXISTS)

        (map-set renewal-requests renewal-id
            (merge renewal-request { approved: true })
        )

        (map-set certifications certification-id
            (merge certification {
                expiry-date: (get new-expiry-date renewal-request),
                status: "active",
            })
        )
        (ok true)
    )
)

(define-read-only (get-renewal-request (renewal-id uint))
    (map-get? renewal-requests renewal-id)
)

(define-read-only (get-certification-renewal-status (certification-id uint))
    (match (map-get? certifications certification-id)
        certification (some (let ((remaining-blocks (- (get expiry-date certification) stacks-block-height)))
            {
                certification-id: certification-id,
                expires-in: remaining-blocks,
                status: (if (<= remaining-blocks u0)
                    "expired"
                    (if (<= remaining-blocks URGENT_WARNING_PERIOD)
                        "urgent"
                        (if (<= remaining-blocks EARLY_WARNING_PERIOD)
                            "warning"
                            "active"
                        )
                    )
                ),
                renewal-eligible: (<= remaining-blocks EARLY_WARNING_PERIOD),
            }
        ))
        none
    )
)


(define-map transfer-requests
    uint
    {
        certification-id: uint,
        from-owner: principal,
        to-owner: principal,
        request-date: uint,
        approved: bool,
        completed: bool,
    }
)

(define-map certification-transfers
    uint
    (list 20 uint)
)

(define-map ownership-history
    {
        certification-id: uint,
        transfer-id: uint,
    }
    {
        previous-owner: principal,
        new-owner: principal,
        transfer-date: uint,
        approved-by: principal,
    }
)

(define-public (request-transfer (certification-id uint) (new-owner principal))
    (let (
            (transfer-id (var-get next-transfer-id))
            (certification (unwrap! (map-get? certifications certification-id) ERR_NOT_FOUND))
            (current-transfers (default-to (list) (map-get? certification-transfers certification-id)))
        )
        (asserts! (is-eq tx-sender (get producer certification)) ERR_NOT_CURRENT_OWNER)
        (asserts! (is-eq (get status certification) "active") ERR_INVALID_STATUS)
        
        (map-set transfer-requests transfer-id {
            certification-id: certification-id,
            from-owner: tx-sender,
            to-owner: new-owner,
            request-date: stacks-block-height,
            approved: false,
            completed: false,
        })
        
        (map-set certification-transfers certification-id
            (unwrap-panic (as-max-len? (append current-transfers transfer-id) u20))
        )
        
        (var-set next-transfer-id (+ transfer-id u1))
        (ok transfer-id)
    )
)

(define-public (approve-transfer (transfer-id uint))
    (let (
            (transfer (unwrap! (map-get? transfer-requests transfer-id) ERR_NOT_FOUND))
            (certification (unwrap! (map-get? certifications (get certification-id transfer)) ERR_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender (get certifier certification)) ERR_UNAUTHORIZED)
        (asserts! (not (get approved transfer)) ERR_ALREADY_EXISTS)
        (asserts! (not (get completed transfer)) ERR_ALREADY_EXISTS)
        
        (map-set transfer-requests transfer-id (merge transfer { approved: true, completed: true }))
        
        (map-set certifications (get certification-id transfer)
            (merge certification { producer: (get to-owner transfer) })
        )
        
        (map-set ownership-history {
            certification-id: (get certification-id transfer),
            transfer-id: transfer-id,
        } {
            previous-owner: (get from-owner transfer),
            new-owner: (get to-owner transfer),
            transfer-date: stacks-block-height,
            approved-by: tx-sender,
        })
        
        (ok true)
    )
)

(define-read-only (get-transfer-request (transfer-id uint))
    (map-get? transfer-requests transfer-id)
)

(define-read-only (get-ownership-history (certification-id uint))
    (map-get? certification-transfers certification-id)
)

(define-read-only (get-transfer-details (certification-id uint) (transfer-id uint))
    (map-get? ownership-history {
        certification-id: certification-id,
        transfer-id: transfer-id,
    })
)


(define-private (pick-last (id uint) (acc uint)) id)

(define-private (count (id uint) (acc uint)) (+ acc u1))

(define-read-only (get-certification-risk (certification-id uint))
  (match (map-get? certifications certification-id)
    cert
    (let (
      (expired (not (and (is-eq (get status cert) "active")
                         (> (get expiry-date cert) stacks-block-height))))
      (audit-ids (default-to (list) (map-get? certification-audits certification-id)))
      (last-audit-id (fold pick-last audit-ids u0))
      (last-audit (map-get? audits last-audit-id))
      (audit-overdue (if (is-some last-audit)
                         (<= (get next-audit-date (unwrap-panic last-audit))
                             stacks-block-height)
                         true))
      (low-compliance (if (is-some last-audit)
                          (< (get compliance-score (unwrap-panic last-audit)) u70)
                          true))
      (transfer-ids (default-to (list) (map-get? certification-transfers certification-id)))
      (transfer-count (fold count transfer-ids u0))
      (frequent-transfers (> transfer-count u2))
      (risk-score (+ (if expired u3 u0)
                     (if audit-overdue u1 u0)
                     (if low-compliance u1 u0)
                     (if frequent-transfers u1 u0)))
      (level (if (or expired (>= risk-score u3))
                 "high"
                 (if (>= risk-score u1) "medium" "low")))
    )
      (some {
        certification-id: certification-id,
        level: level,
        expired: expired,
        audit-overdue: audit-overdue,
        low-compliance: low-compliance,
        frequent-transfers: frequent-transfers,
        last-audit-id: (if (> last-audit-id u0) (some last-audit-id) none),
      })
    )
    none
  )
)