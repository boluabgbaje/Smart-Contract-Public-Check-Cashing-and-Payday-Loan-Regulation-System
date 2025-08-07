;; Debt Collection Oversight Contract
;; Regulates collection practices for delinquent payday loans

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-INVALID-INPUT (err u401))
(define-constant ERR-NOT-FOUND (err u402))
(define-constant ERR-CONTACT-LIMIT-EXCEEDED (err u403))
(define-constant ERR-HARASSMENT-DETECTED (err u404))

;; Data Variables
(define-data-var max-daily-contacts uint u3) ;; Maximum 3 contacts per day
(define-data-var max-weekly-contacts uint u7) ;; Maximum 7 contacts per week
(define-data-var next-collection-id uint u1)
(define-data-var next-violation-id uint u1)

;; Data Maps
(define-map collection-agencies
  { agency: principal }
  {
    agency-name: (string-ascii 50),
    is-licensed: bool,
    license-expiry: uint,
    violation-count: uint
  }
)

(define-map collection-activities
  { collection-id: uint }
  {
    agency: principal,
    debtor: principal,
    loan-id: uint,
    contact-type: (string-ascii 20),
    contact-date: uint,
    is-compliant: bool
  }
)

(define-map debtor-contact-log
  { debtor: principal, date: uint }
  {
    daily-contacts: uint,
    weekly-contacts: uint,
    last-contact-time: uint
  }
)

(define-map collection-violations
  { violation-id: uint }
  {
    agency: principal,
    debtor: principal,
    violation-type: (string-ascii 30),
    violation-date: uint,
    penalty-amount: uint,
    is-resolved: bool
  }
)

(define-map harassment-reports
  { debtor: principal, agency: principal }
  {
    report-count: uint,
    last-report-date: uint,
    severity-level: uint
  }
)

;; Read-only functions
(define-read-only (get-agency-info (agency principal))
  (map-get? collection-agencies { agency: agency })
)

(define-read-only (get-collection-activity (collection-id uint))
  (map-get? collection-activities { collection-id: collection-id })
)

(define-read-only (get-daily-contacts (debtor principal))
  (let
    (
      (today (/ block-height u144)) ;; Approximate day calculation
    )
    (match (map-get? debtor-contact-log { debtor: debtor, date: today })
      contact-data (get daily-contacts contact-data)
      u0
    )
  )
)

(define-read-only (is-agency-licensed (agency principal))
  (match (get-agency-info agency)
    agency-data
    (and
      (get is-licensed agency-data)
      (> (get license-expiry agency-data) block-height)
    )
    false
  )
)

(define-read-only (can-contact-debtor (debtor principal))
  (< (get-daily-contacts debtor) (var-get max-daily-contacts))
)

(define-read-only (get-violation (violation-id uint))
  (map-get? collection-violations { violation-id: violation-id })
)

;; Public functions
(define-public (register-collection-agency (agency-name (string-ascii 50)) (license-duration uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len agency-name) u0) ERR-INVALID-INPUT)
    (asserts! (> license-duration u0) ERR-INVALID-INPUT)

    (map-set collection-agencies
      { agency: tx-sender }
      {
        agency-name: agency-name,
        is-licensed: true,
        license-expiry: (+ block-height license-duration),
        violation-count: u0
      }
    )
    (ok true)
  )
)

(define-public (log-collection-contact (debtor principal) (loan-id uint) (contact-type (string-ascii 20)))
  (let
    (
      (collection-id (var-get next-collection-id))
      (today (/ block-height u144))
      (current-contacts (get-daily-contacts debtor))
    )
    (asserts! (is-agency-licensed tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len contact-type) u0) ERR-INVALID-INPUT)
    (asserts! (< current-contacts (var-get max-daily-contacts)) ERR-CONTACT-LIMIT-EXCEEDED)

    ;; Log the collection activity
    (map-set collection-activities
      { collection-id: collection-id }
      {
        agency: tx-sender,
        debtor: debtor,
        loan-id: loan-id,
        contact-type: contact-type,
        contact-date: block-height,
        is-compliant: true
      }
    )

    ;; Update contact log
    (map-set debtor-contact-log
      { debtor: debtor, date: today }
      {
        daily-contacts: (+ current-contacts u1),
        weekly-contacts: (+ current-contacts u1), ;; Simplified weekly tracking
        last-contact-time: block-height
      }
    )

    (var-set next-collection-id (+ collection-id u1))
    (ok collection-id)
  )
)

(define-public (report-harassment (agency principal) (violation-type (string-ascii 30)))
  (let
    (
      (violation-id (var-get next-violation-id))
      (harassment-data (default-to
        { report-count: u0, last-report-date: u0, severity-level: u1 }
        (map-get? harassment-reports { debtor: tx-sender, agency: agency })
      ))
    )
    (asserts! (> (len violation-type) u0) ERR-INVALID-INPUT)

    ;; Record the violation
    (map-set collection-violations
      { violation-id: violation-id }
      {
        agency: agency,
        debtor: tx-sender,
        violation-type: violation-type,
        violation-date: block-height,
        penalty-amount: u100, ;; $100 penalty
        is-resolved: false
      }
    )

    ;; Update harassment tracking
    (map-set harassment-reports
      { debtor: tx-sender, agency: agency }
      {
        report-count: (+ (get report-count harassment-data) u1),
        last-report-date: block-height,
        severity-level: (if (> (get report-count harassment-data) u2) u3 u1)
      }
    )

    ;; Update agency violation count
    (match (get-agency-info agency)
      agency-data
      (map-set collection-agencies
        { agency: agency }
        (merge agency-data { violation-count: (+ (get violation-count agency-data) u1) })
      )
      false ;; Agency not found, ignore
    )

    (var-set next-violation-id (+ violation-id u1))
    (ok violation-id)
  )
)

(define-public (resolve-violation (violation-id uint) (penalty-paid uint))
  (let
    (
      (violation-data (unwrap! (get-violation violation-id) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (>= penalty-paid (get penalty-amount violation-data)) ERR-INVALID-INPUT)
    (asserts! (not (get is-resolved violation-data)) ERR-INVALID-INPUT)

    (map-set collection-violations
      { violation-id: violation-id }
      (merge violation-data { is-resolved: true })
    )
    (ok true)
  )
)

(define-public (suspend-agency-license (agency principal))
  (let
    (
      (agency-data (unwrap! (get-agency-info agency) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set collection-agencies
      { agency: agency }
      (merge agency-data { is-licensed: false })
    )
    (ok true)
  )
)

(define-public (update-contact-limits (daily-limit uint) (weekly-limit uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> daily-limit u0) ERR-INVALID-INPUT)
    (asserts! (> weekly-limit u0) ERR-INVALID-INPUT)
    (asserts! (>= weekly-limit daily-limit) ERR-INVALID-INPUT)

    (var-set max-daily-contacts daily-limit)
    (var-set max-weekly-contacts weekly-limit)
    (ok true)
  )
)

(define-public (flag-excessive-contact (agency principal) (debtor principal))
  (let
    (
      (violation-id (var-get next-violation-id))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set collection-violations
      { violation-id: violation-id }
      {
        agency: agency,
        debtor: debtor,
        violation-type: "EXCESSIVE_CONTACT",
        violation-date: block-height,
        penalty-amount: u250, ;; $250 penalty for excessive contact
        is-resolved: false
      }
    )

    (var-set next-violation-id (+ violation-id u1))
    (ok violation-id)
  )
)
