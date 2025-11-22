# SkillVault

A Bitcoin-native competency and validation platform built on Stacks blockchain.

## Overview

SkillVault is a decentralized skill validation system for managing learner profiles, tracking competency development, and issuing certifications on-chain. The platform enables transparent recognition of skills and immutable credential records backed by Bitcoin's security.

## Features

- **Learner Enrollment**: Register new participants with initial expertise levels
- **Skill Management**: Training directors can add skills with certification points and mastery thresholds
- **Validation Tracking**: Learners can practice and validate skills with verified records on-chain
- **Certification Distribution**: Automatic issuance of certifications upon skill validation
- **Expertise System**: Dynamic leveling based on accumulated mastery points
- **Transparent Analytics**: Read-only functions for querying learner records, skill requirements, and platform statistics

## Contract Functions

### Public Functions

#### `enroll-learner`
Initializes a new learner profile with default values.

**Returns:** `(ok true)` or error code

#### `add-skill (competency, certification-points, mastery-threshold)`
Creates a new skill (training director only).

**Parameters:**
- `competency`: Skill competency description (max 50 characters)
- `certification-points`: Certification value for validation
- `mastery-threshold`: Difficulty/mastery metric

**Returns:** New skill ID or error code

#### `practice-skill (skill-id)`
Starts validation tracking for a specific skill.

**Parameters:**
- `skill-id`: ID of the skill to practice

**Returns:** `(ok true)` or error code

#### `validate-skill (skill-id, demonstration-score)`
Completes a skill validation and issues certification.

**Parameters:**
- `skill-id`: ID of the validated skill
- `demonstration-score`: Demonstration quality metric

**Returns:** `{ cert-points, new-expertise }` or error code

#### `export-certifications`
Claims all accumulated certifications from validated skills.

**Returns:** `{ exported-certifications, remaining-certifications }` or error code

### Read-Only Functions

#### `get-learner-record (learner)`
Retrieves complete profile data for a learner.

#### `get-skill-requirements (skill-id)`
Returns details about a specific skill.

#### `get-learner-skill-assessment (learner, skill-id)`
Fetches validation and certification status for a learner's skill.

#### `get-total-certifications-issued`
Returns total certifications distributed across the platform.

## Data Structures

### Learner Profile
```clarity
{
  expertise-level: uint,
  mastery-points: uint,
  certifications-held: uint,
  skills-validated: uint,
  last-assessment: uint
}
```

### Skill
```clarity
{
  competency: (string-ascii 50),
  certification-points: uint,
  mastery-threshold: uint,
  is-offered: bool
}
```

### Skill Assessment
```clarity
{
  proficiency-level: uint,
  certification-received: bool,
  assessment-block: uint
}
```

## Error Codes

- `u401` - Unauthorized (not training director)
- `u402` - Insufficient mastery
- `u403` - Invalid skill ID
- `u404` - Certification already issued
- `u405` - Skill unavailable/not offered
- `u406` - Learner already enrolled
- `u407` - Learner not enrolled
- `u408` - Skill not practiced

## Deployment

Deploy using Clarinet or Stacks CLI:

```bash
clarinet contract deploy skillvault
```

## Use Cases

- **Professional Development**: Track employee skill acquisition with blockchain certifications
- **Technical Training**: Validate technical competencies with immutable proof
- **Apprenticeship Programs**: Document skill progression throughout training periods
- **Continuing Education**: Issue verifiable certificates for ongoing learning
- **Vocational Training**: Certify trade skills with portable credentials
- **Micro-credentials**: Award granular skill badges for specific competencies

## Benefits

- **Immutable Records**: All skill validations permanently secured by Bitcoin
- **Verifiable Credentials**: Instant on-chain verification of competencies
- **Portable Certifications**: Learners own their credentials across platforms
- **Transparent System**: Complete audit trail prevents fraudulent claims
- **Decentralized**: No central authority controlling skill validation

## Certification Economics

The platform uses a flexible certification system where:
- Each skill has a customizable certification point value
- Learners accumulate certifications across multiple skills
- Certification points can represent credential tiers or specializations
- Expertise levels provide comprehensive proficiency indicators
- Directors adjust thresholds based on industry standards

## Skill Pathways

Create structured learning paths by:
- Grouping related skills into categories
- Defining prerequisite skill relationships
- Building progressive competency frameworks
- Mapping skills to job roles and career tracks

## Assessment Integration

Integrate with assessment platforms for:
- Automated skill demonstrations
- Peer review validation systems
- Expert evaluator networks
- Practical project evaluations
- Continuous competency monitoring

## Governance

The director role can be transitioned to decentralized governance for:
- Community-driven skill definition
- Industry standard alignment
- Peer validation of assessments
- Democratic certification criteria

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.
