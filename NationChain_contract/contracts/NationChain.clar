
;; title: NationChain
;; version: 1.0.0
;; summary: A comprehensive voting system for national presidential and parliamentary elections
;; description: This smart contract manages voter registration, election creation, voting processes, 
;;              and result calculation for both presidential and parliamentary elections

;; traits
;;

;; token definitions
;;

;; constants
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_ELECTION_NOT_FOUND (err u101))
(define-constant ERR_ELECTION_NOT_ACTIVE (err u102))
(define-constant ERR_ALREADY_VOTED (err u103))
(define-constant ERR_VOTER_NOT_REGISTERED (err u104))
(define-constant ERR_CANDIDATE_NOT_FOUND (err u105))
(define-constant ERR_INVALID_ELECTION_TYPE (err u106))
(define-constant ERR_ELECTION_ENDED (err u107))
(define-constant ERR_ELECTION_NOT_ENDED (err u108))
(define-constant ERR_INVALID_INPUT (err u109))

;; Election types
(define-constant ELECTION_TYPE_PRESIDENTIAL u1)
(define-constant ELECTION_TYPE_PARLIAMENTARY u2)

;; Election status
(define-constant STATUS_REGISTRATION u1)
(define-constant STATUS_ACTIVE u2)
(define-constant STATUS_ENDED u3)

;; data vars
(define-data-var contract-owner principal tx-sender)
(define-data-var election-counter uint u0)

;; data maps
;; Elections mapping
(define-map elections
  { election-id: uint }
  {
    name: (string-ascii 100),
    election-type: uint,
    start-block: uint,
    end-block: uint,
    status: uint,
    created-by: principal,
    total-votes: uint
  }
)

;; Candidates mapping
(define-map candidates
  { election-id: uint, candidate-id: uint }
  {
    name: (string-ascii 100),
    party: (string-ascii 50),
    vote-count: uint,
    active: bool
  }
)

;; Voter registration mapping
(define-map registered-voters
  { voter: principal }
  {
    national-id: (string-ascii 50),
    registered-block: uint,
    is-active: bool
  }
)

;; Voting records mapping
(define-map voting-records
  { election-id: uint, voter: principal }
  {
    candidate-id: uint,
    vote-block: uint
  }
)

;; Election candidate counter
(define-map election-candidate-count
  { election-id: uint }
  { count: uint }
)

;; public functions

;; Contract administration
(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (var-set contract-owner new-owner)
    (ok true)
  )
)

;; Voter registration
(define-public (register-voter (national-id (string-ascii 50)))
  (let
    ((voter tx-sender))
    (asserts! (> (len national-id) u0) ERR_INVALID_INPUT)
    (map-set registered-voters
      { voter: voter }
      {
        national-id: national-id,
        registered-block: block-height,
        is-active: true
      }
    )
    (ok true)
  )
)

;; Deactivate voter (admin function)
(define-public (deactivate-voter (voter principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (match (map-get? registered-voters { voter: voter })
      voter-data
      (begin
        (map-set registered-voters
          { voter: voter }
          (merge voter-data { is-active: false })
        )
        (ok true)
      )
      ERR_VOTER_NOT_REGISTERED
    )
  )
)

;; Create new election
(define-public (create-election 
  (name (string-ascii 100))
  (election-type uint)
  (duration-blocks uint)
)
  (let
    ((election-id (+ (var-get election-counter) u1))
     (start-block (+ block-height u10)) ;; Start 10 blocks from now
     (end-block (+ block-height duration-blocks)))
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (asserts! (> (len name) u0) ERR_INVALID_INPUT)
    (asserts! (or (is-eq election-type ELECTION_TYPE_PRESIDENTIAL) 
                  (is-eq election-type ELECTION_TYPE_PARLIAMENTARY)) ERR_INVALID_ELECTION_TYPE)
    (asserts! (> duration-blocks u0) ERR_INVALID_INPUT)
    
    (map-set elections
      { election-id: election-id }
      {
        name: name,
        election-type: election-type,
        start-block: start-block,
        end-block: end-block,
        status: STATUS_REGISTRATION,
        created-by: tx-sender,
        total-votes: u0
      }
    )
    (map-set election-candidate-count
      { election-id: election-id }
      { count: u0 }
    )
    (var-set election-counter election-id)
    (ok election-id)
  )
)

;; Add candidate to election
(define-public (add-candidate 
  (election-id uint)
  (name (string-ascii 100))
  (party (string-ascii 50))
)
  (match (map-get? elections { election-id: election-id })
    election-data
    (let
      ((current-count (default-to u0 (get count (map-get? election-candidate-count { election-id: election-id }))))
       (candidate-id (+ current-count u1)))
      (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
      (asserts! (is-eq (get status election-data) STATUS_REGISTRATION) ERR_ELECTION_NOT_ACTIVE)
      (asserts! (> (len name) u0) ERR_INVALID_INPUT)
      
      (map-set candidates
        { election-id: election-id, candidate-id: candidate-id }
        {
          name: name,
          party: party,
          vote-count: u0,
          active: true
        }
      )
      (map-set election-candidate-count
        { election-id: election-id }
        { count: candidate-id }
      )
      (ok candidate-id)
    )
    ERR_ELECTION_NOT_FOUND
  )
)

;; Start election (change status from registration to active)
(define-public (start-election (election-id uint))
  (match (map-get? elections { election-id: election-id })
    election-data
    (begin
      (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
      (asserts! (is-eq (get status election-data) STATUS_REGISTRATION) ERR_ELECTION_NOT_ACTIVE)
      (asserts! (>= block-height (get start-block election-data)) ERR_INVALID_INPUT)
      
      (map-set elections
        { election-id: election-id }
        (merge election-data { status: STATUS_ACTIVE })
      )
      (ok true)
    )
    ERR_ELECTION_NOT_FOUND
  )
)

;; End election
(define-public (end-election (election-id uint))
  (match (map-get? elections { election-id: election-id })
    election-data
    (begin
      (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
      (asserts! (is-eq (get status election-data) STATUS_ACTIVE) ERR_ELECTION_NOT_ACTIVE)
      
      (map-set elections
        { election-id: election-id }
        (merge election-data { status: STATUS_ENDED })
      )
      (ok true)
    )
    ERR_ELECTION_NOT_FOUND
  )
)

;; Cast vote
(define-public (vote (election-id uint) (candidate-id uint))
  (let
    ((voter tx-sender))
    (match (map-get? elections { election-id: election-id })
      election-data
      (match (map-get? registered-voters { voter: voter })
        voter-data
        (match (map-get? candidates { election-id: election-id, candidate-id: candidate-id })
          candidate-data
          (begin
            ;; Validation checks
            (asserts! (get is-active voter-data) ERR_VOTER_NOT_REGISTERED)
            (asserts! (is-eq (get status election-data) STATUS_ACTIVE) ERR_ELECTION_NOT_ACTIVE)
            (asserts! (< block-height (get end-block election-data)) ERR_ELECTION_ENDED)
            (asserts! (get active candidate-data) ERR_CANDIDATE_NOT_FOUND)
            (asserts! (is-none (map-get? voting-records { election-id: election-id, voter: voter })) ERR_ALREADY_VOTED)
            
            ;; Record the vote
            (map-set voting-records
              { election-id: election-id, voter: voter }
              {
                candidate-id: candidate-id,
                vote-block: block-height
              }
            )
            
            ;; Update candidate vote count
            (map-set candidates
              { election-id: election-id, candidate-id: candidate-id }
              (merge candidate-data { vote-count: (+ (get vote-count candidate-data) u1) })
            )
            
            ;; Update total votes for election
            (map-set elections
              { election-id: election-id }
              (merge election-data { total-votes: (+ (get total-votes election-data) u1) })
            )
            
            (ok true)
          )
          ERR_CANDIDATE_NOT_FOUND
        )
        ERR_VOTER_NOT_REGISTERED
      )
      ERR_ELECTION_NOT_FOUND
    )
  )
)

;; read only functions

;; Get election details
(define-read-only (get-election (election-id uint))
  (map-get? elections { election-id: election-id })
)

;; Get candidate details
(define-read-only (get-candidate (election-id uint) (candidate-id uint))
  (map-get? candidates { election-id: election-id, candidate-id: candidate-id })
)

;; Get voter registration status
(define-read-only (get-voter-registration (voter principal))
  (map-get? registered-voters { voter: voter })
)

;; Check if voter has voted in specific election
(define-read-only (has-voted (election-id uint) (voter principal))
  (is-some (map-get? voting-records { election-id: election-id, voter: voter }))
)

;; Get voting record for voter in specific election
(define-read-only (get-voting-record (election-id uint) (voter principal))
  (map-get? voting-records { election-id: election-id, voter: voter })
)

;; Get total number of candidates in election
(define-read-only (get-candidate-count (election-id uint))
  (default-to u0 (get count (map-get? election-candidate-count { election-id: election-id })))
)

;; Get current election counter
(define-read-only (get-election-counter)
  (var-get election-counter)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

;; Check if election is active
(define-read-only (is-election-active (election-id uint))
  (match (map-get? elections { election-id: election-id })
    election-data
    (and 
      (is-eq (get status election-data) STATUS_ACTIVE)
      (< block-height (get end-block election-data))
    )
    false
  )
)

;; Get election results (only after election ends)
(define-read-only (get-election-results (election-id uint))
  (match (map-get? elections { election-id: election-id })
    election-data
    (if (is-eq (get status election-data) STATUS_ENDED)
      (some {
        election-id: election-id,
        total-votes: (get total-votes election-data),
        election-type: (get election-type election-data),
        name: (get name election-data)
      })
      none
    )
    none
  )
)

;; private functions

;; Helper function to check if election exists and is in correct status
(define-private (is-valid-election-status (election-id uint) (required-status uint))
  (match (map-get? elections { election-id: election-id })
    election-data
    (is-eq (get status election-data) required-status)
    false
  )
)
