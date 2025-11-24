;; Escape Room Coordinator Smart Contract
;; Manages game sessions, team progress monitoring, hint delivery, and completion rate tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-session-ended (err u105))
(define-constant err-session-not-started (err u106))
(define-constant err-invalid-team-size (err u107))
(define-constant err-not-game-master (err u108))

;; Data Variables
(define-data-var session-id-nonce uint u0)
(define-data-var hint-id-nonce uint u0)
(define-data-var scenario-id-nonce uint u0)

;; Data Maps

;; Game session tracking
(define-map sessions
  { session-id: uint }
  {
    team-name: (string-ascii 50),
    team-size: uint,
    scenario-id: uint,
    game-master: principal,
    start-time: uint,
    end-time: (optional uint),
    status: (string-ascii 20),
    puzzles-completed: uint,
    total-puzzles: uint,
    hints-used: uint,
    completion-time: (optional uint),
    booking-block: uint
  }
)

;; Scenario/room definitions
(define-map scenarios
  { scenario-id: uint }
  {
    name: (string-ascii 100),
    difficulty-level: uint,
    total-puzzles: uint,
    time-limit: uint,
    total-sessions: uint,
    completed-sessions: uint,
    average-completion-time: uint,
    average-hints-used: uint,
    created-by: principal,
    active: bool
  }
)

;; Hint delivery tracking
(define-map hints
  { hint-id: uint }
  {
    session-id: uint,
    hint-number: uint,
    delivery-time: uint,
    time-elapsed: uint,
    hint-text: (string-ascii 200),
    requested: bool,
    delivered-by: principal
  }
)

;; Puzzle completion tracking
(define-map puzzle-completions
  { session-id: uint, puzzle-number: uint }
  {
    completion-time: uint,
    time-elapsed: uint,
    attempts: uint
  }
)

;; Team performance history
(define-map team-history
  { team-name: (string-ascii 50), session-index: uint }
  {
    session-id: uint,
    scenario-id: uint,
    completed: bool,
    completion-time: (optional uint),
    hints-used: uint,
    session-date: uint
  }
)

;; Team session counter
(define-map team-session-count
  { team-name: (string-ascii 50) }
  { count: uint }
)

;; Authorized game masters
(define-map game-masters
  { game-master: principal }
  {
    name: (string-ascii 50),
    authorized: bool,
    sessions-managed: uint
  }
)

;; Scenario leaderboard entries
(define-map leaderboard
  { scenario-id: uint, rank: uint }
  {
    team-name: (string-ascii 50),
    completion-time: uint,
    hints-used: uint,
    session-date: uint
  }
)

;; Read-only functions

(define-read-only (get-session-details (session-id uint))
  (map-get? sessions { session-id: session-id })
)

(define-read-only (get-scenario-details (scenario-id uint))
  (map-get? scenarios { scenario-id: scenario-id })
)

(define-read-only (get-hint-details (hint-id uint))
  (map-get? hints { hint-id: hint-id })
)

(define-read-only (get-puzzle-completion (session-id uint) (puzzle-number uint))
  (map-get? puzzle-completions { session-id: session-id, puzzle-number: puzzle-number })
)

(define-read-only (get-team-session-count (team-name (string-ascii 50)))
  (default-to { count: u0 } (map-get? team-session-count { team-name: team-name }))
)

(define-read-only (get-team-history (team-name (string-ascii 50)) (session-index uint))
  (map-get? team-history { team-name: team-name, session-index: session-index })
)

(define-read-only (is-authorized-game-master (game-master principal))
  (match (map-get? game-masters { game-master: game-master })
    gm-info (get authorized gm-info)
    false
  )
)

(define-read-only (get-game-master-info (game-master principal))
  (map-get? game-masters { game-master: game-master })
)

(define-read-only (get-leaderboard-entry (scenario-id uint) (rank uint))
  (map-get? leaderboard { scenario-id: scenario-id, rank: rank })
)

(define-read-only (get-current-session-id)
  (var-get session-id-nonce)
)

(define-read-only (get-current-scenario-id)
  (var-get scenario-id-nonce)
)

;; Public functions

;; Create a new escape room scenario
(define-public (create-scenario
    (name (string-ascii 100))
    (difficulty-level uint)
    (total-puzzles uint)
    (time-limit uint))
  (let
    (
      (new-scenario-id (+ (var-get scenario-id-nonce) u1))
    )
    (asserts! (and (>= difficulty-level u1) (<= difficulty-level u10)) err-invalid-status)
    (asserts! (> total-puzzles u0) err-invalid-status)
    (asserts! (> time-limit u0) err-invalid-status)
    
    (map-set scenarios
      { scenario-id: new-scenario-id }
      {
        name: name,
        difficulty-level: difficulty-level,
        total-puzzles: total-puzzles,
        time-limit: time-limit,
        total-sessions: u0,
        completed-sessions: u0,
        average-completion-time: u0,
        average-hints-used: u0,
        created-by: tx-sender,
        active: true
      }
    )
    
    (var-set scenario-id-nonce new-scenario-id)
    (ok new-scenario-id)
  )
)

;; Schedule a new game session
(define-public (schedule-session
    (team-name (string-ascii 50))
    (team-size uint)
    (scenario-id uint))
  (let
    (
      (scenario (unwrap! (map-get? scenarios { scenario-id: scenario-id }) err-not-found))
      (new-session-id (+ (var-get session-id-nonce) u1))
      (gm-info (unwrap! (map-get? game-masters { game-master: tx-sender }) err-not-game-master))
    )
    (asserts! (get authorized gm-info) err-unauthorized)
    (asserts! (get active scenario) err-invalid-status)
    (asserts! (and (>= team-size u2) (<= team-size u10)) err-invalid-team-size)
    
    (map-set sessions
      { session-id: new-session-id }
      {
        team-name: team-name,
        team-size: team-size,
        scenario-id: scenario-id,
        game-master: tx-sender,
        start-time: block-height,
        end-time: none,
        status: "scheduled",
        puzzles-completed: u0,
        total-puzzles: (get total-puzzles scenario),
        hints-used: u0,
        completion-time: none,
        booking-block: block-height
      }
    )
    
    (map-set game-masters
      { game-master: tx-sender }
      (merge gm-info {
        sessions-managed: (+ (get sessions-managed gm-info) u1)
      })
    )
    
    (var-set session-id-nonce new-session-id)
    (ok new-session-id)
  )
)

;; Start a scheduled game session
(define-public (start-session (session-id uint))
  (let
    (
      (session (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
    )
    (asserts! (is-eq (get game-master session) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status session) "scheduled") err-invalid-status)
    
    (map-set sessions
      { session-id: session-id }
      (merge session {
        status: "in-progress",
        start-time: block-height
      })
    )
    
    (ok true)
  )
)

;; Record puzzle completion
(define-public (record-puzzle-completion
    (session-id uint)
    (puzzle-number uint)
    (attempts uint))
  (let
    (
      (session (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
      (time-elapsed (- block-height (get start-time session)))
    )
    (asserts! (is-eq (get game-master session) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status session) "in-progress") err-session-ended)
    (asserts! (<= puzzle-number (get total-puzzles session)) err-invalid-status)
    
    (map-set puzzle-completions
      { session-id: session-id, puzzle-number: puzzle-number }
      {
        completion-time: block-height,
        time-elapsed: time-elapsed,
        attempts: attempts
      }
    )
    
    (map-set sessions
      { session-id: session-id }
      (merge session {
        puzzles-completed: (+ (get puzzles-completed session) u1)
      })
    )
    
    (ok true)
  )
)

;; Deliver a hint to the team
(define-public (deliver-hint
    (session-id uint)
    (hint-text (string-ascii 200))
    (requested bool))
  (let
    (
      (session (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
      (new-hint-id (+ (var-get hint-id-nonce) u1))
      (time-elapsed (- block-height (get start-time session)))
      (current-hints (get hints-used session))
    )
    (asserts! (is-eq (get game-master session) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status session) "in-progress") err-session-ended)
    
    (map-set hints
      { hint-id: new-hint-id }
      {
        session-id: session-id,
        hint-number: (+ current-hints u1),
        delivery-time: block-height,
        time-elapsed: time-elapsed,
        hint-text: hint-text,
        requested: requested,
        delivered-by: tx-sender
      }
    )
    
    (map-set sessions
      { session-id: session-id }
      (merge session {
        hints-used: (+ current-hints u1)
      })
    )
    
    (var-set hint-id-nonce new-hint-id)
    (ok new-hint-id)
  )
)

;; Complete a game session
(define-public (complete-session (session-id uint) (completed bool))
  (let
    (
      (session (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
      (scenario (unwrap! (map-get? scenarios { scenario-id: (get scenario-id session) }) err-not-found))
      (completion-time (- block-height (get start-time session)))
      (team-count (get count (get-team-session-count (get team-name session))))
      (new-team-index (+ team-count u1))
    )
    (asserts! (is-eq (get game-master session) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status session) "in-progress") err-invalid-status)
    
    ;; Update session
    (map-set sessions
      { session-id: session-id }
      (merge session {
        status: (if completed "completed" "failed"),
        end-time: (some block-height),
        completion-time: (some completion-time)
      })
    )
    
    ;; Update scenario statistics
    (map-set scenarios
      { scenario-id: (get scenario-id session) }
      (merge scenario {
        total-sessions: (+ (get total-sessions scenario) u1),
        completed-sessions: (if completed 
          (+ (get completed-sessions scenario) u1)
          (get completed-sessions scenario)),
        average-completion-time: (if completed
          (/ (+ (* (get average-completion-time scenario) (get completed-sessions scenario)) completion-time)
             (+ (get completed-sessions scenario) u1))
          (get average-completion-time scenario)),
        average-hints-used: (/ (+ (* (get average-hints-used scenario) (get total-sessions scenario)) (get hints-used session))
                                (+ (get total-sessions scenario) u1))
      })
    )
    
    ;; Record team history
    (map-set team-history
      { team-name: (get team-name session), session-index: new-team-index }
      {
        session-id: session-id,
        scenario-id: (get scenario-id session),
        completed: completed,
        completion-time: (some completion-time),
        hints-used: (get hints-used session),
        session-date: block-height
      }
    )
    
    ;; Update team session count
    (map-set team-session-count
      { team-name: (get team-name session) }
      { count: new-team-index }
    )
    
    (ok true)
  )
)

;; Abandon/cancel a session
(define-public (abandon-session (session-id uint))
  (let
    (
      (session (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
    )
    (asserts! (is-eq (get game-master session) tx-sender) err-unauthorized)
    (asserts! (or (is-eq (get status session) "scheduled") (is-eq (get status session) "in-progress")) err-invalid-status)
    
    (map-set sessions
      { session-id: session-id }
      (merge session {
        status: "abandoned",
        end-time: (some block-height)
      })
    )
    
    (ok true)
  )
)

;; Update scenario difficulty based on completion rates
(define-public (adjust-scenario-difficulty (scenario-id uint) (new-difficulty uint))
  (let
    (
      (scenario (unwrap! (map-get? scenarios { scenario-id: scenario-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= new-difficulty u1) (<= new-difficulty u10)) err-invalid-status)
    
    (map-set scenarios
      { scenario-id: scenario-id }
      (merge scenario {
        difficulty-level: new-difficulty
      })
    )
    
    (ok true)
  )
)

;; Update leaderboard entry
(define-public (update-leaderboard
    (scenario-id uint)
    (rank uint)
    (team-name (string-ascii 50))
    (completion-time uint)
    (hints-used uint))
  (begin
    (asserts! (is-authorized-game-master tx-sender) err-not-game-master)
    (asserts! (and (>= rank u1) (<= rank u10)) err-invalid-status)
    
    (map-set leaderboard
      { scenario-id: scenario-id, rank: rank }
      {
        team-name: team-name,
        completion-time: completion-time,
        hints-used: hints-used,
        session-date: block-height
      }
    )
    
    (ok true)
  )
)

;; Deactivate a scenario
(define-public (deactivate-scenario (scenario-id uint))
  (let
    (
      (scenario (unwrap! (map-get? scenarios { scenario-id: scenario-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set scenarios
      { scenario-id: scenario-id }
      (merge scenario { active: false })
    )
    
    (ok true)
  )
)

;; Admin functions

;; Authorize a game master
(define-public (authorize-game-master (game-master principal) (name (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set game-masters
      { game-master: game-master }
      {
        name: name,
        authorized: true,
        sessions-managed: u0
      }
    )
    
    (ok true)
  )
)

;; Revoke game master authorization
(define-public (revoke-game-master (game-master principal))
  (let
    (
      (gm-info (unwrap! (map-get? game-masters { game-master: game-master }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set game-masters
      { game-master: game-master }
      (merge gm-info { authorized: false })
    )
    
    (ok true)
  )
)


;; title: escape-room-coordinator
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

