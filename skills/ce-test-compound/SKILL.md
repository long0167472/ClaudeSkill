---
name: ce-test-compound
description: "Compound QC/test-process learnings so the next testing cycle is better. Captures what the test work missed and why (e.g. generation skipped cases A/B/C because a requirement was ambiguous), the QC guidance that corrected it, recurring bug patterns, coverage gaps, and process improvements — into a searchable QC learning store. Use when the user says 'compound the testing learnings', 'capture QC learnings', 'document what we learned testing', or finishes a QC cycle. This is QC-process knowledge, distinct from ce-compound (developer solution learnings)."
argument-hint: "[feature/cycle name] [test artefacts paths] [lang:en|vi]"
---

# Compound QC Learnings

`ce-test-compound` turns a finished (or in-progress) QC cycle into durable **test-process learnings**: where the test work fell short and why, the guidance that fixed it, recurring patterns, and recommendations — so the next cycle, and future AI-assisted test generation, do better.

**This is deliberately distinct from `ce-compound`.** `ce-compound` documents *developer solution learnings* (how a code bug was fixed) into `docs/solutions/`. `ce-test-compound` documents *QC-process learnings* (how the testing itself improves — missed case categories, ambiguous requirements that caused gaps, flaky-area patterns, bug clustering) into `docs/test-learnings/`. If a learning is about the code fix, route it to `ce-compound`; if it is about how QC missed or caught something, keep it here.

**When directly invoked, always capture at least one learning** (or state honestly that the cycle produced none worth recording).

This skill is **self-contained**. Its learning schema and report template live under its own `references/` and `assets/`. It never reads from or links to an external method pack — the knowledge is internalized so the skill is portable.

**Pipeline position:** terminal stage after `ce-execute-test` / `ce-test-review`. It reads QC artefacts and writes learnings; it does not change test cases or code.

---

## Arguments

Whole string is one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (test plan, test cases, results, bug list, coverage review), **free text** (feature/cycle name, sprint). **Defaults:** `lang:en`, interactive.

**If no artefacts/cycle is identified, ask** (blocking tool): "Which QC cycle should I compound? Name the feature/sprint and point me to the test plan, cases, results, and coverage review (whatever exists)." Wait for the reply.

### Input edge cases
- **Only conversation, no artefact files** — synthesize from the conversation (what was generated, what QC corrected); record it, noting evidence is conversational.
- **A coverage review exists** — its gaps are prime learning material (each gap → a coverage-gap learning with root cause + corrective guidance).
- **A code fix surfaced during the cycle** — that learning belongs in `ce-compound`; note it and cross-reference, don't duplicate here.
- **An existing learning covers the same area** — update it rather than create a near-duplicate (Phase 4).

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask the gathering questions one at a time. |
| **Headless** | `mode:headless` / invoked by another skill | No questions; synthesize from artefacts + conversation, write the learning, emit the summary. |

## Language
English instructions; `lang:vi` emits the learning doc in Vietnamese. Default `lang:en`.

## Interaction Method
Platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time. Skip in headless.

---

## Core Principles

1. **Capture the miss + the why** — the highest-value learning is "we missed cases A/B/C because <reason>"; record the trigger so it is preventable next time.
2. **Capture the corrective guidance** — when a human QC guided the AI to fix a gap, record that guidance as a reusable rule for future generation/review.
3. **Pattern over instance** — cluster recurring bug types, fragile areas, and ambiguous-requirement signatures, not just single bugs.
4. **Actionable recommendations** — each learning yields a concrete next-cycle action (for QC, dev handoff, or requirements).
5. **Searchable** — frontmatter metadata so future cycles find relevant learnings.
6. **Metrics for trend** — coverage %, pass rate, effort, bug distribution for cross-cycle comparison.
7. **Stay QC-scoped** — code-fix learnings belong in `ce-compound`; do not duplicate them here.

## Learning Quality Bar

Each learning records the **miss**, the **root cause**, and the **corrective guidance** (a reusable rule). A coverage-gap learning is incomplete without all three — "we missed boundary cases" is not enough; the rule "when a numeric field has a documented max, always generate at/above/below-boundary cases" is what makes it compound.

---

## Support Files (read on demand)

- `references/qc-learning-schema.md` — frontmatter fields, the learning categories, the coverage-gap required structure, and the routing rule vs `ce-compound`. **Read in Phase 2 (classify) and Phase 4 (validate).**
- `assets/qc-learning-template.md` — the learning-doc section structure + cross-cycle metrics block. **Read in Phase 3.**

---

## Workflow

### Phase 1: Gather QC Artefacts
Collect test plan, cases, results, bug list, coverage review for the cycle. Extract metrics (counts, pass rate, coverage %, effort) and findings (gaps discovered, bugs, blockers, variant divergence). If only conversation is available, synthesize from it and note the evidence basis.

### Phase 2: Extract & Classify Learnings
Read `references/qc-learning-schema.md`. For each learning, classify its category (coverage-gap · ambiguous-requirement · recurring-bug-pattern · fragile-area · process-improvement · tooling) and confirm it is QC-process scope (route code-fix learnings to `ce-compound`). For coverage gaps, capture all three required parts: what category was missed, the root cause (ambiguous requirement / overlooked variant / thin plan / generation blind spot), and the corrective guidance to apply next time.

### Phase 3: Synthesize the Learning Document
Read `assets/qc-learning-template.md`. Write: execution summary, learnings (miss + why + corrective guidance), recurring patterns, gap analysis (requirement / solution / test-strategy gaps), metrics, and prioritized recommendations for the next cycle.

### Phase 4: Write & Cross-link
Check `docs/test-learnings/` for an existing learning on the same area; if a strong match, **update** it (add a `last_updated` field) rather than duplicate. Otherwise write to `docs/test-learnings/<feature-slug>-<cycle>.md` (repo-relative; create dir). Validate frontmatter against the schema (quote values containing `:` or leading `#`). Cross-reference any related `ce-compound` solution doc by path. Confirm with the absolute path.

### Phase 5: Handoff
Print the one-line summary (learnings captured by category, top recommendation, metrics). In interactive mode, if a learning implies test cases should be regenerated/strengthened, offer to fire `ce-generate-testcase` or `ce-test-review` via `Skill`. In headless mode, emit the summary and end.

---

## Worked Example (abridged)

Input: cycle "Items create, Sprint 12" with a coverage review showing AC-2 boundary cases missing.

`docs/test-learnings/items-create-sprint-12.md` (excerpt):
```markdown
## Learnings
### L1 — Missed boundary cases on validated numeric/length fields · coverage-gap
- Missed: at/above/below-max cases for the Name length rule (AC-2).
- Root cause: the test plan listed "name validation" without enumerating boundaries; generation followed the plan literally.
- Corrective guidance: when a field documents a max/min, always generate at-limit, just-below, just-above cases — encode this in the plan's validation scope.
- Evidence: TC_VAL_001 (shallow), coverage review gap AC-2.
## Recommendations
1. For QC: add a "boundary enumeration" check to plan review. 2. For requirements: state numeric limits explicitly.
```
Summary: `Learnings 2 (coverage-gap:1 process:1) · coverage 75% pass 80% · top rec: enumerate boundaries in plan`.

---

## What It Captures
- QC-process learnings: misses + root causes + corrective rules, recurring patterns, gaps, and metrics for trend.

## What It Creates
- `docs/test-learnings/<feature-slug>-<cycle>.md` (created or updated).

## Common Mistakes to Avoid

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| "We missed some cases" | Miss + root cause + reusable corrective rule |
| Duplicating a code-fix learning | Route code fixes to `ce-compound`; cross-reference |
| Listing every individual bug | Cluster into recurring patterns |
| Recommendations with no owner | Each rec targets QC / dev / requirements |
| New doc that overlaps an old one | Update the existing learning instead |
| Unquoted YAML values with `:` | Quote them; validate frontmatter |

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "compound the testing learnings" - "capture QC learnings" - "document what we learned testing" - "tổng hợp learning test" </trigger_phrases>
<manual_override> Use `/ce-test-compound [feature/cycle] [artefact paths] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ QC learnings compounded (headless)
File: docs/test-learnings/<feature>-<cycle>.md  (created | updated)
Learnings: N  (coverage-gap:a pattern:b process:c …)
Coverage: XX%  Pass rate: YY%  Bugs: <by severity>
Top recommendation: <one line>
QC learnings compounded
```

### Interactive
Same summary + offer to act on a learning (→ `ce-generate-testcase` / `ce-test-review` / done), fired via `Skill`.

---

## Success Criteria

✅ Each learning records the miss, the root cause, and the corrective guidance for next time.
✅ Recurring patterns clustered (not just individual bugs).
✅ Gap analysis covers requirement, solution, and test-strategy gaps.
✅ Metrics captured for cross-cycle trend.
✅ Recommendations are concrete, prioritized, and owned.
✅ Frontmatter valid; QC-scoped (code-fix learnings routed to ce-compound and cross-referenced).
✅ Written/updated under `docs/test-learnings/`.
