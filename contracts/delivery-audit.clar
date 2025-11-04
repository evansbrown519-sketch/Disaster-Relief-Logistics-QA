;; delivery-audit
;; Assure quality and timeliness of relief supply chains with verifiable evidence.
;; No cross-contract calls or trait usage.

(define-constant ERR-NOT-OWNER u100)
(define-constant ERR-NOT-AUDITOR u101)
(define-constant ERR-OWNER-NOT-SET u102)
(define-constant ERR-SHIPMENT-EXISTS u103)
(define-constant ERR-SHIPMENT-NOT-FOUND u104)
(define-constant ERR-INDEX-RANGE u105)

;; simple monotonic counter to timestamp writes (avoids env-specific block height)
(define-data-var seq uint u0)
(define-private (bump-seq)
  (let ((n (var-get seq)))
    (var-set seq (+ n u1))
    n))

;; ----------------------------
;; Ownership & roles
;; ----------------------------
(define-data-var owner (optional principal) none)

(define-map auditors
  { who: principal }
  { enabled: bool })

(define-read-only (get-owner)
  (var-get owner)
)

(define-read-only (is-owner (who principal))
  (match (var-get owner)
    owner-principal (is-eq who owner-principal)
    false))

(define-read-only (is-auditor (who principal))
  (match (map-get? auditors { who: who })
    r (get enabled r)
    false)
)

(define-public (init (new-owner principal))
  (if (is-none (var-get owner))
      (begin
        (var-set owner (some new-owner))
        (ok true))
      (err ERR-OWNER-NOT-SET)))

(define-public (set-auditor (who principal) (enabled bool))
  (if (is-owner tx-sender)
      (begin
        (map-set auditors { who: who } { enabled: enabled })
        (ok enabled))
      (err ERR-NOT-OWNER)))

;; ----------------------------
;; Shipments & audits
;; ----------------------------
(define-map shipments
  { id: uint }
  { eta: uint, recipient: principal, created-at: uint })

(define-map audit-idx
  { id: uint }
  { next: uint })

(define-map audits
  { id: uint, idx: uint }
  { auditor: principal,
    condition: (string-ascii 96),
    complete: bool,
    lat: int,
    lon: int,
    ref: (optional (string-ascii 64)),
    at: uint })

;; ETA change history (optional, for transparency)
(define-map eta-idx
  { id: uint }
  { next: uint })

(define-map eta-changes
  { id: uint, idx: uint }
  { eta: uint, why: (string-ascii 80), at: uint })

(define-read-only (get-shipment (id uint))
  (map-get? shipments { id: id })
)

(define-read-only (get-audit-count (id uint))
  (match (map-get? audit-idx { id: id })
    r (get next r)
    u0)
)

(define-read-only (get-audit (id uint) (idx uint))
  (map-get? audits { id: id, idx: idx })
)

(define-read-only (get-eta-change-count (id uint))
  (match (map-get? eta-idx { id: id })
    r (get next r)
    u0)
)

(define-read-only (get-eta-change (id uint) (idx uint))
  (map-get? eta-changes { id: id, idx: idx })
)

(define-public (register-shipment (id uint) (eta uint) (recipient principal))
  (if (or (is-owner tx-sender) (is-auditor tx-sender))
      (if (is-none (map-get? shipments { id: id }))
          (begin
            (map-set shipments { id: id } { eta: eta, recipient: recipient, created-at: (bump-seq) })
            (map-set audit-idx { id: id } { next: u0 })
            (map-set eta-idx { id: id } { next: u0 })
            (ok true))
          (err ERR-SHIPMENT-EXISTS))
      (err ERR-NOT-AUDITOR)))

(define-public (update-eta (id uint) (new-eta uint) (why (string-ascii 80)))
  (if (is-owner tx-sender)
      (let ((existing (map-get? shipments { id: id })))
        (match existing
s (let ((i (match (map-get? eta-idx { id: id }) r (get next r) u0)))
               (map-set shipments { id: id }
                 { eta: new-eta,
                   recipient: (get recipient s),
                   created-at: (get created-at s) })
(map-set eta-changes { id: id, idx: i } { eta: new-eta, why: why, at: (bump-seq) })
               (map-set eta-idx { id: id } { next: (+ i u1) })
               (ok true))
          (err ERR-SHIPMENT-NOT-FOUND)))
      (err ERR-NOT-OWNER)))

(define-public (record-audit
    (id uint)
    (condition (string-ascii 96))
    (complete bool)
    (lat int)
    (lon int)
    (ref (optional (string-ascii 64))))
  (if (or (is-owner tx-sender) (is-auditor tx-sender))
      (match (map-get? shipments { id: id })
        s (let ((i (match (map-get? audit-idx { id: id }) r (get next r) u0)))
             (map-set audits { id: id, idx: i }
               { auditor: tx-sender,
                 condition: condition,
                 complete: complete,
                 lat: lat,
                 lon: lon,
                 ref: ref,
                 at: (bump-seq) })
             (map-set audit-idx { id: id } { next: (+ i u1) })
             (ok i))
        (err ERR-SHIPMENT-NOT-FOUND))
      (err ERR-NOT-AUDITOR)))

;; Convenience: enable/disable self as auditor (owner only)
(define-public (toggle-self (enabled bool))
  (if (is-owner tx-sender)
      (begin
        (map-set auditors { who: tx-sender } { enabled: enabled })
        (ok enabled))
      (err ERR-NOT-OWNER)))

