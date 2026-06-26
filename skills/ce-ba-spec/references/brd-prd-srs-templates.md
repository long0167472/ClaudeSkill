# BRD / PRD / SRS Templates (self-contained)

Output to `docs/ba-specs/<topic>-<brd|prd|srs>.md`. Pick the document type that fits the audience: BRD (business/stakeholder), PRD (product), SRS (engineering). Don't produce all three for the same scope — choose one.

## BRD — Business Requirements Document
```markdown
# BRD: <topic>
## Business Objective
## Background / Problem
## Stakeholders
## Business Requirements (BR-ids)
## Success Metrics
## Constraints & Assumptions
## Out of Scope
## Risks
```

## PRD — Product Requirements Document
```markdown
# PRD: <topic>
## Summary
## Problem & Users
## Goals / Non-goals
## Requirements (functional + non-functional, R-ids)
## User Flows  (link to use cases / diagrams)
## Acceptance Criteria
## Dependencies
## Open Questions
```

## SRS — Software Requirements Specification
```markdown
# SRS: <topic>
## Scope
## Functional Requirements (FR-ids)
## Non-functional Requirements (performance, security, PII/compliance)
## External Interfaces  (APIs, screens, data)
## Data Requirements  (link to ERD)
## Constraints
## Traceability (requirement → use case → test)
```

## Shared rules
- Every requirement gets a stable ID (BR/R/FR-n) for traceability into `ce-ba-work` (stories) and QC (tests).
- Name region/user-type variants; mark PII/compliance requirements.
- Close with Assumptions, Open Questions, Risks, and a quality checklist (IDs assigned, variants named, acceptance criteria testable).
```
