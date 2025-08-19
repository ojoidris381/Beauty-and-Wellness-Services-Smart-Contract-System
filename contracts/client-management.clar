;; Beauty and Wellness Client Management Contract
;; Manages client profiles, allergies, preferences, and membership

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))

;; Membership Tiers
(define-constant TIER-BASIC u1)
(define-constant TIER-PREMIUM u2)
(define-constant TIER-VIP u3)

;; Data Variables
(define-data-var next-client-id uint u1)
(define-data-var total-clients uint u0)

;; Data Maps
(define-map clients
  { client-id: uint }
  {
    owner: principal,
    first-name: (string-ascii 50),
    last-name: (string-ascii 50),
    email: (string-ascii 100),
    phone: (string-ascii 20),
    date-of-birth: uint,
    membership-tier: uint,
    loyalty-points: uint,
    total-spent: uint,
    is-active: bool,
    created-at: uint,
    last-updated: uint
  }
)

(define-map client-by-owner
  { owner: principal }
  { client-id: uint }
)

(define-map client-allergies
  { client-id: uint }
  { allergies: (list 20 (string-ascii 50)) }
)

(define-map client-preferences
  { client-id: uint }
  {
    preferred-services: (list 10 (string-ascii 50)),
    preferred-providers: (list 5 uint),
    preferred-times: (list 7 (string-ascii 20)),
    special-notes: (string-ascii 500)
  }
)

(define-map client-history
  { client-id: uint }
  {
    total-appointments: uint,
    last-appointment: uint,
    favorite-service: (string-ascii 50),
    average-rating-given: uint
  }
)

;; Private Functions
(define-private (is-valid-string (str (string-ascii 100)))
  (> (len str) u0)
)

(define-private (is-valid-name (name (string-ascii 50)))
  (and (> (len name) u0) (< (len name) u51))
)

(define-private (is-valid-phone (phone (string-ascii 20)))
  (and (> (len phone) u9) (< (len phone) u21))
)

(define-private (is-valid-email (email (string-ascii 100)))
  (and (> (len email) u5) (< (len email) u101))
)

(define-private (is-valid-tier (tier uint))
  (and (>= tier TIER-BASIC) (<= tier TIER-VIP))
)

(define-private (calculate-tier-from-spending (total-spent uint))
  (if (>= total-spent u10000)
    TIER-VIP
    (if (>= total-spent u5000)
      TIER-PREMIUM
      TIER-BASIC
    )
  )
)

;; Public Functions

;; Register a new client
(define-public (register-client
  (first-name (string-ascii 50))
  (last-name (string-ascii 50))
  (email (string-ascii 100))
  (phone (string-ascii 20))
  (date-of-birth uint)
)
  (let
    (
      (client-id (var-get next-client-id))
      (existing-client (map-get? client-by-owner { owner: tx-sender }))
    )
    (asserts! (is-none existing-client) ERR-ALREADY-EXISTS)
    (asserts! (is-valid-name first-name) ERR-INVALID-INPUT)
    (asserts! (is-valid-name last-name) ERR-INVALID-INPUT)
    (asserts! (is-valid-email email) ERR-INVALID-INPUT)
    (asserts! (is-valid-phone phone) ERR-INVALID-INPUT)
    (asserts! (> date-of-birth u0) ERR-INVALID-INPUT)
    (asserts! (< date-of-birth block-height) ERR-INVALID-INPUT)

    (map-set clients
      { client-id: client-id }
      {
        owner: tx-sender,
        first-name: first-name,
        last-name: last-name,
        email: email,
        phone: phone,
        date-of-birth: date-of-birth,
        membership-tier: TIER-BASIC,
        loyalty-points: u0,
        total-spent: u0,
        is-active: true,
        created-at: block-height,
        last-updated: block-height
      }
    )

    (map-set client-by-owner
      { owner: tx-sender }
      { client-id: client-id }
    )

    (map-set client-history
      { client-id: client-id }
      {
        total-appointments: u0,
        last-appointment: u0,
        favorite-service: "",
        average-rating-given: u0
      }
    )

    (var-set next-client-id (+ client-id u1))
    (var-set total-clients (+ (var-get total-clients) u1))

    (ok client-id)
  )
)

;; Update client information
(define-public (update-client-info
  (first-name (string-ascii 50))
  (last-name (string-ascii 50))
  (email (string-ascii 100))
  (phone (string-ascii 20))
)
  (let
    (
      (client-lookup (map-get? client-by-owner { owner: tx-sender }))
    )
    (asserts! (is-some client-lookup) ERR-NOT-FOUND)
    (asserts! (is-valid-name first-name) ERR-INVALID-INPUT)
    (asserts! (is-valid-name last-name) ERR-INVALID-INPUT)
    (asserts! (is-valid-email email) ERR-INVALID-INPUT)
    (asserts! (is-valid-phone phone) ERR-INVALID-INPUT)

    (let
      (
        (client-id (get client-id (unwrap! client-lookup ERR-NOT-FOUND)))
        (current-client (unwrap! (map-get? clients { client-id: client-id }) ERR-NOT-FOUND))
      )
      (map-set clients
        { client-id: client-id }
        (merge current-client {
          first-name: first-name,
          last-name: last-name,
          email: email,
          phone: phone,
          last-updated: block-height
        })
      )
      (ok true)
    )
  )
)

;; Update client allergies
(define-public (update-allergies (allergies (list 20 (string-ascii 50))))
  (let
    (
      (client-lookup (map-get? client-by-owner { owner: tx-sender }))
    )
    (asserts! (is-some client-lookup) ERR-NOT-FOUND)
    (asserts! (< (len allergies) u21) ERR-INVALID-INPUT)

    (let
      (
        (client-id (get client-id (unwrap! client-lookup ERR-NOT-FOUND)))
      )
      (map-set client-allergies
        { client-id: client-id }
        { allergies: allergies }
      )
      (ok true)
    )
  )
)

;; Update client preferences
(define-public (update-preferences
  (preferred-services (list 10 (string-ascii 50)))
  (preferred-providers (list 5 uint))
  (preferred-times (list 7 (string-ascii 20)))
  (special-notes (string-ascii 500))
)
  (let
    (
      (client-lookup (map-get? client-by-owner { owner: tx-sender }))
    )
    (asserts! (is-some client-lookup) ERR-NOT-FOUND)
    (asserts! (< (len preferred-services) u11) ERR-INVALID-INPUT)
    (asserts! (< (len preferred-providers) u6) ERR-INVALID-INPUT)
    (asserts! (< (len preferred-times) u8) ERR-INVALID-INPUT)
    (asserts! (< (len special-notes) u501) ERR-INVALID-INPUT)

    (let
      (
        (client-id (get client-id (unwrap! client-lookup ERR-NOT-FOUND)))
      )
      (map-set client-preferences
        { client-id: client-id }
        {
          preferred-services: preferred-services,
          preferred-providers: preferred-providers,
          preferred-times: preferred-times,
          special-notes: special-notes
        }
      )
      (ok true)
    )
  )
)

;; Add loyalty points (called by appointment contract)
(define-public (add-loyalty-points (client-id uint) (points uint))
  (let
    (
      (client (map-get? clients { client-id: client-id }))
    )
    (asserts! (is-some client) ERR-NOT-FOUND)
    (asserts! (> points u0) ERR-INVALID-INPUT)

    (let
      (
        (current-client (unwrap! client ERR-NOT-FOUND))
        (new-points (+ (get loyalty-points current-client) points))
      )
      (map-set clients
        { client-id: client-id }
        (merge current-client {
          loyalty-points: new-points,
          last-updated: block-height
        })
      )
      (ok true)
    )
  )
)

;; Update spending and tier (called by payment contract)
(define-public (update-spending (client-id uint) (amount uint))
  (let
    (
      (client (map-get? clients { client-id: client-id }))
    )
    (asserts! (is-some client) ERR-NOT-FOUND)
    (asserts! (> amount u0) ERR-INVALID-INPUT)

    (let
      (
        (current-client (unwrap! client ERR-NOT-FOUND))
        (new-total (+ (get total-spent current-client) amount))
        (new-tier (calculate-tier-from-spending new-total))
      )
      (map-set clients
        { client-id: client-id }
        (merge current-client {
          total-spent: new-total,
          membership-tier: new-tier,
          last-updated: block-height
        })
      )
      (ok true)
    )
  )
)

;; Update appointment history (called by appointment contract)
(define-public (update-appointment-history
  (client-id uint)
  (service-type (string-ascii 50))
  (rating-given uint)
)
  (let
    (
      (client (map-get? clients { client-id: client-id }))
      (history (map-get? client-history { client-id: client-id }))
    )
    (asserts! (is-some client) ERR-NOT-FOUND)
    (asserts! (is-some history) ERR-NOT-FOUND)
    (asserts! (> (len service-type) u0) ERR-INVALID-INPUT)
    (asserts! (and (> rating-given u0) (< rating-given u6)) ERR-INVALID-INPUT)

    (let
      (
        (current-history (unwrap! history ERR-NOT-FOUND))
        (new-total-appointments (+ (get total-appointments current-history) u1))
        (current-avg (get average-rating-given current-history))
        (new-avg (if (is-eq current-avg u0)
                   rating-given
                   (/ (+ (* current-avg (get total-appointments current-history)) rating-given)
                      new-total-appointments)))
      )
      (map-set client-history
        { client-id: client-id }
        (merge current-history {
          total-appointments: new-total-appointments,
          last-appointment: block-height,
          favorite-service: service-type,
          average-rating-given: new-avg
        })
      )
      (ok true)
    )
  )
)

;; Deactivate client account
(define-public (deactivate-client)
  (let
    (
      (client-lookup (map-get? client-by-owner { owner: tx-sender }))
    )
    (asserts! (is-some client-lookup) ERR-NOT-FOUND)

    (let
      (
        (client-id (get client-id (unwrap! client-lookup ERR-NOT-FOUND)))
        (current-client (unwrap! (map-get? clients { client-id: client-id }) ERR-NOT-FOUND))
      )
      (map-set clients
        { client-id: client-id }
        (merge current-client {
          is-active: false,
          last-updated: block-height
        })
      )
      (ok true)
    )
  )
)

;; Reactivate client account
(define-public (reactivate-client)
  (let
    (
      (client-lookup (map-get? client-by-owner { owner: tx-sender }))
    )
    (asserts! (is-some client-lookup) ERR-NOT-FOUND)

    (let
      (
        (client-id (get client-id (unwrap! client-lookup ERR-NOT-FOUND)))
        (current-client (unwrap! (map-get? clients { client-id: client-id }) ERR-NOT-FOUND))
      )
      (map-set clients
        { client-id: client-id }
        (merge current-client {
          is-active: true,
          last-updated: block-height
        })
      )
      (ok true)
    )
  )
)

;; Read-only Functions

;; Get client by ID
(define-read-only (get-client (client-id uint))
  (map-get? clients { client-id: client-id })
)

;; Get client by owner
(define-read-only (get-client-by-owner (owner principal))
  (match (map-get? client-by-owner { owner: owner })
    client-lookup (map-get? clients { client-id: (get client-id client-lookup) })
    none
  )
)

;; Get client ID by owner
(define-read-only (get-client-id-by-owner (owner principal))
  (map-get? client-by-owner { owner: owner })
)

;; Get client allergies
(define-read-only (get-client-allergies (client-id uint))
  (map-get? client-allergies { client-id: client-id })
)

;; Get client preferences
(define-read-only (get-client-preferences (client-id uint))
  (map-get? client-preferences { client-id: client-id })
)

;; Get client history
(define-read-only (get-client-history (client-id uint))
  (map-get? client-history { client-id: client-id })
)

;; Check if client is active
(define-read-only (is-client-active (client-id uint))
  (match (map-get? clients { client-id: client-id })
    client (ok (get is-active client))
    ERR-NOT-FOUND
  )
)

;; Get client membership tier
(define-read-only (get-client-tier (client-id uint))
  (match (map-get? clients { client-id: client-id })
    client (ok (get membership-tier client))
    ERR-NOT-FOUND
  )
)

;; Get client loyalty points
(define-read-only (get-loyalty-points (client-id uint))
  (match (map-get? clients { client-id: client-id })
    client (ok (get loyalty-points client))
    ERR-NOT-FOUND
  )
)

;; Get total number of clients
(define-read-only (get-total-clients)
  (var-get total-clients)
)

;; Get next client ID
(define-read-only (get-next-client-id)
  (var-get next-client-id)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  CONTRACT-OWNER
)
