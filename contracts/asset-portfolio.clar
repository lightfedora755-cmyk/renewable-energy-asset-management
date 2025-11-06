;; Renewable Energy Asset Portfolio Management Contract

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))

;; Data Variables
(define-data-var asset-counter uint u0)

;; Data Maps
(define-map assets
  { asset-id: uint }
  {
    owner: principal,
    asset-type: (string-ascii 50),
    capacity-mw: uint,
    location: (string-ascii 100),
    installation-date: uint,
    performance-rating: uint,
    maintenance-status: (string-ascii 20),
    active: bool
  }
)

(define-map financial-metrics
  { asset-id: uint }
  {
    total-revenue: uint,
    operating-costs: uint,
    energy-produced: uint,
    last-updated: uint
  }
)

(define-map maintenance-records
  { asset-id: uint, record-id: uint }
  {
    maintenance-type: (string-ascii 50),
    cost: uint,
    performed-date: uint,
    next-scheduled: uint
  }
)

(define-map asset-managers
  { manager: principal }
  { authorized: bool }
)

;; Authorization Functions
(define-public (add-manager (manager principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set asset-managers { manager: manager } { authorized: true }))
  )
)

(define-public (remove-manager (manager principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set asset-managers { manager: manager } { authorized: false }))
  )
)

(define-read-only (is-authorized (manager principal))
  (default-to false (get authorized (map-get? asset-managers { manager: manager })))
)

;; Asset Management Functions
(define-public (register-asset 
  (asset-type (string-ascii 50))
  (capacity-mw uint)
  (location (string-ascii 100))
  (installation-date uint)
  (performance-rating uint))
  (let
    (
      (asset-id (+ (var-get asset-counter) u1))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized tx-sender)) err-unauthorized)
    (asserts! (is-none (map-get? assets { asset-id: asset-id })) err-already-exists)
    
    (map-set assets
      { asset-id: asset-id }
      {
        owner: tx-sender,
        asset-type: asset-type,
        capacity-mw: capacity-mw,
        location: location,
        installation-date: installation-date,
        performance-rating: performance-rating,
        maintenance-status: "operational",
        active: true
      }
    )
    
    (map-set financial-metrics
      { asset-id: asset-id }
      {
        total-revenue: u0,
        operating-costs: u0,
        energy-produced: u0,
        last-updated: burn-block-height
      }
    )
    
    (var-set asset-counter asset-id)
    (ok asset-id)
  )
)

(define-public (update-performance-rating (asset-id uint) (new-rating uint))
  (let
    (
      (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get owner asset)) (is-authorized tx-sender)) err-unauthorized)
    
    (ok (map-set assets
      { asset-id: asset-id }
      (merge asset { performance-rating: new-rating })
    ))
  )
)

(define-public (update-maintenance-status (asset-id uint) (status (string-ascii 20)))
  (let
    (
      (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get owner asset)) (is-authorized tx-sender)) err-unauthorized)
    
    (ok (map-set assets
      { asset-id: asset-id }
      (merge asset { maintenance-status: status })
    ))
  )
)

;; Financial Reporting Functions
(define-public (update-financial-metrics 
  (asset-id uint)
  (revenue uint)
  (costs uint)
  (energy uint))
  (let
    (
      (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
      (current-metrics (unwrap! (map-get? financial-metrics { asset-id: asset-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get owner asset)) (is-authorized tx-sender)) err-unauthorized)
    
    (ok (map-set financial-metrics
      { asset-id: asset-id }
      {
        total-revenue: (+ (get total-revenue current-metrics) revenue),
        operating-costs: (+ (get operating-costs current-metrics) costs),
        energy-produced: (+ (get energy-produced current-metrics) energy),
        last-updated: burn-block-height
      }
    ))
  )
)

(define-public (record-maintenance 
  (asset-id uint)
  (record-id uint)
  (maintenance-type (string-ascii 50))
  (cost uint)
  (performed-date uint)
  (next-scheduled uint))
  (let
    (
      (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get owner asset)) (is-authorized tx-sender)) err-unauthorized)
    
    (ok (map-set maintenance-records
      { asset-id: asset-id, record-id: record-id }
      {
        maintenance-type: maintenance-type,
        cost: cost,
        performed-date: performed-date,
        next-scheduled: next-scheduled
      }
    ))
  )
)

;; Read-Only Functions
(define-read-only (get-asset (asset-id uint))
  (ok (map-get? assets { asset-id: asset-id }))
)

(define-read-only (get-financial-metrics (asset-id uint))
  (ok (map-get? financial-metrics { asset-id: asset-id }))
)

(define-read-only (get-maintenance-record (asset-id uint) (record-id uint))
  (ok (map-get? maintenance-records { asset-id: asset-id, record-id: record-id }))
)

(define-read-only (get-asset-count)
  (ok (var-get asset-counter))
)


;; title: asset-portfolio
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

