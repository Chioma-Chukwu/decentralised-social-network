;; user-sovereignty.clar
;; Manages user control over personal data with full portability and deletion rights,
;; handles democratic governance where users vote on platform policies and algorithmic changes,
;; coordinates community-based content moderation with transparent appeals processes,
;; and provides privacy protection tools and education for safe social networking.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-voting-closed (err u105))
(define-constant err-already-voted (err u106))
(define-constant err-appeal-exists (err u107))

;; Data Variables
(define-data-var proposal-nonce uint u0)
(define-data-var moderation-nonce uint u0)
(define-data-var privacy-score-threshold uint u70)

;; Data Maps

;; User Profile Management
(define-map user-profiles
  principal
  {
    data-hash: (string-ascii 64),
    created-at: uint,
    privacy-level: uint,
    portability-enabled: bool,
    verified: bool
  }
)

;; Data Deletion Requests
(define-map deletion-requests
  principal
  {
    requested-at: uint,
    status: (string-ascii 20),
    completed-at: (optional uint)
  }
)

;; Governance Proposals
(define-map proposals
  uint
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    votes-for: uint,
    votes-against: uint,
    created-at: uint,
    ends-at: uint,
    executed: bool
  }
)

;; Voting Records
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, voted-at: uint }
)

;; Content Moderation Reports
(define-map moderation-reports
  uint
  {
    reporter: principal,
    content-hash: (string-ascii 64),
    reason: (string-utf8 200),
    reported-at: uint,
    status: (string-ascii 20),
    moderator: (optional principal)
  }
)

;; Moderation Appeals
(define-map moderation-appeals
  { report-id: uint, appellant: principal }
  {
    appeal-reason: (string-utf8 300),
    appealed-at: uint,
    status: (string-ascii 20)
  }
)

;; Privacy Settings
(define-map privacy-settings
  principal
  {
    visibility: (string-ascii 20),
    data-sharing: bool,
    analytics-opt-in: bool,
    third-party-access: bool
  }
)

;; Read-only Functions

(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-profiles user))
)

(define-read-only (get-deletion-request (user principal))
  (ok (map-get? deletion-requests user))
)

(define-read-only (get-proposal (proposal-id uint))
  (ok (map-get? proposals proposal-id))
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (ok (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

(define-read-only (get-moderation-report (report-id uint))
  (ok (map-get? moderation-reports report-id))
)

(define-read-only (get-privacy-settings (user principal))
  (ok (map-get? privacy-settings user))
)

(define-read-only (get-current-proposal-nonce)
  (ok (var-get proposal-nonce))
)

;; Public Functions

;; User Profile Management
(define-public (register-user (data-hash (string-ascii 64)) (privacy-level uint))
  (let ((user tx-sender))
    (asserts! (is-none (map-get? user-profiles user)) err-already-exists)
    (asserts! (<= privacy-level u100) err-invalid-data)
    (ok (map-set user-profiles user {
      data-hash: data-hash,
      created-at: stacks-block-height,
      privacy-level: privacy-level,
      portability-enabled: true,
      verified: false
    }))
  )
)

(define-public (update-user-data (data-hash (string-ascii 64)))
  (let ((user tx-sender))
    (match (map-get? user-profiles user)
      profile (ok (map-set user-profiles user
        (merge profile { data-hash: data-hash })
      ))
      err-not-found
    )
  )
)

(define-public (export-user-data)
  (let ((user tx-sender))
    (match (map-get? user-profiles user)
      profile (ok profile)
      err-not-found
    )
  )
)

(define-public (request-data-deletion)
  (let ((user tx-sender))
    (asserts! (is-some (map-get? user-profiles user)) err-not-found)
    (ok (map-set deletion-requests user {
      requested-at: stacks-block-height,
      status: "pending",
      completed-at: none
    }))
  )
)

(define-public (complete-data-deletion (user principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? deletion-requests user)
      request (begin
        (map-delete user-profiles user)
        (map-delete privacy-settings user)
        (ok (map-set deletion-requests user
          (merge request {
            status: "completed",
            completed-at: (some stacks-block-height)
          })
        ))
      )
      err-not-found
    )
  )
)

;; Governance Functions
(define-public (create-proposal (title (string-ascii 100)) (description (string-utf8 500)) (duration uint))
  (let
    (
      (proposal-id (var-get proposal-nonce))
      (proposer tx-sender)
    )
    (asserts! (is-some (map-get? user-profiles proposer)) err-unauthorized)
    (map-set proposals proposal-id {
      proposer: proposer,
      title: title,
      description: description,
      votes-for: u0,
      votes-against: u0,
      created-at: stacks-block-height,
      ends-at: (+ stacks-block-height duration),
      executed: false
    })
    (var-set proposal-nonce (+ proposal-id u1))
    (ok proposal-id)
  )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let
    (
      (voter tx-sender)
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
    )
    (asserts! (is-some (map-get? user-profiles voter)) err-unauthorized)
    (asserts! (< stacks-block-height (get ends-at proposal)) err-voting-closed)
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: voter })) err-already-voted)
    
    (map-set votes { proposal-id: proposal-id, voter: voter } {
      vote: vote-for,
      voted-at: stacks-block-height
    })
    
    (if vote-for
      (map-set proposals proposal-id
        (merge proposal { votes-for: (+ (get votes-for proposal) u1) })
      )
      (map-set proposals proposal-id
        (merge proposal { votes-against: (+ (get votes-against proposal) u1) })
      )
    )
    (ok true)
  )
)

;; Content Moderation Functions
(define-public (report-content (content-hash (string-ascii 64)) (reason (string-utf8 200)))
  (let
    (
      (report-id (var-get moderation-nonce))
      (reporter tx-sender)
    )
    (asserts! (is-some (map-get? user-profiles reporter)) err-unauthorized)
    (map-set moderation-reports report-id {
      reporter: reporter,
      content-hash: content-hash,
      reason: reason,
      reported-at: stacks-block-height,
      status: "pending",
      moderator: none
    })
    (var-set moderation-nonce (+ report-id u1))
    (ok report-id)
  )
)

(define-public (moderate-content (report-id uint) (action (string-ascii 20)))
  (let
    (
      (moderator tx-sender)
      (report (unwrap! (map-get? moderation-reports report-id) err-not-found))
    )
    (asserts! (is-some (map-get? user-profiles moderator)) err-unauthorized)
    (ok (map-set moderation-reports report-id
      (merge report {
        status: action,
        moderator: (some moderator)
      })
    ))
  )
)

(define-public (appeal-moderation (report-id uint) (appeal-reason (string-utf8 300)))
  (let
    (
      (appellant tx-sender)
      (report (unwrap! (map-get? moderation-reports report-id) err-not-found))
    )
    (asserts! (is-some (map-get? user-profiles appellant)) err-unauthorized)
    (asserts! (is-none (map-get? moderation-appeals { report-id: report-id, appellant: appellant })) err-appeal-exists)
    (ok (map-set moderation-appeals { report-id: report-id, appellant: appellant } {
      appeal-reason: appeal-reason,
      appealed-at: stacks-block-height,
      status: "pending"
    }))
  )
)

;; Privacy Functions
(define-public (update-privacy-settings 
  (visibility (string-ascii 20))
  (data-sharing bool)
  (analytics-opt-in bool)
  (third-party-access bool)
)
  (let ((user tx-sender))
    (asserts! (is-some (map-get? user-profiles user)) err-not-found)
    (ok (map-set privacy-settings user {
      visibility: visibility,
      data-sharing: data-sharing,
      analytics-opt-in: analytics-opt-in,
      third-party-access: third-party-access
    }))
  )
)

(define-public (set-privacy-level (level uint))
  (let ((user tx-sender))
    (asserts! (<= level u100) err-invalid-data)
    (match (map-get? user-profiles user)
      profile (ok (map-set user-profiles user
        (merge profile { privacy-level: level })
      ))
      err-not-found
    )
  )
)

;; title: user-sovereignty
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

