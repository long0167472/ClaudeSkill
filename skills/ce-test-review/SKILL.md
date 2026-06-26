---
name: ce-test-review
description: "Review test-case coverage and quality before execution. Builds a requirement→test traceability matrix, scores each case against a structured review checklist, calculates coverage %, identifies gaps with business impact, and recommends fixes. Use when the user says 'review the test cases', 'check coverage', 'review test coverage', 'rà soát test case', or hands off cases from ce-generate-testcase."
argument-hint: "[test-cases path] [requirement doc] [lang:en|vi]"
---

# Review Test Coverage & Quality

`ce-test-review` analyzes whether a set of test cases comprehensively and robustly covers the acceptance criteria, and whether each case is well-formed. It is the quality gate between generation and execution — its job is to find what's missing or weak before effort is spent running.

**When directly invoked, always produce a coverage review.** If inputs are thin, ask one clarifying question; do not abandon.

This skill is **self-contained**. Its review checklist and report template live under its own `references/` and `assets/`. It never reads from or links to an external method pack — the knowledge is internalized so the skill is portable.

**Pipeline position:** `ce-generate-testcase` → **`ce-test-review`** → back to `ce-generate-testcase` to fill gaps, or on to `ce-execute-test`. It judges coverage/quality; it neither writes new cases nor executes them.

---

## Arguments

Whole string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (test-cases file; requirement doc; optional results file). Optional free-text coverage target (e.g. "target 95%"). **Defaults:** `lang:en`, interactive.

**If no test cases + requirement are provided, ask** (blocking tool): "Which test cases should I review, and against which requirement? Share both." Wait for the reply.

### Input edge cases
- **Cases without a requirement** — review *quality* via the checklist and report a structural verdict, but state coverage % cannot be computed without acceptance criteria; ask for the requirement.
- **Requirement without cases** — there is nothing to review; route to `ce-generate-testcase`.
- **Results file also provided** — use pass/fail data to weight risk (a covered-but-failing criterion is higher priority than a covered-and-passing one).
- **Criteria not individually identified** — derive discrete criteria from the requirement prose first, then map.

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask the questions one at a time. |
| **Headless** | `mode:headless` / invoked by another skill | No questions; use defaults, write the report, emit the summary. |

## Language
English instructions; `lang:vi` emits the report in Vietnamese. Default `lang:en`.

## Interaction Method
Platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time. Skip in headless.

---

## Core Principles

1. **Traceability** — every acceptance criterion must have test coverage; build the matrix explicitly.
2. **Coverage metric** — calculate % of criteria covered, and per-variant coverage.
3. **Quality, not just presence** — a single happy-path case is shallow; rate depth (Shallow/Adequate/Deep).
4. **Gap identification** — list uncovered/partial criteria explicitly, with business impact and effort.
5. **Risk-based** — high-risk criteria (sensitive data, money, core flow) need deeper coverage; weight recommendations accordingly.
6. **Actionable** — every gap gets a concrete recommendation with effort + priority + owner.

## Review Quality Bar

The review is ready when a lead can act on it without re-reading the cases:
- A matrix row per acceptance criterion (covered / partial / not covered + the case IDs + depth).
- A coverage % and a clear verdict (Adequate / Some gaps / Significant gaps).
- Each gap: description, business impact, effort, priority.
- A prioritized action plan with owners.

---

## Support Files (read on demand)

- `references/review-checklist.md` — the structured per-group checklist (File/Format, Structure, UI, Validation incl. cross-field, Function, Database, Security, Impact/Integration, Summary) used to score case quality and depth. **Read in Phase 2.**
- `assets/coverage-report-template.md` — traceability matrix + gap analysis + action plan structure + metrics.json shape. **Read in Phase 4.**

---

## Project Context

Before executing, load the project context to ensure outputs reflect the project's specific rules, architecture, and constraints — not generic assumptions.

**Read in order (skip silently if not present):**

1. `CLAUDE.md` (repo root) — critical rules, client constraints, context navigation, and CE workflow pointers. Rules here override generic defaults.
2. `context/INDEX.md` — master index; identify which context files are relevant for this specific task.

**Then pin only the context files directly relevant to the task** — do not load the entire `context/` directory:

| What you need | Where to find it |
|---------------|-----------------|
| Business flow, AC, feature rules | `context/features/[feature].md` |
| Service responsibility, dependency | `context/services/[service].md` |
| API contract, request/response | `context/api/[api].md` |
| Coding standards, naming, patterns | `context/governance/`, `context/standards/` |
| Client-specific constraints (PII, deploy, pricing) | `context/client-rules/` |
| Bug patterns, workarounds | `context/known-issues/` |
| Test strategy, regression scope | `context/testing/` |
| Past solutions and trade-offs | `docs/solutions/` |

If context files are absent or the project has not been bootstrapped yet, proceed without them and flag the gap.
## Workflow

### Phase 1: Build the Traceability Matrix
Extract acceptance criteria from the requirement (derive discrete criteria from prose if not enumerated) and cases from the file. Map which case(s) cover which criterion. Mark each criterion Covered ✅ / Partial ⚠️ / Not covered ❌. Compute coverage % = covered / total.

### Phase 2: Assess Coverage Quality
Read `references/review-checklist.md`. For each covered criterion, judge depth: happy path only (Shallow), happy + main negative/boundary (Adequate), happy + boundary + negative + integration where relevant (Deep). Run the checklist groups against the cases to catch malformed cases, missing field-level validation, missing cross-field rules, missing impact/integration coverage. If a results file was provided, mark covered-but-failing criteria for higher-priority attention.

### Phase 3: Identify & Prioritize Gaps
Categorize gaps: **Critical** (uncovered), **Partial** (covered but shallow), **Deferred** (intentionally skipped). For each: description, business impact (H/M/L + why), why uncovered, effort to fix, priority. Assess per-variant coverage balance (one variant well-covered, another thin = a gap).

### Phase 4: Write the Report
Read `assets/coverage-report-template.md`. Write to `docs/test-reviews/<feature-slug>-coverage-review.md` (repo-relative; create dir). Include the matrix, quality analysis, gaps, risk assessment, recommendations, and an action plan with owners/effort. Confirm with the absolute path.

### Phase 5: Handoff
Print the one-line summary (coverage %, verdict, gap counts, high-risk gaps). In interactive mode, present the menu via the blocking tool and **fire it**: send gaps back to `ce-generate-testcase` (to add missing cases) or proceed to `ce-execute-test`, invoked via `Skill`. In headless mode, emit the summary and end.

---

## Worked Example (abridged)

Input: `item-create-testcases.md` + requirement with AC-1..AC-4.

`docs/test-reviews/item-create-coverage-review.md` (excerpt):
```markdown
## Coverage Summary — 75% (3/4) — Verdict: ⚠️ Some gaps
| Criterion | Covered? | Cases | Depth | Notes |
| AC-1 create | ✅ | TC_FUNC_001 | Adequate | |
| AC-2 name rules | ⚠️ | TC_VAL_001 | Shallow | frontend only, no backend case |
| AC-4 regional | ❌ | none | — | GAP: variant B untested |
## Gaps
- AC-4 (HIGH, affects region B users): effort 2h, priority HIGH.
- AC-2 partial: add backend-validation case, effort 1h, priority MED.
```
Summary: `Coverage 75% (3/4) · Verdict Some gaps · gaps critical:1 partial:1 · high-risk:1`.

---

## What It Captures
- A criterion→case traceability matrix, coverage %, depth ratings, and prioritized gaps.

## What It Creates
- One artefact: `docs/test-reviews/<feature-slug>-coverage-review.md`.

## Common Mistakes to Avoid

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| "Looks covered" with no matrix | Explicit criterion→case matrix |
| Counting presence as quality | Rate depth; flag shallow happy-path-only coverage |
| Coverage % without a verdict | % + Adequate/Some gaps/Significant gaps |
| Gaps listed without impact | Each gap: impact, effort, priority |
| Ignoring variant imbalance | Per-variant coverage compared |
| Computing % with no requirement | Say % needs criteria; ask for the requirement |

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "review the test cases" - "check coverage" - "review test coverage" - "rà soát test case" - "kiểm tra coverage" </trigger_phrases>
<manual_override> Use `/ce-test-review [cases] [requirement] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ Coverage review written (headless)
File: docs/test-reviews/<feature>-coverage-review.md
Coverage: XX% (covered Y / total Z)   Verdict: <Adequate|Some gaps|Significant gaps>
Gaps: critical:a partial:b   High-risk gaps: n
Coverage review written
```

### Interactive
Same summary + next-step menu (→ `ce-generate-testcase` to fill gaps / `ce-execute-test` / done), fired via `Skill`.

---

## Success Criteria

✅ Traceability matrix maps criteria → cases.
✅ Coverage % calculated (overall + per variant) with a clear verdict.
✅ Quality/depth assessed, not just presence; malformed cases flagged via the checklist.
✅ All gaps listed with business impact, effort, and priority.
✅ Variant coverage balance analyzed.
✅ Concrete recommendations + action plan with owners/effort.
✅ Report written under `docs/test-reviews/`; next step fired in interactive mode.
