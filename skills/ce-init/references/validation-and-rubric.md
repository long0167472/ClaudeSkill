# Step 3 — Human Validate & Enrich + Rubric Gate

AI bootstrap is ~70–80% accurate. The missing 20–30% is hidden business rules and experience-based edge cases **only the team knows**. This step closes that gap and proves the context is trustworthy before any real ticket uses it.

---

## 3.1 — Four-axis review (with someone who knows the project)

Sit with the person who knows the project best for 1–2h. Review `context/` along four axes:

1. **Features complete?** — cross-check against `_expected-inventory.md` + PRD. Anything in the inventory but not documented, or a real flow nobody captured?
2. **Rules correct?** — especially `client-rules/` — **this is where AI misses most.** Bypass flags, forbidden shortcuts, auth gates, deploy constraints. Confirm every rule against reality, not against what the code appears to do.
3. **Services detailed enough?** — responsibility, endpoints, dependencies, owned tables, internal logic. Prioritize shared/god-node services — a wrong fact there has the widest blast radius.
4. **Known issues real?** — are the documented bug/debt patterns the actual ones the team hits, with the real current workaround?

## 3.2 — Resolve the P1/P2/P3 report from Phase 4

Take the consolidated `[NEEDS HUMAN INPUT]` report (Priority | File | Section | Missing info | Who can answer) and:

- Route each item to the person who can answer (the "Who can answer" column).
- Use the AI to enrich/update context as answers come in — don't hand-edit when the AI can patch the file from the answer.
- **P1 and P2 must be resolved before CE is used on a real ticket.** P3 can trickle in via the Learning Loop.

## 3.3 — Rubric test (the gate)

Run the question set + rubric (team rubric doc: https://biplus.atlassian.net/wiki/x/gQCIiQ) in a **clean session — pin NOTHING**. This tests whether the wiki + index + CLAUDE.md can actually answer questions on their own, not whether the AI is clever with files in context.

Record:
- **Scorecard** — each question's score.
- **Gap Log** — every question that scored low, and which file/section was missing or wrong.

Then **patch the gaps → context becomes v2.**

### Gate to pass

> **≥80% of questions score ≥2 AND 0 questions with a CRITICAL hallucination.**

A single critical hallucination (an invented business rule, wrong bypass-flag state, wrong schema/session routing, fabricated enum value) fails the gate regardless of the percentage — those are exactly the facts a real ticket would act on and break production.

If the gate fails, the fix is almost always in the **wiki content or the index/CLAUDE.md routing**, not in re-running the bootstrap prompt. Patch the specific gap from the Gap Log and re-run the question set.

---

## Why a clean session matters

Pinning files during the rubric test contaminates the result — the AI answers from the pinned file, not from navigation. The whole point of the context system is that a fresh session, starting only from `CLAUDE.md`, can navigate to the right 2–4 files and answer correctly. The clean-session rubric is the only honest test of that.
