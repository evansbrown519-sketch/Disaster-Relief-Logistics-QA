;; relief-capa
;; Corrective and preventive actions registry for relief logistics.
;; No cross-contract calls or trait usage.

(define-constant ERR-NOT-OWNER u200)
(define-constant ERR-OWNER-NOT-SET u201)
(define-constant ERR-CAPA-EXISTS u202)
(define-constant ERR-CAPA-NOT-FOUND u203)
(define-constant ERR-CLOSED u204)

(define-data-var owner (optional principal) none)

;; simple counter to timestamp writes
(define-data-var seq uint u0)
(define-private (bump-seq)
  (let ((n (var-get seq)))
    (var-set seq (+ n u1))
    n))

(define-read-only (get-owner)
  (var-get owner)
)

(define-read-only (is-owner (who principal))
  (match (var-get owner)
    o (is-eq who o)
    false))

(define-public (init (new-owner principal))
  (if (is-none (var-get owner))
      (begin (var-set owner (some new-owner)) (ok true))
      (err ERR-OWNER-NOT-SET)))

(define-map capas
  { shipment: uint }
  { cause: (string-ascii 80),
    plan: (string-ascii 120),
    accountable: principal,
    open: bool,
    outcome-checked: bool,
    outcome-ok: bool,
    notes: (string-ascii 120),
    created-at: uint,
    closed-at: (optional uint) })

(define-read-only (get-capa (shipment uint))
  (map-get? capas { shipment: shipment })
)

(define-read-only (is-open (shipment uint))
  (match (map-get? capas { shipment: shipment })
    r (get open r)
    false))

(define-public (open-capa (shipment uint)
                           (cause (string-ascii 80))
                           (plan (string-ascii 120))
                           (accountable principal))
  (if (is-owner tx-sender)
      (if (is-none (map-get? capas { shipment: shipment }))
          (begin
            (map-set capas { shipment: shipment }
              { cause: cause,
                plan: plan,
                accountable: accountable,
                open: true,
                outcome-checked: false,
                outcome-ok: false,
                notes: "",
                created-at: (bump-seq),
                closed-at: none })
            (ok true))
          (err ERR-CAPA-EXISTS))
      (err ERR-NOT-OWNER)))

(define-public (update-plan (shipment uint) (plan (string-ascii 120)))
  (if (is-owner tx-sender)
      (match (map-get? capas { shipment: shipment })
        r (if (get open r)
              (begin
                (map-set capas { shipment: shipment }
                  { cause: (get cause r),
                    plan: plan,
                    accountable: (get accountable r),
                    open: (get open r),
                    outcome-checked: (get outcome-checked r),
                    outcome-ok: (get outcome-ok r),
                    notes: (get notes r),
                    created-at: (get created-at r),
                    closed-at: (get closed-at r) })
                (ok true))
              (err ERR-CLOSED))
        (err ERR-CAPA-NOT-FOUND))
      (err ERR-NOT-OWNER)))

(define-public (assign-accountable (shipment uint) (accountable principal))
  (if (is-owner tx-sender)
      (match (map-get? capas { shipment: shipment })
        r (if (get open r)
              (begin
                (map-set capas { shipment: shipment }
                  { cause: (get cause r),
                    plan: (get plan r),
                    accountable: accountable,
                    open: (get open r),
                    outcome-checked: (get outcome-checked r),
                    outcome-ok: (get outcome-ok r),
                    notes: (get notes r),
                    created-at: (get created-at r),
                    closed-at: (get closed-at r) })
                (ok true))
              (err ERR-CLOSED))
        (err ERR-CAPA-NOT-FOUND))
      (err ERR-NOT-OWNER)))

(define-public (mark-outcome (shipment uint) (ok? bool) (notes (string-ascii 120)))
  (if (is-owner tx-sender)
      (match (map-get? capas { shipment: shipment })
        r (if (get open r)
              (begin
                (map-set capas { shipment: shipment }
                  { cause: (get cause r),
                    plan: (get plan r),
                    accountable: (get accountable r),
                    open: (get open r),
                    outcome-checked: true,
                    outcome-ok: ok?,
                    notes: notes,
                    created-at: (get created-at r),
                    closed-at: (get closed-at r) })
                (ok true))
              (err ERR-CLOSED))
        (err ERR-CAPA-NOT-FOUND))
      (err ERR-NOT-OWNER)))

(define-public (close-capa (shipment uint) (notes (string-ascii 120)))
  (if (is-owner tx-sender)
      (match (map-get? capas { shipment: shipment })
        r (if (get open r)
              (begin
                (map-set capas { shipment: shipment }
                  { cause: (get cause r),
                    plan: (get plan r),
                    accountable: (get accountable r),
                    open: false,
                    outcome-checked: (get outcome-checked r),
                    outcome-ok: (get outcome-ok r),
                    notes: notes,
                    created-at: (get created-at r),
                    closed-at: (some (bump-seq)) })
                (ok true))
              (err ERR-CLOSED))
        (err ERR-CAPA-NOT-FOUND))
      (err ERR-NOT-OWNER)))

