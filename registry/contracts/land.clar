;; Land Registry Smart Contract
;; Manages land ownership, registration, and transfers

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-LAND-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-REGISTERED (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-TRANSFER-FAILED (err u104))

;; Data structures
(define-map lands
  { land-id: uint }
  {
    owner: principal,
    location: (string-ascii 256),
    area: uint,
    registered-at: uint,
    metadata: (string-ascii 512)
  }
)

(define-map land-counter
  { key: bool }
  { count: uint }
)

(define-map ownership-history
  { land-id: uint, index: uint }
  {
    from: principal,
    to: principal,
    timestamp: uint
  }
)

(define-map transfer-counter
  { land-id: uint }
  { count: uint }
)

;; Initialize counter
(define-private (get-next-land-id)
  (let ((current (default-to { count: u0 } (map-get? land-counter { key: true }))))
    (+ (get count current) u1)
  )
)

;; Register new land
(define-public (register-land (location (string-ascii 256)) (area uint) (metadata (string-ascii 512)))
  (let ((land-id (get-next-land-id)))
    (asserts! (> area u0) ERR-INVALID-INPUT)
    (asserts! (> (len location) u0) ERR-INVALID-INPUT)
    (map-set lands
      { land-id: land-id }
      {
        owner: tx-sender,
        location: location,
        area: area,
        registered-at: block-height,
        metadata: metadata
      }
    )
    (map-set land-counter { key: true } { count: land-id })
    (ok land-id)
  )
)

;; Get land details
(define-read-only (get-land (land-id uint))
  (map-get? lands { land-id: land-id })
)

;; Check land ownership
(define-read-only (is-owner (land-id uint) (principal-check principal))
  (match (map-get? lands { land-id: land-id })
    land (is-eq (get owner land) principal-check)
    false
  )
)

;; Transfer land ownership
(define-public (transfer-land (land-id uint) (new-owner principal))
  (let (
    (land (unwrap! (map-get? lands { land-id: land-id }) ERR-LAND-NOT-FOUND))
    (current-owner (get owner land))
    (transfer-index (default-to { count: u0 } (map-get? transfer-counter { land-id: land-id })))
  )
    (asserts! (is-eq current-owner tx-sender) ERR-UNAUTHORIZED)
    (asserts! (not (is-eq new-owner current-owner)) ERR-INVALID-INPUT)
    (map-set lands
      { land-id: land-id }
      (merge land { owner: new-owner })
    )
    (map-set ownership-history
      { land-id: land-id, index: (get count transfer-index) }
      {
        from: current-owner,
        to: new-owner,
        timestamp: block-height
      }
    )
    (map-set transfer-counter
      { land-id: land-id }
      { count: (+ (get count transfer-index) u1) }
    )
    (ok true)
  )
)

;; Get ownership history
(define-read-only (get-transfer-history (land-id uint) (index uint))
  (map-get? ownership-history { land-id: land-id, index: index })
)

;; Get total transfers for a land
(define-read-only (get-transfer-count (land-id uint))
  (default-to { count: u0 } (map-get? transfer-counter { land-id: land-id }))
)

;; Update land metadata (owner only)
(define-public (update-metadata (land-id uint) (new-metadata (string-ascii 512)))
  (let ((land (unwrap! (map-get? lands { land-id: land-id }) ERR-LAND-NOT-FOUND)))
    (asserts! (is-eq (get owner land) tx-sender) ERR-UNAUTHORIZED)
    (map-set lands
      { land-id: land-id }
      (merge land { metadata: new-metadata })
    )
    (ok true)
  )
)

;; Get total registered lands
(define-read-only (get-total-lands)
  (default-to { count: u0 } (map-get? land-counter { key: true }))
)

;; Verify land exists
(define-read-only (land-exists (land-id uint))
  (is-some (map-get? lands { land-id: land-id })
  )
)