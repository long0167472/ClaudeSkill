---
name: ce-generate-testcase
description: "Generate executable test cases from a test plan and requirements. Produces structured, traceable test specifications (Markdown table, CSV for test-management import, or YAML) with full coverage across GUI, validation, functional, integration, data, and security categories. Use when the user says 'write test cases', 'generate test cases', 'sinh test case', or hands off a test plan from ce-test-plan."
argument-hint: "[test-plan path] [requirement/solution doc paths] [format:md|csv|yaml] [lang:en|vi]"
---

# Generate Test Cases

`ce-generate-testcase` turns a **test plan** plus **requirement/solution context** into detailed, executable test cases with full traceability back to acceptance criteria. `ce-test-plan` decides **what to test and how to prioritize**; this skill produces **the actual cases**; `ce-execute-test` runs them. A prior test plan is useful but not required — this skill works from a requirement + solution doc alone, deriving an implicit scope.

**When directly invoked, always generate cases.** If the input is thin, ask one or two clarifying questions or derive a reasonable scope from the requirement — but stay in the generation workflow rather than abandoning it.

This skill is **self-contained**. Every template, schema, and checklist it relies on lives under its own `assets/` and `references/` directories. It never reads from, links to, or depends on an external method pack or shared documentation repository — the knowledge is internalized here so the skill is portable across projects.

**Pipeline position:** `ce-test-plan` (what to test) → **`ce-generate-testcase`** (the cases) → `ce-execute-test` (run + report) → `ce-test-review` (coverage gaps) → `ce-test-compound` (QC learnings). This skill produces cases only; it does **not** execute them, judge coverage completeness, or fix code.

---

## Arguments

The full argument string arrives as a single value. Parse it yourself — do **not** expect positional `$ARGUMENTS_1`/`$ARGUMENTS_2` tokens (they do not exist in this harness and will render literally).

<arguments>#$ARGUMENTS</arguments>

Extract, in any order:
- **Flags** — tokens of the form `key:value`. Recognized: `format:` (`md` | `csv` | `yaml`), `lang:` (`en` | `vi`), and the orthogonal automation flag `mode:headless`.
- **Paths** — anything that looks like a file path: the test plan and any requirement/solution docs.
- **Free text** — the remainder is a feature description hint used to locate or frame scope.

Strip flag tokens before interpreting the rest as paths/hints. **Defaults:** `format:md`, `lang:en`, interactive.

**If no test plan and no requirement context is provided, ask** (via the blocking-question tool): "What feature should I generate test cases for? Share the test plan (from `ce-test-plan`) and/or the requirement + solution docs, or describe the feature." Wait for the reply before continuing. Never invent a feature.

### Input edge cases
- **Only a feature name, no docs** — derive candidate flows from the name, state the assumption explicitly in the output header, and generate happy-path + obvious validation/error cases; flag that coverage is best-effort without a requirement.
- **Test plan present, requirement absent** — use the plan's P0/P1/P2 list as the scope spine; mark criteria as "from plan" rather than "from AC".
- **Requirement present, no plan** — treat every acceptance criterion as in-scope; default priority from the criterion's apparent risk (sensitive data / money / core flow = High).
- **Plan and requirement conflict** — surface the conflict in Phase 2 and ask which governs; do not silently pick one.

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` token | Ask the questions in "Interaction Method" one at a time; confirm format/scope/language before writing. |
| **Headless** | `mode:headless` present, or invoked by another skill/automation | No blocking questions. Use defaults + provided args, infer scope from the plan/requirement, generate, write the file, end with the structured terminal summary. |

Once detected, the mode applies for the whole run.

## Language

SKILL instructions are always English. The **generated artefact** language is controlled by `lang:`:
- `lang:en` (default) — English test cases.
- `lang:vi` — Vietnamese test cases using the column labels in `assets/testcase-template.md` (Mức độ ưu tiên / Mục tiêu / Điều kiện tiên quyết / Các bước thực hiện / Kết quả mong đợi / Dữ liệu). Keep on-screen UI element names / field names in their displayed language (usually English); translate only descriptive prose and step text.

## Interaction Method

When a decision is genuinely the user's, ask with the platform's blocking-question tool: `AskUserQuestion` in Claude Code (call `ToolSearch` with `select:AskUserQuestion` first if its schema isn't loaded), `request_user_input` in Codex, `ask_user` in Gemini/Pi. Fall back to a numbered list in chat only when no blocking tool exists or the call errors — not because a schema load is required. Never silently skip a needed question. Ask one question at a time; prefer a concise single-select when natural options exist. Skip all of this in headless mode.

---

## Core Principles

1. **Traceability** — every test case cites at least one acceptance criterion / requirement ID (or plan item) it verifies. A case that traces to nothing is either scope creep or a missing requirement — flag it, don't bury it.
2. **Plan-driven scope** — P0/P1/P2 from the test plan governs depth and ordering; do not silently widen scope. Tangential "while we're here" cases go in a clearly-marked optional section, not the main set.
3. **Complete category coverage** — verify against `references/coverage-checklist.md`; do not stop at happy path. The number-one real-world failure is missing negative, boundary, cross-field, and impact cases.
4. **Variant completeness** — every behavior variant (region / user type / configuration) gets its own case or an explicit variant marker. "Test the variant" is not a case; name the variant and its expected difference.
4b. **Tier + executor stamp** — QC designs every case at the **black-box API/UI level**; stamp each with `tier` + `executor` (see `assets/testcase-template.md`): the functional acceptance set (GUI/Validation/Functional/Workflow/Database/Security/Impact) → `tier: functional`, `executor: dev` (**Dev must ensure these pass** before handoff, via their own unit/component/automation); integration / regression / performance / UAT / exploratory → `executor: qc` (**QC executes**). Never author unit/component internals here — that is Dev's means, not a QC case.
5. **Executable steps** — numbered, unambiguous actions anyone can follow without guessing. Each step names the action, the data, and the observable result.
6. **Sensitive-data discipline** — when customer/personal data is involved, include cases that verify masking, access control, and that errors do not leak sensitive values. Use synthetic data in `Test Data`.
7. **Import-ready** — the chosen output format imports cleanly into the team's test-management tool without manual reshaping (column order, escaping, grouping all match the template).

## Test Case Quality Bar

Every generated case should have:
- A unique ID following the convention in `assets/testcase-template.md`.
- A one-line objective that names what is verified (not "test the form").
- A pre-condition that is actually sufficient to run the case (data + permissions + state).
- Numbered steps where each step's expected result is observable and specific.
- A priority traced from the plan (or risk).
- Concrete `Test Data` (synthetic), or `N/A` with reason.
- A requirement/AC link, or an explicit note that it is exploratory/derived.

A case set is ready when an executor can run every case without inventing setup, data, or expected results.

---

## Support Files (read on demand, do not bulk-load)

- `assets/testcase-template.md` — canonical test-case schema (flat, import-friendly), ID convention, the three output formats (Markdown grouped table / CSV / YAML), and the EN+VI label mapping. **Read before Phase 3.**
- `references/coverage-checklist.md` — the category-by-category checklist used to avoid missing cases. **Read in Phase 1 and re-checked in Phase 4.**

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

### Phase 1: Load Plan, Requirements, and Coverage Frame

1. Read the **test plan**: extract P0/P1/P2 scope, the variant matrix, regression items, and anything marked excluded/known-issue.
2. Read **requirement** context: acceptance criteria (assign/keep their IDs), user flows, validation rules, business rules.
3. Read **solution** context (if available): data models, integration points, state transitions, error paths.
4. Read `references/coverage-checklist.md` and form the set of categories that genuinely apply to this feature (skip categories that don't apply, recording why — e.g. "no integration: feature is self-contained").
5. Build a working list of **coverage targets**: every acceptance criterion, every solution flow, every variant, every applicable checklist item. This list is what Phase 4 audits against.
6. Note any plan↔requirement disagreement or ambiguous applicability for a Phase 2 question.

### Phase 2: Resolve Scope Questions (Interactive only)

Ask only what materially changes the cases — one question at a time:
- Output format and language (if not passed as flags).
- Coverage depth (P0 only, or include P1/P2).
- Variant handling (separate cases per variant vs. combined with markers).
- Any known bug in this area to mark `[SKIP]` with a re-test note.
- Resolution of any plan↔requirement conflict found in Phase 1.

In headless mode, choose defaults (full P0+P1, separate variant cases, format/lang from flags) and proceed.

### Phase 3: Generate Cases by Category

Read `assets/testcase-template.md` first. Walk each applicable category and produce cases using the schema there. For each category, deliberately cover the dimensions below — this is where coverage is won or lost:

- **GUI** — layout, default vs changed state, required indicators, disabled/readonly, navigation, field formatting (dates/numbers/currency), zoom/tab-order.
- **Validation** — per-field required/length/type/format, boundary values (at / just below / just above limits), whitespace/special chars, and **cross-field rules**: conditional-required, mutually-exclusive, at-least-one, parent→child filtering, cascade-reset, range comparisons (start ≤ end), composite uniqueness, derived/readonly, client↔server parity, error-message clarity.
- **Functional** — happy path, negative path, alternative/branch flows, calculations (verify the formula, not just presence), state transitions (valid + blocked-invalid), side effects (related records, notifications, audit trail).
- **Integration** — cross-module effects, API contracts, error propagation when a dependency fails, data consistency across components.
- **Data** — persistence (save→reload), defaults, filter/search/sort, pagination, no-duplicate-on-repeat, import/export.
- **Security** — access control, data-level isolation, input sanitization (XSS/SQLi), sensitive/personal-data masking, and that error messages don't leak sensitive values.

Map every coverage target from Phase 1 to ≥1 case. **Stamp each case with `tier` + `executor` (+ `interface: api|ui` for functional ones)** per `assets/testcase-template.md`: functional acceptance (GUI/VAL/FUNC/Workflow/DB/SEC/Impact) → `executor: dev`; integration/regression/performance/UAT/exploratory → `executor: qc`. Mark known bugs `[SKIP]` with reason + re-test trigger. Group cases by category in the output.

### Phase 4: Coverage Self-Check (mandatory)

Re-run `references/coverage-checklist.md` against the generated set. For every applicable item: confirm there is a case, or record an explicit N/A reason. Then cross-check the Phase 1 coverage-target list: **every acceptance criterion and every solution flow must map to ≥1 case** — if one doesn't, add it now or flag it as a deliberate gap. Produce a per-category count and a traceability tally (covered / total).

### Phase 5: Write the Artefact

Write to `docs/test-cases/<feature-slug>-testcases.<md|csv|yaml>` (create the directory if needed; repo-relative path). Open the file with a short header: feature, source (plan/requirement), date, language, and any scope assumption made in Phase 1. Confirm with the absolute path so it is clickable. Honor an explicit user-requested location if given.

### Phase 6: Handoff

Print the one-line summary (counts by category, format, language, file path, traceability tally). In interactive mode, present the next-step menu via the blocking-question tool and **act on the selection** — invoke the chosen skill via the platform's `Skill` primitive with the artefact path as argument:
- **Run the cases** → invoke `ce-execute-test`.
- **Check coverage first** → invoke `ce-test-review`.
- **Done** → confirm and end.

In headless mode, emit the structured summary and end.

---

## Worked Example (abridged)

Input: a plan with `P0: AC-1 create item; AC-2 name required, ≤100 chars` (`format:md`, `lang:en`).

Output (excerpt) under `docs/test-cases/item-create-testcases.md`:

```markdown
| ID | Summary | Pre-condition | Test Steps | Expected Results | Test Priority | Test Data |
|----|---------|---------------|------------|------------------|---------------|-----------|
| **Functional** | | | | | | |
| TC_FUNC_001 | Create item with valid data (AC-1) | On create form, Create permission | 1. Fill all required fields.<br>2. Click Save. | - Success toast.<br>- Item appears at top of list. | High | Name: "Item ABC" |
| **Validation** | | | | | | |
| TC_VAL_001 | Name required + max length (AC-2) | On create form | 1. Submit empty Name.<br>2. Enter 101 chars.<br>3. Enter 100 chars. | - Empty → "Name is required".<br>- 101 → length error.<br>- 100 → accepted. | High | "" / 101 chars / 100 chars |
```
Summary: `Total 5 — FUNC:1 VAL:2 SEC:1 DATA:1 · 2/2 criteria covered · format md · en`.

---

## What It Captures
- Executable cases across all applicable categories, traced to acceptance criteria / plan items.
- Boundary, negative, cross-field, variant, and sensitive-data cases — the parts usually missed.
- Known-issue skips with re-test triggers.

## What It Creates
- One artefact: `docs/test-cases/<feature-slug>-testcases.<md|csv|yaml>`.

## Common Mistakes to Avoid

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| Only happy-path cases | Happy + negative + boundary + cross-field + impact, per the checklist |
| "Test the variant behaves differently" | A named case per variant with its specific expected difference |
| Vague step "check the form works" | "1. Submit empty Name → 'Name is required'" |
| Inventing scope beyond the plan | Tangential cases in a marked optional section, or deferred |
| Schema that won't import | The exact column order/escaping in `assets/testcase-template.md` |
| Real customer data in `Test Data` | Synthetic data only |
| Criterion with no case, silently | Add the case, or flag it as a deliberate gap in the summary |

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "write test cases" - "generate test cases" - "sinh test case" - "viết test case" - "tạo test case" </trigger_phrases>
<manual_override> Use `/ce-generate-testcase [plan/req paths] [format:..] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ Test cases generated (headless)
File: docs/test-cases/<feature>-testcases.<ext>  (created | updated)
Format: <md|csv|yaml>   Language: <en|vi>
Total: N cases — GUI:a VAL:b FUNC:c INT:d DATA:e SEC:f
Executor split: dev (functional, ensure-pass): X · qc (integration/regression/perf/uat/exploratory): Y
Traceability: <N criteria covered / M total>
Skipped (known issues): <count or none>
Test cases generated
```

### Interactive
Print the same summary, then the next-step menu (run via `ce-execute-test` / check via `ce-test-review` / done), asked via the blocking-question tool, and fire the routed action.

---

## Success Criteria

✅ Every P0 acceptance criterion (or plan item) maps to ≥1 case.
✅ Cases are executable — numbered, specific, unambiguous steps with observable expected results.
✅ Coverage checklist run; each applicable category has cases or an explicit N/A reason.
✅ Variants covered with named expected differences, or explicitly marked N/A.
✅ Every case stamped with `tier` + `executor` (+ `interface` for functional): functional acceptance → `dev` (ensure-pass); integration/regression/performance/UAT/exploratory → `qc`. No unit/component cases authored.
✅ Sensitive-data cases present when customer/personal data is involved; synthetic test data only.
✅ IDs unique and follow the convention in `assets/testcase-template.md`.
✅ Output format imports cleanly; file written to `docs/test-cases/` with a header noting source + assumptions.
✅ Known issues marked `[SKIP]` with a re-test note; any uncovered criterion flagged.
