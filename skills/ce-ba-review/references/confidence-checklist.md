# Confidence Gut-Check (self-contained)

Run after consolidating lens findings. This is the pre-handoff "do we actually know enough?" pass — distinct from the findings list. It folds the PDF#2 `confidence` stage into review.

## Produce four blocks

### 1. Confident about
- What the artifact gets right and is safe to hand off. Be specific (e.g. "main flow + ACs for UC3 are testable").

### 2. Less confident about
- Where the BA or the artifact is guessing. Unverified domain rules, assumed region behavior, stakeholder decisions not yet confirmed. Pull from the artifact's own Assumptions/Open Questions plus anything the lenses flagged as uncertain.

### 3. Recommendation
- One of: **handoff** (ready for dev/QC), **fix-first** (resolve P1s, then handoff), or **needs-stakeholder** (a business decision blocks progress).
- Tie the recommendation to the P1 count and the open questions.

### 4. Gap-closing actions
- The concrete next steps to raise confidence: who to ask, which open question to resolve, which P1 to fix. Each action has an owner where known.

## Confidence level
Summarize as **High / Medium / Low**:
- **High** — no P1s, open questions are minor, recommendation = handoff.
- **Medium** — a few P1/P2s or open questions that are resolvable by the BA without a stakeholder.
- **Low** — P1s that need stakeholder input or unresolved domain/region rules; recommendation ≠ handoff.

## Honesty rule
Do not inflate confidence to look finished. A "Low" with clear gap-closing actions is more valuable than a false "High".
