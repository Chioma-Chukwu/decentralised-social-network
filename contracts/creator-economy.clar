;; creator-economy.clar
;; Facilitates direct creator monetisation without platform fees or algorithmic suppression,
;; manages community support systems for content creators including funding and collaboration tools,
;; handles transparent content promotion that prioritises creator intent over engagement manipulation,
;; and provides creator education and resource sharing for sustainable content creation.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-amount (err u204))
(define-constant err-insufficient-funds (err u205))
(define-constant err-campaign-ended (err u206))
(define-constant err-already-supported (err u207))
(define-constant err-invalid-data (err u208))

;; Data Variables
(define-data-var content-nonce uint u0)
(define-data-var campaign-nonce uint u0)
(define-data-var collaboration-nonce uint u0)
(define-data-var minimum-support-amount uint u1000000) ;; 1 STX in microSTX

;; Data Maps

;; Creator Profiles
(define-map creator-profiles
  principal
  {
    bio: (string-utf8 500),
    content-count: uint,
    total-earnings: uint,
    supporters-count: uint,
    verified: bool,
    joined-at: uint
  }
)

;; Content Registry
(define-map content-registry
  uint
  {
    creator: principal,
    content-hash: (string-ascii 64),
    title: (string-utf8 200),
    description: (string-utf8 500),
    published-at: uint,
    earnings: uint,
    views: uint,
    promoted: bool
  }
)

;; Creator Support (One-time tips)
(define-map creator-support
  { supporter: principal, creator: principal }
  {
    total-amount: uint,
    last-support-at: uint,
    support-count: uint
  }
)

;; Funding Campaigns
(define-map funding-campaigns
  uint
  {
    creator: principal,
    title: (string-utf8 200),
    description: (string-utf8 500),
    goal-amount: uint,
    current-amount: uint,
    backers-count: uint,
    created-at: uint,
    ends-at: uint,
    completed: bool
  }
)

;; Campaign Backers
(define-map campaign-backers
  { campaign-id: uint, backer: principal }
  {
    amount: uint,
    backed-at: uint
  }
)

;; Collaborations
(define-map collaborations
  uint
  {
    initiator: principal,
    collaborator: principal,
    project-description: (string-utf8 500),
    status: (string-ascii 20),
    revenue-split: uint,
    created-at: uint,
    accepted-at: (optional uint)
  }
)

;; Content Promotion
(define-map promotion-settings
  uint
  {
    content-id: uint,
    promotion-type: (string-ascii 20),
    budget: uint,
    spent: uint,
    impressions: uint,
    started-at: uint
  }
)

;; Creator Resources
(define-map creator-resources
  uint
  {
    resource-type: (string-ascii 50),
    title: (string-utf8 200),
    content-hash: (string-ascii 64),
    contributor: principal,
    created-at: uint,
    downloads: uint
  }
)

;; Read-only Functions

(define-read-only (get-creator-profile (creator principal))
  (ok (map-get? creator-profiles creator))
)

(define-read-only (get-content (content-id uint))
  (ok (map-get? content-registry content-id))
)

(define-read-only (get-support-info (supporter principal) (creator principal))
  (ok (map-get? creator-support { supporter: supporter, creator: creator }))
)

(define-read-only (get-campaign (campaign-id uint))
  (ok (map-get? funding-campaigns campaign-id))
)

(define-read-only (get-collaboration (collab-id uint))
  (ok (map-get? collaborations collab-id))
)

(define-read-only (get-current-content-nonce)
  (ok (var-get content-nonce))
)

(define-read-only (get-minimum-support)
  (ok (var-get minimum-support-amount))
)

;; Public Functions

;; Creator Profile Management
(define-public (register-creator (bio (string-utf8 500)))
  (let ((creator tx-sender))
    (asserts! (is-none (map-get? creator-profiles creator)) err-already-exists)
    (ok (map-set creator-profiles creator {
      bio: bio,
      content-count: u0,
      total-earnings: u0,
      supporters-count: u0,
      verified: false,
      joined-at: stacks-block-height
    }))
  )
)

(define-public (update-creator-bio (bio (string-utf8 500)))
  (let ((creator tx-sender))
    (match (map-get? creator-profiles creator)
      profile (ok (map-set creator-profiles creator
        (merge profile { bio: bio })
      ))
      err-not-found
    )
  )
)

;; Content Management
(define-public (publish-content 
  (content-hash (string-ascii 64))
  (title (string-utf8 200))
  (description (string-utf8 500))
)
  (let
    (
      (content-id (var-get content-nonce))
      (creator tx-sender)
      (profile (unwrap! (map-get? creator-profiles creator) err-not-found))
    )
    (map-set content-registry content-id {
      creator: creator,
      content-hash: content-hash,
      title: title,
      description: description,
      published-at: stacks-block-height,
      earnings: u0,
      views: u0,
      promoted: false
    })
    (map-set creator-profiles creator
      (merge profile { content-count: (+ (get content-count profile) u1) })
    )
    (var-set content-nonce (+ content-id u1))
    (ok content-id)
  )
)

(define-public (increment-content-views (content-id uint))
  (match (map-get? content-registry content-id)
    content (ok (map-set content-registry content-id
      (merge content { views: (+ (get views content) u1) })
    ))
    err-not-found
  )
)

;; Direct Support Functions
(define-public (support-creator (creator principal) (amount uint))
  (let
    (
      (supporter tx-sender)
      (creator-profile (unwrap! (map-get? creator-profiles creator) err-not-found))
      (existing-support (map-get? creator-support { supporter: supporter, creator: creator }))
    )
    (asserts! (>= amount (var-get minimum-support-amount)) err-invalid-amount)
    (try! (stx-transfer? amount supporter creator))
    
    (match existing-support
      support (map-set creator-support { supporter: supporter, creator: creator } {
        total-amount: (+ (get total-amount support) amount),
        last-support-at: stacks-block-height,
        support-count: (+ (get support-count support) u1)
      })
      (map-set creator-support { supporter: supporter, creator: creator } {
        total-amount: amount,
        last-support-at: stacks-block-height,
        support-count: u1
      })
    )
    
    (map-set creator-profiles creator
      (merge creator-profile {
        total-earnings: (+ (get total-earnings creator-profile) amount),
        supporters-count: (+ (get supporters-count creator-profile) u1)
      })
    )
    (ok true)
  )
)

;; Funding Campaign Functions
(define-public (create-campaign
  (title (string-utf8 200))
  (description (string-utf8 500))
  (goal-amount uint)
  (duration uint)
)
  (let
    (
      (campaign-id (var-get campaign-nonce))
      (creator tx-sender)
    )
    (asserts! (is-some (map-get? creator-profiles creator)) err-not-found)
    (asserts! (> goal-amount u0) err-invalid-amount)
    (map-set funding-campaigns campaign-id {
      creator: creator,
      title: title,
      description: description,
      goal-amount: goal-amount,
      current-amount: u0,
      backers-count: u0,
      created-at: stacks-block-height,
      ends-at: (+ stacks-block-height duration),
      completed: false
    })
    (var-set campaign-nonce (+ campaign-id u1))
    (ok campaign-id)
  )
)

(define-public (back-campaign (campaign-id uint) (amount uint))
  (let
    (
      (backer tx-sender)
      (campaign (unwrap! (map-get? funding-campaigns campaign-id) err-not-found))
    )
    (asserts! (>= amount (var-get minimum-support-amount)) err-invalid-amount)
    (asserts! (< stacks-block-height (get ends-at campaign)) err-campaign-ended)
    (asserts! (not (get completed campaign)) err-campaign-ended)
    
    (try! (stx-transfer? amount backer (get creator campaign)))
    
    (map-set campaign-backers { campaign-id: campaign-id, backer: backer } {
      amount: amount,
      backed-at: stacks-block-height
    })
    
    (map-set funding-campaigns campaign-id
      (merge campaign {
        current-amount: (+ (get current-amount campaign) amount),
        backers-count: (+ (get backers-count campaign) u1)
      })
    )
    (ok true)
  )
)

;; Collaboration Functions
(define-public (propose-collaboration
  (collaborator principal)
  (project-description (string-utf8 500))
  (revenue-split uint)
)
  (let
    (
      (collab-id (var-get collaboration-nonce))
      (initiator tx-sender)
    )
    (asserts! (is-some (map-get? creator-profiles initiator)) err-not-found)
    (asserts! (is-some (map-get? creator-profiles collaborator)) err-not-found)
    (asserts! (<= revenue-split u100) err-invalid-data)
    (map-set collaborations collab-id {
      initiator: initiator,
      collaborator: collaborator,
      project-description: project-description,
      status: "pending",
      revenue-split: revenue-split,
      created-at: stacks-block-height,
      accepted-at: none
    })
    (var-set collaboration-nonce (+ collab-id u1))
    (ok collab-id)
  )
)

(define-public (accept-collaboration (collab-id uint))
  (let
    (
      (collaborator tx-sender)
      (collab (unwrap! (map-get? collaborations collab-id) err-not-found))
    )
    (asserts! (is-eq collaborator (get collaborator collab)) err-unauthorized)
    (ok (map-set collaborations collab-id
      (merge collab {
        status: "accepted",
        accepted-at: (some stacks-block-height)
      })
    ))
  )
)

;; Content Promotion Functions
(define-public (promote-content (content-id uint) (promotion-type (string-ascii 20)) (budget uint))
  (let
    (
      (creator tx-sender)
      (content (unwrap! (map-get? content-registry content-id) err-not-found))
    )
    (asserts! (is-eq creator (get creator content)) err-unauthorized)
    (asserts! (> budget u0) err-invalid-amount)
    (map-set promotion-settings content-id {
      content-id: content-id,
      promotion-type: promotion-type,
      budget: budget,
      spent: u0,
      impressions: u0,
      started-at: stacks-block-height
    })
    (map-set content-registry content-id
      (merge content { promoted: true })
    )
    (ok true)
  )
)

;; title: creator-economy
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

