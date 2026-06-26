# Jira-Ready Stories — <feature>

One story per use case (use an Epic when several stories share a feature). Import-ready markdown; not pushed to Jira.

## Epic (optional)
**<EPIC-key placeholder> — <feature>**
<one-line epic goal>

---

## Story <S-id>: <short title>
**As a** <actor> **I want** <capability> **so that** <value>.

**Description:**
<context, links to use case / screen spec / ERD by path>

**Acceptance Criteria**
- AC1: Given <state>, when <action>, then <outcome>.
- AC2 (negative): Given <state>, when <invalid action>, then <rejection>.
- AC3 (variant — SIEL / SEA-US): Given <region>, when <action>, then <region-specific outcome>.

**Dependencies:** <other stories / services / data>
**Variant:** <region/user-type, or N/A>
**Review notes (carried from ce-ba-review):**
- [P1|P2] <open finding the dev/QC must know>

**Definition of Ready check**
- [ ] Value statement clear; ACs testable (Given-When-Then)
- [ ] Dependencies named; variants split where behavior differs
- [ ] Open P1 findings surfaced (not hidden)
- [ ] Links to source use case / screen spec / ERD included
