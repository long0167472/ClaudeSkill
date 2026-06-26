---
name: ce-test-plan
description: "Plan a test strategy from requirements and solution: what to test, how to prioritize (P0/P1/P2), scope boundaries, variant coverage, and regression depth via a change-risk assessment. Use when the user says 'plan the tests', 'test strategy', 'lập kế hoạch test', 'what should we test', or starts a QC cycle for a feature/PR."
argument-hint: "[requirement doc] [solution doc or diff/PR] [lang:en|vi]"
---

# Test Planning

`ce-test-plan` answers **what to test** and **how to prioritize**, and — for changes to existing code — **how wide regression must be**, grounded in a structured change-risk assessment. It is the entry point of the QC pipeline: it produces the strategy that `ce-generate-testcase` then turns into cases.

**When directly invoked, always produce a plan.** If the input is thin, ask one or two clarifying questions or derive a bounded scope from the requirement — never abandon the workflow.

This skill is **self-contained**. Its risk rubric, regression checklist, and plan template live under its own `references/` and `assets/`. It never reads from or links to an external method pack — the knowledge is internalized so the skill is portable across projects.

**Pipeline position:** **`ce-test-plan`** → `ce-generate-testcase` (cases) → `ce-execute-test` → `ce-test-review` → `ce-test-compound`. Side branches `ce-api-test-design` and `ce-perf-test` consume the plan's prioritized scope. This skill produces the strategy only — not the cases themselves.

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2` (those render literally).

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (requirement doc, solution doc, or a diff/PR reference), and **free text** (feature description). Strip flags before reading the rest as paths/hints. **Defaults:** `lang:en`, interactive.

**If no requirement/solution context is provided, ask** (blocking tool): "What feature or change are you planning tests for? Share the requirement + solution docs (or a diff/PR), or describe it." Wait for the reply.

### Input edge cases
- **Feature description only, no docs** — plan from the description; mark the plan "scoped from description, not a formal requirement" and keep prioritization conservative (more P1, fewer assumed P0).
- **Diff/PR but no requirement** — this is a *change* plan: lead with the change-risk + regression sections; derive acceptance expectations from the diff's apparent intent and flag assumptions.
- **Requirement but no solution** — plan behavior coverage; defer implementation-dependent scope (integration internals) to "needs solution detail".
- **Large multi-module PR** — do not assign one risk level to the whole thing; split by module/group (the rubric requires this).

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask the planning questions one at a time. |
| **Headless** | `mode:headless` / invoked by another skill | No blocking questions; infer from inputs, label assumptions, write the plan, emit the structured summary. |

## Language
Instructions are English; `lang:vi` emits the plan in Vietnamese. Default `lang:en`.

## Interaction Method
Use the platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list only if unavailable/errors. One question at a time, single-select when natural. Skip in headless mode.

---

## Core Principles

1. **Requirement traceability** — every acceptance criterion maps to ≥1 planned test area.
2. **Risk-based prioritization** — P0 (must pass) / P1 (should) / P2 (deferrable), driven by risk, not by category convenience.
3. **Variant awareness** — each behavior variant (region / user-type / config) is planned explicitly with its difference named.
4. **Known-issue handling** — skip testing documented bugs; plan a re-test trigger instead.
5. **Evidence-based regression** — regression scope is traced from the diff and dependencies, not guessed; the standard is "enough, not excessive".
6. **Right-sized** — a small additive feature gets a concise plan; a shared-component/central-service change gets a wide one.
7. **Assumptions explicit** — missing inputs become labeled assumptions to confirm, never silent guesses.

## Plan Quality Bar

A plan is ready when a test-case author can start without re-deriving scope. It must contain:
- Explicit in-scope and out-of-scope lists (out-of-scope items each carry a one-line reason).
- P0/P1/P2 with rationale, each P0 traced to an acceptance criterion or a high risk.
- Variant matrix when variants exist.
- For changes: a per-group risk score, an overall risk level, and a regression depth with a traced impact map.
- Known issues with re-test triggers, and an effort estimate.
- **Entry Criteria** — conditions that must be true before testing begins (deploy, data, approved docs).
- **Exit Criteria** — conditions that mark testing complete and release-ready.
- **Completion Criteria** — quantitative targets: pass rate, P0 open bug count, coverage percentage.
- **Environment spec** — environment name, browser/OS, system version, test data, access/permissions needed.
- **Living Document metadata** — owner, version, update triggers so the plan stays current as requirements evolve.

---

## Support Files (read on demand)

- `references/risk-rubric.md` — the 5-axis 1–5 risk scoring model and roll-up to an overall risk level. **Read in Phase 3.**
- `references/regression-checklist.md` — checklist ensuring the impact map and out-of-scope reasoning are complete. **Read in Phase 4.**
- `assets/test-plan-template.md` — the output document structure. **Read in Phase 5.**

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

### Phase 1: Analyze Requirement & Solution
Read both docs. Extract acceptance criteria (keep IDs), user flows, business rules. Cross-reference each criterion to how the solution implements it. Identify variants and their expected differences. Note documented known-issues to exclude. Record any input gap as an explicit assumption.

### Phase 2: Identify Scope & Environment
List **what to test** (core flows, each acceptance criterion, edge/boundary cases, variant behavior, error/validation, API/integration contracts, data integrity, sensitive-data handling) and **what is out of scope** (unrelated features, infra/CI, perf unless required, third-party code) — each out-of-scope item with a one-line reason so reviewers see it was a decision, not an omission.

Also capture: **Test Approach** (applicable test types, techniques, tools) and **Environment spec** (environment name, browser/OS target, system version, test data to prepare, access/permissions needed, assigned QC). If inputs are insufficient, label as assumptions.

### Phase 3: Assess Change Risk (for bugfix / modification)
Read `references/risk-rubric.md`. Group the change by layer (UI / controller / service-model / data / config / integration). Score each group 1–5 on the five axes; roll up to an overall risk level (hotspot rule: any axis = 5 → at least High). Mark hotspots (shared utilities, base classes, contract changes). Skip this phase for purely additive greenfield features (note that it was skipped and why).

### Phase 4: Determine Regression Scope
Read `references/regression-checklist.md`. Build the impact map — **direct** (screens/APIs/reports/batch touching changed files) and **indirect** (callers, inheritance, events, cron, dependent computed fields, contract changes). Choose regression depth: Narrow (isolated) / Medium (shared component) / Wide (central / high-fan-in service). List OUT-of-scope areas with reasons to prevent over-testing.

### Phase 5: Prioritize & Write the Plan
Assign P0/P1/P2 with rationale. Read `assets/test-plan-template.md` and write the plan to `docs/test-plans/<feature-slug>-test-plan.md` (repo-relative; create dir).

The plan must include:
- **Entry Criteria** — list concrete conditions to start (deploy, data, approved docs, no P0 blockers).
- **Exit Criteria** — list observable conditions that mark testing complete and release-ready.
- **Completion Criteria** — quantitative targets (pass rate %, P0 open = 0, coverage %).
- **Schedule & Milestone** — effort estimate plus start/end dates and key milestones if known; mark as TBD if unavailable.
- **Version History block** — v1.0 with date, author, "Initial draft"; include update triggers.

Open with feature, source, date, owner, and any scope assumptions. Confirm with the absolute path.

### Phase 6: Handoff
Print the one-line summary (P0/P1/P2 counts, variants, regression depth, risk level). In interactive mode, present the next-step menu via the blocking tool and **fire it**: continue to `ce-generate-testcase` (invoke via `Skill` with the plan path) or done. In headless mode, emit the summary and end.

---

## Worked Example (abridged)

Input: bugfix diff touching `discount_service` (shared) + requirement "AC-1: discount ≤ order total".

Plan excerpt:
```markdown
## Change Risk
| Group | Top axis | Score | Risk |
| discount_service (shared) | complexity & coupling | 4 | High |
Overall: High — shared service, many callers.
## Regression Scope — Depth: Medium
Direct: checkout discount calc. Indirect: invoice total, refund calc (both call discount_service).
OUT of scope: tax module (no call path to discount_service).
## Prioritization
P0: AC-1 boundary (discount = total, discount > total rejected); checkout happy path.
P1: invoice + refund regression happy paths.
```
Summary: `P0:3 P1:2 P2:0 · Risk High · Regression Medium · 1 variant: none`.

---

## What It Captures
- The test scope, priorities, variant matrix, and (for changes) risk + regression depth with a traced impact map.

## What It Creates
- One artefact: `docs/test-plans/<feature-slug>-test-plan.md`.

## Common Mistakes to Avoid

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| One risk level for a big multi-module PR | Score per group; roll up per the rubric |
| "Test regional behavior" | Name each variant and its expected difference |
| Regression scope guessed | Impact map traced from diff + call graph |
| No out-of-scope list | Explicit out-of-scope, each with a reason |
| Everything marked P0 | P0 reserved for must-pass core + high-risk, traced |
| Silent assumptions when inputs missing | Labeled assumptions to confirm |

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "plan the tests" - "test strategy" - "lập kế hoạch test" - "what should we test" - "test plan" </trigger_phrases>
<manual_override> Use `/ce-test-plan [requirement] [solution|diff] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ Test plan written (headless)
File: docs/test-plans/<feature>-test-plan.md
Priorities: P0:a P1:b P2:c
Variants: <list or none>
Risk: <Low|Medium|High|Very High>   Regression depth: <Narrow|Medium|Wide>
Known issues excluded: <count or none>
Test plan written
```

### Interactive
Same summary + next-step menu (→ `ce-generate-testcase` / done), fired via `Skill`.

---

## Success Criteria

✅ Plan separates P0/P1/P2 with rationale; each P0 traced to a criterion or high risk.
✅ Scope is explicit — in and out, with reasons.
✅ Test Approach named: applicable test types, techniques, and tools listed.
✅ Environment spec present: environment name, browser/OS, test data, access/permissions.
✅ Entry Criteria listed (concrete, checkable conditions).
✅ Exit Criteria listed (observable release-readiness conditions).
✅ Completion Criteria quantified (pass rate %, P0 open count, coverage %).
✅ Schedule present: effort estimate + dates/milestones (or marked TBD).
✅ Variants mapped with named differences (or N/A).
✅ For changes: risk scored per group on the rubric; regression depth chosen with a traced impact map and explicit out-of-scope list.
✅ Known issues noted with a re-test trigger; assumptions labeled.
✅ Every acceptance criterion is represented; plan links back to requirement + solution.
✅ Version History block present with owner and update triggers.
✅ Plan written under `docs/test-plans/`; next step fired in interactive mode.
