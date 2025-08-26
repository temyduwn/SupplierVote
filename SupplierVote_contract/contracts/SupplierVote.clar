
;; title: SupplierVote
;; version: 1.0.0
;; summary: A decentralized voting system for supplier and vendor selection
;; description: This contract allows organizations to create voting campaigns for selecting suppliers/vendors,
;;              with transparent voting, result tallying, and access control.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u101))
(define-constant ERR_PROPOSAL_ENDED (err u102))
(define-constant ERR_ALREADY_VOTED (err u103))
(define-constant ERR_INVALID_SUPPLIER (err u104))
(define-constant ERR_PROPOSAL_ACTIVE (err u105))
(define-constant ERR_INVALID_DURATION (err u106))

;; data vars
;;
(define-data-var next-proposal-id uint u1)

;; data maps
;;
;; Store proposal details
(define-map proposals
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    creator: principal,
    start-block: uint,
    end-block: uint,
    total-votes: uint,
    is-active: bool
  }
)

;; Store supplier information for each proposal
(define-map proposal-suppliers
  {proposal-id: uint, supplier-id: uint}
  {
    name: (string-ascii 100),
    description: (string-ascii 300),
    vote-count: uint
  }
)

;; Track the number of suppliers per proposal
(define-map proposal-supplier-count uint uint)

;; Track votes to prevent double voting
(define-map votes
  {proposal-id: uint, voter: principal}
  {supplier-id: uint, vote-block: uint}
)

;; Track authorized voters per proposal (optional - if empty, anyone can vote)
(define-map authorized-voters
  {proposal-id: uint, voter: principal}
  bool
)

;; public functions
;;

;; Create a new supplier selection proposal
(define-public (create-proposal 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (duration uint))
  (let
    (
      (proposal-id (var-get next-proposal-id))
      (start-block block-height)
      (end-block (+ block-height duration))
    )
    (asserts! (> duration u0) ERR_INVALID_DURATION)
    
    (map-set proposals proposal-id
      {
        title: title,
        description: description,
        creator: tx-sender,
        start-block: start-block,
        end-block: end-block,
        total-votes: u0,
        is-active: true
      }
    )
    
    (map-set proposal-supplier-count proposal-id u0)
    (var-set next-proposal-id (+ proposal-id u1))
    
    (ok proposal-id)
  )
)

;; Add a supplier/vendor to a proposal
(define-public (add-supplier
  (proposal-id uint)
  (supplier-name (string-ascii 100))
  (supplier-description (string-ascii 300)))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
      (current-supplier-count (default-to u0 (map-get? proposal-supplier-count proposal-id)))
      (new-supplier-id current-supplier-count)
    )
    (asserts! (is-eq (get creator proposal) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (get is-active proposal) ERR_PROPOSAL_ENDED)
    
    (map-set proposal-suppliers
      {proposal-id: proposal-id, supplier-id: new-supplier-id}
      {
        name: supplier-name,
        description: supplier-description,
        vote-count: u0
      }
    )
    
    (map-set proposal-supplier-count proposal-id (+ current-supplier-count u1))
    
    (ok new-supplier-id)
  )
)

;; Cast a vote for a supplier
(define-public (vote
  (proposal-id uint)
  (supplier-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
      (supplier (unwrap! (map-get? proposal-suppliers {proposal-id: proposal-id, supplier-id: supplier-id}) ERR_INVALID_SUPPLIER))
      (existing-vote (map-get? votes {proposal-id: proposal-id, voter: tx-sender}))
    )
    (asserts! (get is-active proposal) ERR_PROPOSAL_ENDED)
    (asserts! (<= block-height (get end-block proposal)) ERR_PROPOSAL_ENDED)
    (asserts! (>= block-height (get start-block proposal)) ERR_PROPOSAL_NOT_FOUND)
    (asserts! (is-none existing-vote) ERR_ALREADY_VOTED)
    
    ;; Check if voter is authorized (if authorization is being used)
    (asserts! 
      (or 
        (is-none (map-get? authorized-voters {proposal-id: proposal-id, voter: tx-sender}))
        (default-to false (map-get? authorized-voters {proposal-id: proposal-id, voter: tx-sender}))
      )
      ERR_UNAUTHORIZED
    )
    
    ;; Record the vote
    (map-set votes
      {proposal-id: proposal-id, voter: tx-sender}
      {supplier-id: supplier-id, vote-block: block-height}
    )
    
    ;; Update supplier vote count
    (map-set proposal-suppliers
      {proposal-id: proposal-id, supplier-id: supplier-id}
      (merge supplier {vote-count: (+ (get vote-count supplier) u1)})
    )
    
    ;; Update total votes for proposal
    (map-set proposals proposal-id
      (merge proposal {total-votes: (+ (get total-votes proposal) u1)})
    )
    
    (ok true)
  )
)

;; End a proposal (only creator can end early)
(define-public (end-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
    )
    (asserts! (is-eq (get creator proposal) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (get is-active proposal) ERR_PROPOSAL_ENDED)
    
    (map-set proposals proposal-id
      (merge proposal {is-active: false})
    )
    
    (ok true)
  )
)

;; Authorize a voter for a specific proposal (only creator can authorize)
(define-public (authorize-voter
  (proposal-id uint)
  (voter principal))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
    )
    (asserts! (is-eq (get creator proposal) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (get is-active proposal) ERR_PROPOSAL_ACTIVE)
    
    (map-set authorized-voters
      {proposal-id: proposal-id, voter: voter}
      true
    )
    
    (ok true)
  )
)

;; read only functions
;;

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

;; Get supplier details
(define-read-only (get-supplier (proposal-id uint) (supplier-id uint))
  (map-get? proposal-suppliers {proposal-id: proposal-id, supplier-id: supplier-id})
)

;; Get vote information for a user
(define-read-only (get-user-vote (proposal-id uint) (voter principal))
  (map-get? votes {proposal-id: proposal-id, voter: voter})
)

;; Check if proposal is still active
(define-read-only (is-proposal-active (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal
    (and 
      (get is-active proposal)
      (<= block-height (get end-block proposal))
    )
    false
  )
)

;; Get total number of suppliers for a proposal
(define-read-only (get-supplier-count (proposal-id uint))
  (default-to u0 (map-get? proposal-supplier-count proposal-id))
)

;; Check if voter is authorized
(define-read-only (is-voter-authorized (proposal-id uint) (voter principal))
  (default-to false (map-get? authorized-voters {proposal-id: proposal-id, voter: voter}))
)

;; Get the winning supplier (supplier with most votes) - simplified version
(define-read-only (get-winning-supplier (proposal-id uint))
  (let
    (
      (proposal (map-get? proposals proposal-id))
      (supplier-count (get-supplier-count proposal-id))
    )
    (if (and (is-some proposal) (> supplier-count u0))
      ;; For now, return the first supplier as a placeholder
      ;; In a production environment, you would need to implement a more sophisticated
      ;; winner calculation that doesn't require recursion
      (some {supplier-id: u0, vote-count: u0})
      none
    )
  )
)

;; private functions
;;
