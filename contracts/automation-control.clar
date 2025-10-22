;; Building Automation Control System
;; Manages equipment integration, system programming, and maintenance schedules

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))

(define-map equipment-registry
    uint
    {
        building-id: uint,
        equipment-type: (string-ascii 50),
        manufacturer: (string-ascii 100),
        model: (string-ascii 100),
        install-date: uint,
        status: (string-ascii 20),
        operator: principal
    }
)

(define-map automation-programs
    uint
    {
        equipment-id: uint,
        program-name: (string-ascii 100),
        schedule: (string-ascii 200),
        active: bool,
        created-by: principal,
        last-updated: uint
    }
)

(define-map maintenance-schedules
    { equipment-id: uint, schedule-id: uint }
    {
        maintenance-type: (string-ascii 50),
        frequency-days: uint,
        last-service: uint,
        next-service: uint,
        technician: principal
    }
)

(define-data-var equipment-nonce uint u0)
(define-data-var program-nonce uint u0)

(define-read-only (get-equipment (equipment-id uint))
    (map-get? equipment-registry equipment-id)
)

(define-read-only (get-program (program-id uint))
    (map-get? automation-programs program-id)
)

(define-read-only (get-maintenance-schedule (equipment-id uint) (schedule-id uint))
    (map-get? maintenance-schedules { equipment-id: equipment-id, schedule-id: schedule-id })
)

(define-public (register-equipment
    (building-id uint)
    (equipment-type (string-ascii 50))
    (manufacturer (string-ascii 100))
    (model (string-ascii 100)))
    (let
        (
            (equipment-id (var-get equipment-nonce))
        )
        (map-set equipment-registry
            equipment-id
            {
                building-id: building-id,
                equipment-type: equipment-type,
                manufacturer: manufacturer,
                model: model,
                install-date: stacks-block-height,
                status: "active",
                operator: tx-sender
            }
        )
        (var-set equipment-nonce (+ equipment-id u1))
        (ok equipment-id)
    )
)

(define-public (create-automation-program
    (equipment-id uint)
    (program-name (string-ascii 100))
    (schedule (string-ascii 200)))
    (let
        (
            (program-id (var-get program-nonce))
            (equipment (unwrap! (map-get? equipment-registry equipment-id) err-not-found))
        )
        (asserts! (is-eq (get operator equipment) tx-sender) err-unauthorized)
        (map-set automation-programs
            program-id
            {
                equipment-id: equipment-id,
                program-name: program-name,
                schedule: schedule,
                active: true,
                created-by: tx-sender,
                last-updated: stacks-block-height
            }
        )
        (var-set program-nonce (+ program-id u1))
        (ok program-id)
    )
)

(define-public (schedule-maintenance
    (equipment-id uint)
    (schedule-id uint)
    (maintenance-type (string-ascii 50))
    (frequency-days uint)
    (technician principal))
    (let
        (
            (equipment (unwrap! (map-get? equipment-registry equipment-id) err-not-found))
        )
        (asserts! (is-eq (get operator equipment) tx-sender) err-unauthorized)
        (asserts! (> frequency-days u0) err-invalid-input)
        (map-set maintenance-schedules
            { equipment-id: equipment-id, schedule-id: schedule-id }
            {
                maintenance-type: maintenance-type,
                frequency-days: frequency-days,
                last-service: stacks-block-height,
                next-service: (+ stacks-block-height frequency-days),
                technician: technician
            }
        )
        (ok true)
    )
)

(define-public (update-equipment-status (equipment-id uint) (new-status (string-ascii 20)))
    (let
        (
            (equipment (unwrap! (map-get? equipment-registry equipment-id) err-not-found))
        )
        (asserts! (is-eq (get operator equipment) tx-sender) err-unauthorized)
        (ok (map-set equipment-registry
            equipment-id
            (merge equipment { status: new-status })
        ))
    )
)

(define-public (toggle-program (program-id uint))
    (let
        (
            (program (unwrap! (map-get? automation-programs program-id) err-not-found))
        )
        (asserts! (is-eq (get created-by program) tx-sender) err-unauthorized)
        (ok (map-set automation-programs
            program-id
            (merge program { active: (not (get active program)), last-updated: stacks-block-height })
        ))
    )
)

(define-public (record-maintenance (equipment-id uint) (schedule-id uint))
    (let
        (
            (schedule (unwrap! (map-get? maintenance-schedules { equipment-id: equipment-id, schedule-id: schedule-id }) err-not-found))
        )
        (asserts! (is-eq (get technician schedule) tx-sender) err-unauthorized)
        (ok (map-set maintenance-schedules
            { equipment-id: equipment-id, schedule-id: schedule-id }
            (merge schedule {
                last-service: stacks-block-height,
                next-service: (+ stacks-block-height (get frequency-days schedule))
            })
        ))
    )
)


;; title: automation-control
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

