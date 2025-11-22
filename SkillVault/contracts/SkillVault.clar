;; SkillVault - A Bitcoin-native competency and validation platform on Stacks
;; This contract manages learner profiles, skill tracking, and certification distribution

(define-constant TRAINING-DIRECTOR tx-sender)
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-INSUFFICIENT-MASTERY (err u402))
(define-constant ERR-INVALID-SKILL (err u403))
(define-constant ERR-CERTIFICATION-ISSUED (err u404))
(define-constant ERR-SKILL-UNAVAILABLE (err u405))

;; Data structures
(define-map learners
  { learner: principal }
  {
    expertise-level: uint,
    mastery-points: uint,
    certifications-held: uint,
    skills-validated: uint,
    last-assessment: uint
  }
)

(define-map skills
  { skill-id: uint }
  {
    competency: (string-ascii 50),
    certification-points: uint,
    mastery-threshold: uint,
    is-offered: bool
  }
)

(define-map learner-skill-assessments
  { learner: principal, skill-id: uint }
  {
    proficiency-level: uint,
    certification-received: bool,
    assessment-block: uint
  }
)

(define-data-var skill-catalog uint u0)
(define-data-var total-certifications-issued uint u0)

;; Initialize a new learner
(define-public (enroll-learner)
  (let ((learner-exists (map-get? learners { learner: tx-sender })))
    (if (is-some learner-exists)
      (err u406) ;; Learner already enrolled
      (ok (map-set learners
        { learner: tx-sender }
        {
          expertise-level: u1,
          mastery-points: u0,
          certifications-held: u0,
          skills-validated: u0,
          last-assessment: u0
        }
      ))
    )
  )
)

;; Create a new skill (director only)
(define-public (add-skill (competency (string-ascii 50)) (certification-points uint) (mastery-threshold uint))
  (if (is-eq tx-sender TRAINING-DIRECTOR)
    (let ((new-skill-id (var-get skill-catalog)))
      (map-set skills
        { skill-id: new-skill-id }
        {
          competency: competency,
          certification-points: certification-points,
          mastery-threshold: mastery-threshold,
          is-offered: true
        }
      )
      (var-set skill-catalog (+ new-skill-id u1))
      (ok new-skill-id)
    )
    ERR-UNAUTHORIZED
  )
)

;; Start working toward skill
(define-public (practice-skill (skill-id uint))
  (let ((skill-requirements (map-get? skills { skill-id: skill-id })))
    (if (is-none skill-requirements)
      ERR-INVALID-SKILL
      (if (not (get is-offered (unwrap! skill-requirements ERR-INVALID-SKILL)))
        ERR-SKILL-UNAVAILABLE
        (ok (map-set learner-skill-assessments
          { learner: tx-sender, skill-id: skill-id }
          {
            proficiency-level: u0,
            certification-received: false,
            assessment-block: u0
          }
        ))
      )
    )
  )
)

;; Complete skill and earn certification
(define-public (validate-skill (skill-id uint) (demonstration-score uint))
  (let (
    (skill-requirements (map-get? skills { skill-id: skill-id }))
    (learner-record (map-get? learners { learner: tx-sender }))
    (skill-assessment (map-get? learner-skill-assessments { learner: tx-sender, skill-id: skill-id }))
  )
    (if (is-none skill-requirements)
      ERR-INVALID-SKILL
      (if (is-none learner-record)
        (err u407) ;; Learner not enrolled
        (if (is-none skill-assessment)
          (err u408) ;; Skill not practiced
          (if (get certification-received (unwrap! skill-assessment ERR-SKILL-UNAVAILABLE))
            ERR-CERTIFICATION-ISSUED
            (let (
              (cert-points (get certification-points (unwrap! skill-requirements ERR-INVALID-SKILL)))
              (current-learner (unwrap! learner-record (err u407)))
              (new-mastery (+ (get mastery-points current-learner) u35))
              (new-certs (+ (get certifications-held current-learner) cert-points))
              (new-expertise (/ new-mastery u100))
            )
              (map-set learner-skill-assessments
                { learner: tx-sender, skill-id: skill-id }
                {
                  proficiency-level: u100,
                  certification-received: true,
                  assessment-block: u1
                }
              )
              (map-set learners
                { learner: tx-sender }
                {
                  expertise-level: (if (> new-expertise (get expertise-level current-learner)) new-expertise (get expertise-level current-learner)),
                  mastery-points: new-mastery,
                  certifications-held: new-certs,
                  skills-validated: (+ (get skills-validated current-learner) u1),
                  last-assessment: u0
                }
              )
              (var-set total-certifications-issued (+ (var-get total-certifications-issued) cert-points))
              (ok { cert-points: cert-points, new-expertise: new-expertise })
            )
          )
        )
      )
    )
  )
)

;; Claim accumulated certifications
(define-public (export-certifications)
  (let ((learner-record (map-get? learners { learner: tx-sender })))
    (if (is-none learner-record)
      (err u407)
      (let ((portable-certs (get certifications-held (unwrap! learner-record (err u407)))))
        (if (> portable-certs u0)
          (ok {
            exported-certifications: portable-certs,
            remaining-certifications: u0
          })
          (err u402)
        )
      )
    )
  )
)

;; Read-only functions
(define-read-only (get-learner-record (learner principal))
  (map-get? learners { learner: learner })
)

(define-read-only (get-skill-requirements (skill-id uint))
  (map-get? skills { skill-id: skill-id })
)

(define-read-only (get-learner-skill-assessment (learner principal) (skill-id uint))
  (map-get? learner-skill-assessments { learner: learner, skill-id: skill-id })
)

(define-read-only (get-total-certifications-issued)
  (var-get total-certifications-issued)
)