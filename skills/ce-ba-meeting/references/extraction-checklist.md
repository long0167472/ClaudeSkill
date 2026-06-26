# Meeting Extraction Checklist (self-contained)

Walk every category. For each, pull concrete items from the input; if a category is empty, say "none surfaced" rather than omitting it.

## 1. Decisions
- What was decided? (one line each)
- Who decided / who owns it?
- Rationale, if stated.
- Reversible or locked? Any date/deadline attached?

## 2. Stakeholders & positions
- Who was present / referenced?
- Role and what they care about.
- Any disagreement or unresolved position worth carrying forward.

## 3. Constraints
- Business constraints (rules, policy, region, compliance/PII).
- Technical constraints (system, integration, deadline).
- Budget / resource / timeline limits.

## 4. Open questions
- Anything raised but not resolved.
- Owner to chase + by when, if stated.
- Tag the question's blocking severity (blocks analysis vs nice-to-know).

## 5. Business objects & terms
- Entities/objects mentioned (order, return, refund, customer…).
- Actors/roles in the domain.
- New/ambiguous terms that should enter the glossary in `ce-ba-analyze`.

## 6. Action items
- Concrete next actions, each with an owner and (if stated) a due date.
- Distinguish BA actions from dev/QC/stakeholder actions.

## Cross-cutting
- **Assumptions:** anything inferred from messy/garbled input — label it.
- **Risks:** anything that could derail the work if not addressed.
- **PII:** mask customer data; note "PII masked" or "n/a".
