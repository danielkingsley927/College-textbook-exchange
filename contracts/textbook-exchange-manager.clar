;; Textbook Exchange Manager
;; Manages textbook buying, selling, rentals, and exchange coordination

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-not-available (err u104))
(define-constant err-invalid-params (err u105))
(define-constant err-already-rented (err u106))
(define-constant err-rental-overdue (err u107))

;; Data Variables
(define-data-var listing-nonce uint u0)
(define-data-var transaction-nonce uint u0)
(define-data-var rental-nonce uint u0)
(define-data-var exchange-nonce uint u0)

;; Data Maps
(define-map listings
    uint
    {
        seller: principal,
        title: (string-ascii 200),
        author: (string-ascii 100),
        isbn: (string-ascii 20),
        edition: (string-ascii 20),
        condition: (string-ascii 20),
        course-code: (string-ascii 20),
        sale-price: uint,
        rental-price: uint,
        available: bool,
        listing-type: (string-ascii 20),
        created-at: uint
    }
)

(define-map transactions
    uint
    {
        listing-id: uint,
        buyer: principal,
        seller: principal,
        price: uint,
        transaction-type: (string-ascii 20),
        status: (string-ascii 20),
        created-at: uint,
        completed-at: (optional uint)
    }
)

(define-map rentals
    uint
    {
        listing-id: uint,
        renter: principal,
        owner: principal,
        rental-price: uint,
        start-date: uint,
        due-date: uint,
        returned: bool,
        status: (string-ascii 20),
        created-at: uint
    }
)

(define-map exchanges
    uint
    {
        transaction-id: uint,
        location: (string-ascii 100),
        meeting-time: uint,
        status: (string-ascii 20),
        buyer-confirmed: bool,
        seller-confirmed: bool,
        created-at: uint
    }
)

(define-map seller-listings principal (list 100 uint))
(define-map buyer-transactions principal (list 100 uint))
(define-map renter-rentals principal (list 50 uint))
(define-map listing-transactions uint (list 50 uint))
(define-map course-listings (string-ascii 20) (list 200 uint))

;; Read-only functions
(define-read-only (get-listing (listing-id uint))
    (ok (map-get? listings listing-id))
)

(define-read-only (get-transaction (transaction-id uint))
    (ok (map-get? transactions transaction-id))
)

(define-read-only (get-rental (rental-id uint))
    (ok (map-get? rentals rental-id))
)

(define-read-only (get-exchange (exchange-id uint))
    (ok (map-get? exchanges exchange-id))
)

(define-read-only (get-seller-listings (seller principal))
    (ok (default-to (list) (map-get? seller-listings seller)))
)

(define-read-only (get-buyer-transactions (buyer principal))
    (ok (default-to (list) (map-get? buyer-transactions buyer)))
)

(define-read-only (get-renter-rentals (renter principal))
    (ok (default-to (list) (map-get? renter-rentals renter)))
)

(define-read-only (get-course-listings (course-code (string-ascii 20)))
    (ok (default-to (list) (map-get? course-listings course-code)))
)

(define-read-only (get-listing-nonce)
    (ok (var-get listing-nonce))
)

;; Public functions

;; Create listing
(define-public (create-listing
    (title (string-ascii 200))
    (author (string-ascii 100))
    (isbn (string-ascii 20))
    (edition (string-ascii 20))
    (condition (string-ascii 20))
    (course-code (string-ascii 20))
    (sale-price uint)
    (rental-price uint)
    (listing-type (string-ascii 20)))
    (let
        (
            (listing-id (+ (var-get listing-nonce) u1))
        )
        (asserts! (or (> sale-price u0) (> rental-price u0)) err-invalid-params)
        
        (map-set listings listing-id {
            seller: tx-sender,
            title: title,
            author: author,
            isbn: isbn,
            edition: edition,
            condition: condition,
            course-code: course-code,
            sale-price: sale-price,
            rental-price: rental-price,
            available: true,
            listing-type: listing-type,
            created-at: block-height
        })
        
        (map-set seller-listings tx-sender
            (unwrap-panic (as-max-len?
                (append (default-to (list) (map-get? seller-listings tx-sender)) listing-id)
                u100)))
        
        (map-set course-listings course-code
            (unwrap-panic (as-max-len?
                (append (default-to (list) (map-get? course-listings course-code)) listing-id)
                u200)))
        
        (var-set listing-nonce listing-id)
        (ok listing-id)
    )
)

;; Purchase textbook
(define-public (purchase-textbook (listing-id uint))
    (let
        (
            (listing-data (unwrap! (map-get? listings listing-id) err-not-found))
            (transaction-id (+ (var-get transaction-nonce) u1))
        )
        (asserts! (get available listing-data) err-not-available)
        (asserts! (> (get sale-price listing-data) u0) err-invalid-params)
        (asserts! (not (is-eq tx-sender (get seller listing-data))) err-invalid-params)
        
        (map-set transactions transaction-id {
            listing-id: listing-id,
            buyer: tx-sender,
            seller: (get seller listing-data),
            price: (get sale-price listing-data),
            transaction-type: "purchase",
            status: "pending",
            created-at: block-height,
            completed-at: none
        })
        
        (map-set listings listing-id (merge listing-data {
            available: false
        }))
        
        (map-set buyer-transactions tx-sender
            (unwrap-panic (as-max-len?
                (append (default-to (list) (map-get? buyer-transactions tx-sender)) transaction-id)
                u100)))
        
        (map-set listing-transactions listing-id
            (unwrap-panic (as-max-len?
                (append (default-to (list) (map-get? listing-transactions listing-id)) transaction-id)
                u50)))
        
        (var-set transaction-nonce transaction-id)
        (ok transaction-id)
    )
)

;; Rent textbook
(define-public (rent-textbook
    (listing-id uint)
    (duration uint))
    (let
        (
            (listing-data (unwrap! (map-get? listings listing-id) err-not-found))
            (rental-id (+ (var-get rental-nonce) u1))
            (due-date (+ block-height duration))
        )
        (asserts! (get available listing-data) err-not-available)
        (asserts! (> (get rental-price listing-data) u0) err-invalid-params)
        (asserts! (> duration u0) err-invalid-params)
        (asserts! (not (is-eq tx-sender (get seller listing-data))) err-invalid-params)
        
        (map-set rentals rental-id {
            listing-id: listing-id,
            renter: tx-sender,
            owner: (get seller listing-data),
            rental-price: (get rental-price listing-data),
            start-date: block-height,
            due-date: due-date,
            returned: false,
            status: "active",
            created-at: block-height
        })
        
        (map-set listings listing-id (merge listing-data {
            available: false
        }))
        
        (map-set renter-rentals tx-sender
            (unwrap-panic (as-max-len?
                (append (default-to (list) (map-get? renter-rentals tx-sender)) rental-id)
                u50)))
        
        (var-set rental-nonce rental-id)
        (ok rental-id)
    )
)

;; Return rental
(define-public (return-rental (rental-id uint))
    (let
        (
            (rental-data (unwrap! (map-get? rentals rental-id) err-not-found))
            (listing-data (unwrap! (map-get? listings (get listing-id rental-data)) err-not-found))
        )
        (asserts! (is-eq tx-sender (get renter rental-data)) err-unauthorized)
        (asserts! (not (get returned rental-data)) err-invalid-status)
        
        (map-set rentals rental-id (merge rental-data {
            returned: true,
            status: "completed"
        }))
        
        (map-set listings (get listing-id rental-data) (merge listing-data {
            available: true
        }))
        
        (ok true)
    )
)

;; Schedule exchange
(define-public (schedule-exchange
    (transaction-id uint)
    (location (string-ascii 100))
    (meeting-time uint))
    (let
        (
            (transaction-data (unwrap! (map-get? transactions transaction-id) err-not-found))
            (exchange-id (+ (var-get exchange-nonce) u1))
        )
        (asserts! (or (is-eq tx-sender (get buyer transaction-data))
                     (is-eq tx-sender (get seller transaction-data))) err-unauthorized)
        (asserts! (> meeting-time block-height) err-invalid-params)
        
        (map-set exchanges exchange-id {
            transaction-id: transaction-id,
            location: location,
            meeting-time: meeting-time,
            status: "scheduled",
            buyer-confirmed: false,
            seller-confirmed: false,
            created-at: block-height
        })
        
        (var-set exchange-nonce exchange-id)
        (ok exchange-id)
    )
)

;; Confirm exchange
(define-public (confirm-exchange (exchange-id uint))
    (let
        (
            (exchange-data (unwrap! (map-get? exchanges exchange-id) err-not-found))
            (transaction-data (unwrap! (map-get? transactions (get transaction-id exchange-data)) err-not-found))
        )
        (asserts! (or (is-eq tx-sender (get buyer transaction-data))
                     (is-eq tx-sender (get seller transaction-data))) err-unauthorized)
        
        (if (is-eq tx-sender (get buyer transaction-data))
            (map-set exchanges exchange-id (merge exchange-data {
                buyer-confirmed: true
            }))
            (map-set exchanges exchange-id (merge exchange-data {
                seller-confirmed: true
            }))
        )
        
        (let
            (
                (updated-exchange (unwrap! (map-get? exchanges exchange-id) err-not-found))
            )
            (if (and (get buyer-confirmed updated-exchange) (get seller-confirmed updated-exchange))
                (begin
                    (map-set exchanges exchange-id (merge updated-exchange {
                        status: "completed"
                    }))
                    (map-set transactions (get transaction-id exchange-data) (merge transaction-data {
                        status: "completed",
                        completed-at: (some block-height)
                    }))
                )
                true
            )
        )
        
        (ok true)
    )
)

;; Update listing availability
(define-public (update-listing-availability (listing-id uint) (available bool))
    (let
        (
            (listing-data (unwrap! (map-get? listings listing-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get seller listing-data)) err-unauthorized)
        
        (map-set listings listing-id (merge listing-data {
            available: available
        }))
        
        (ok true)
    )
)

;; Update listing prices
(define-public (update-listing-prices
    (listing-id uint)
    (sale-price uint)
    (rental-price uint))
    (let
        (
            (listing-data (unwrap! (map-get? listings listing-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get seller listing-data)) err-unauthorized)
        
        (map-set listings listing-id (merge listing-data {
            sale-price: sale-price,
            rental-price: rental-price
        }))
        
        (ok true)
    )
)

;; Cancel transaction
(define-public (cancel-transaction (transaction-id uint))
    (let
        (
            (transaction-data (unwrap! (map-get? transactions transaction-id) err-not-found))
            (listing-data (unwrap! (map-get? listings (get listing-id transaction-data)) err-not-found))
        )
        (asserts! (or (is-eq tx-sender (get buyer transaction-data))
                     (is-eq tx-sender (get seller transaction-data))) err-unauthorized)
        (asserts! (is-eq (get status transaction-data) "pending") err-invalid-status)
        
        (map-set transactions transaction-id (merge transaction-data {
            status: "cancelled"
        }))
        
        (map-set listings (get listing-id transaction-data) (merge listing-data {
            available: true
        }))
        
        (ok true)
    )
)

