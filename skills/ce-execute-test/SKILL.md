---
name: ce-execute-test
description: "Execute test cases and document results. Runs cases either by source-code analysis (deep code review against expected results) or by recording manual/automated runs, then compiles a result report, an import-ready bug list, and execution metrics. Use when the user says 'execute tests', 'run the test cases', 'chạy test', 'test chức năng X', or hands off test cases from ce-generate-testcase."
argument-hint: "[test-cases path] [source path or execution notes] [mode:code|manual] [executor:dev|qc] [lang:en|vi]"
---

# Execute & Report Test Results

`ce-execute-test` takes a set of **test cases** and turns execution into structured artefacts: a per-case result report, a bug list ready to import into a tracker, and execution metrics. It executes in one of two ways — by **analyzing source code** against the expected results (a deep code review per case), or by **recording a manual/automated run** the user performed.

**When directly invoked, always produce a result record.** If something blocks full execution, record what ran, mark the rest Blocked with reasons, and still emit the report — never abandon silently.

This skill is **self-contained**. Its review checklists, bug schema, severity mapping, and report templates live under its own `references/` and `assets/`. It never reads from or links to an external method pack — the knowledge is internalized so the skill is portable.

**Pipeline position:** `ce-generate-testcase` → **`ce-execute-test`** → `ce-test-review` (coverage) / `ce-test-compound` (QC learnings). It records results and bugs; it does not author new cases, judge coverage completeness, or fix code (route fixes to `ce-debug`/`ce-work`).

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2` (those render literally).

<arguments>#$ARGUMENTS</arguments>

Extract:
- **Flags** — `mode:` (`code` | `manual`), `executor:` (`dev` | `qc`), `lang:` (`en` | `vi`), and the orthogonal automation flag `mode:headless`.
- **Paths** — the test-cases file; and either a source-code path (for `mode:code`) or an execution-notes/evidence file (for `mode:manual`).
- **Free text** — a function-name hint (e.g. "test the Create flow") used to locate the right cases when only a feature name is given.

**Defaults:** execution `mode:code` when a source path is available, else `mode:manual`; `executor:` unset (run all cases); `lang:en`; interactive.

### Execution scope by `executor` (Dev vs QC split)

Cases authored by `ce-generate-testcase` carry an `executor` stamp (`dev` | `qc`). This flag **filters which cases this run executes**, so the same case file serves both roles:

| `executor:dev` | `executor:qc` | unset (default) |
|---|---|---|
| Run only `executor: dev` cases — the **functional acceptance set** (GUI/Validation/Functional/Workflow/Database/Security/Impact, via API/UI) that **Dev must ensure pass** before handoff. Typically `mode:code` (analyze source / run unit+automation). This is Dev's pre-QC quality gate. | Run only `executor: qc` cases — **integration / regression / performance / UAT / exploratory** that **QC executes** on the Dev-verified build. | Run every case regardless of executor (single-role or full sweep). |

If the case file has no `executor` column (older sets), treat all cases as in-scope and note "executor stamp absent — ran all".

**If no test cases are provided, ask** (blocking tool): "Which test cases should I execute? Share the file from `ce-generate-testcase`, or name the feature so I can locate it." Wait for the reply.

### Input edge cases
- **Feature name only** — locate matching cases (and, in `mode:code`, the relevant source files) from the hint; if none found, say so rather than guessing.
- **Cases present, no source and no run notes** — ask whether to do a `mode:code` review (need a source path) or transcribe a manual run (need notes); do not fabricate results.
- **Partial run notes** — record covered cases from notes; mark the rest `Need Test` or `Blocked` with reasons.
- **Cases reference UI/data not in the provided source** — mark those `Need Test` (cannot confirm by code reading), not Pass/Fail.

---

## Execution modes

| Execution mode | When | How results are determined |
|----------------|------|----------------------------|
| **code** (default when source available) | A source path/repo is provided or the cwd is the app | Deep code review: for each case, trace the implementation end-to-end and judge whether it satisfies the Expected Results, using `references/deep-review-checklists.md`. Record code references (file:line, function). |
| **manual** | Manual/automated run notes + evidence are provided | Transcribe outcomes per case from the run notes; attach evidence (screenshots, logs, tool output). |

## Automation modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask the questions below one at a time; confirm execution mode, bug-export format, environment. |
| **Headless** | `mode:headless`, or invoked by another skill | No blocking questions. Use defaults + args, run, write artefacts, end with the structured summary. |

## Status vocabulary

Each case gets exactly one status:
- **Pass** ✅ — implementation/behavior satisfies Expected Results fully.
- **Fail** ❌ — missing or incorrect vs Expected Results. **Partial counts as Fail** — a partially-implemented behavior is not a pass; note exactly what is missing.
- **Need Test** 🔍 — cannot be confirmed by the chosen method; requires real execution (often Security / Performance / Integration cases under `mode:code`).
- **Skip** ⊘ — not applicable / known issue; record reason + re-test trigger.
- **Blocked** 🚫 — could not run (data/permission/dependency); record blocker + workaround.

The **Partial → Fail** rule is non-negotiable: it is the main reason code-review execution stays honest.

## Language

Instructions are English. `lang:vi` emits the report/bug content in Vietnamese (status words may stay English). Default `lang:en`.

## Interaction Method

Use the platform blocking-question tool (`AskUserQuestion` in Claude Code — load via `ToolSearch select:AskUserQuestion` if needed; `request_user_input` in Codex; `ask_user` in Gemini/Pi); fall back to a numbered chat list only if unavailable/errors. One question at a time. Skip in headless mode.

---

## Core Principles

1. **Every case gets a documented result** — no silent omissions; an unrun case is `Need Test` or `Blocked`, never absent.
2. **Root cause, not just symptom** — for failures, capture *why*, with code references when in `mode:code`.
3. **Bug clarity** — each bug has reproducible steps, expected vs actual, severity, and is import-ready.
4. **Partial = Fail** — never inflate a partial implementation to Pass.
5. **Variant breakdown** — results separated per variant when variants exist.
6. **Effort + blockers tracked** — capture time/effort and anything that stopped execution.
7. **Sensitive-data safety** — evidence and bug descriptions must not expose unmasked personal/customer data.

## Result Quality Bar

- Each case row: one status, expected vs actual, evidence or code refs, duration, notes.
- Each Fail: a root-cause hypothesis (code mode: with file:line) and the corrective direction when known.
- Each bug: title `[Module] <problem>`, numbered repro steps, expected, actual, severity→priority mapped, related case.
- Aggregates: overall counts + pass rate, by-category table, by-variant table when variants exist.

---

## Support Files (read on demand)

- `references/deep-review-checklists.md` — per-category checklists (GUI / Validation / Functional / Integration / Security / State) and the data-flow tracing method for `mode:code`. **Read before Phase 2 when in `mode:code`.**
- `assets/result-report-template.md` — per-case result block + aggregate summary tables + metrics block + metrics.json shape. **Read in Phase 3.**
- `assets/bug-csv-template.md` — bug list schema (import-ready CSV), severity→priority mapping, and Bug-ID convention. **Read in Phase 4.**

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

### Phase 1: Load Cases & Locate Targets

1. Read the test-cases file; understand each case's intent, steps, expected results, and category.
2. **Apply the `executor` filter** if `executor:dev` or `executor:qc` was passed — narrow to matching cases and record the scope (e.g. "scope: executor=dev — 18 functional cases"). Cases outside the scope are not run here (not marked Fail/Blocked); they belong to the other role's run.
3. If only a feature name was given, locate matching cases (and, in `mode:code`, the relevant source files) from the hint.
4. Confirm the execution mode (code vs manual) based on what was provided.
5. Identify blockers up front (missing environment / data / permissions) so they're recorded, not discovered mid-run.

### Phase 2: Determine Each Result

- **mode:code** — Read `references/deep-review-checklists.md`. For each case: classify its category, trace the implementation end-to-end (frontend → backend → data, and back), and judge against the Expected Results. Do **not** stop at "the function exists"; verify the behavior, edge cases, and error handling the case demands. Record file/function references. Apply the status vocabulary (Partial → Fail; unverifiable-by-reading → Need Test).
- **mode:manual** — Transcribe the run outcome per case from notes; attach evidence; apply the same status vocabulary.

### Phase 3: Build the Result Report

Read `assets/result-report-template.md`. Produce: one result block per case (status, expected vs actual, evidence/code refs, duration, notes), then aggregate tables (overall counts + pass rate, results by category, results by variant), then an execution-metrics block (time/effort, environment, tools, dates).

### Phase 4: Compile the Bug List

Read `assets/bug-csv-template.md`. For each Fail/Blocked case, create a bug with: Bug ID (`BUG-<MODULE>-<NNN>`), summary, severity, priority (via the mapping), description, steps to reproduce, expected, actual, environment, root-cause hypothesis, workaround, related test case. Output the import-ready CSV plus a Markdown summary with statistics (by severity, by module).

### Phase 5: Skipped / Blocked & Variant Findings

List Skip/Blocked cases with reason + re-test trigger. If variants diverge, add a variant comparison table highlighting variant-specific failures.

### Phase 6: Write Artefacts & Handoff

Write three files under `docs/test-results/` (repo-relative; create dir):
- `<feature>-results.md` (report)
- `<feature>-bugs.csv` (import-ready) and/or `.md` summary
- `<feature>-metrics.json`

Confirm with absolute paths. In interactive mode, present the next-step menu via the blocking tool and **fire the selection** via `Skill`:
- **Check coverage** → `ce-test-review`.
- **Capture QC learnings** → `ce-test-compound`.
- **Done** → confirm and end.

In headless mode, emit the structured summary and end.

---

## Worked Example (abridged)

Input: `item-create-testcases.md` + source path, `mode:code`.

`docs/test-results/item-create-results.md` (excerpt):
```markdown
## TC_VAL_001: Name required + max length (AC-2)
**Status:** ❌ FAIL   **Variant:** Global
**Expected vs Actual:**
- Expected: empty → required error; >100 → length error
- Actual: frontend enforces both; backend has neither (`item_controller.save`, l.142 auto-generates name when empty)
**Evidence / Code refs:** item_controller.py:142; item_model.py (no _check_name_length)
**Notes:** Partial (frontend only) → recorded as Fail. Root cause: missing backend constraint.
```
`docs/test-results/item-create-bugs.csv`:
```csv
Bug ID,Module,Summary,Description,Steps,Expected,Severity,Priority,Status,Reported By,Reported Date
BUG-ITM-001,Item,Backend missing name validation,Name required+length enforced only on frontend,"1. POST save with empty name",Reject with 'Name required',Major,P1,New,QA Team,2026-06-02
```
Summary: `5 cases — Pass:3 Fail:1 NeedTest:1 (pass 75%) · Bugs: High:1`.

---

## What It Captures
- A documented result for every case, with root cause + code refs for failures.
- An import-ready bug list with severity/priority.
- Execution metrics (effort, environment, pass rate) for trend.

## What It Creates
- `docs/test-results/<feature>-results.md`, `-bugs.csv`(+`.md`), `-metrics.json`.

## Common Mistakes to Avoid

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| "Function exists → Pass" | Trace behavior, edge cases, error handling against Expected Results |
| Calling a partial implementation Pass | Partial → Fail, with what's missing named |
| Pass/Fail on a case you can't verify by reading | `Need Test` with the reason |
| Bug titled "save error" | `[Item] Backend missing name validation` |
| Dropping unrun cases | Record them as `Need Test`/`Blocked` with reasons |
| Bug CSV with ad-hoc columns | The fixed 11-column order in `assets/bug-csv-template.md` |
| Unmasked personal data in evidence | Synthetic/redacted values only |

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "execute tests" - "run the test cases" - "chạy test" - "test chức năng" - "thực thi test case" </trigger_phrases>
<manual_override> Use `/ce-execute-test [cases] [source|notes] [mode:code|manual] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ Test execution recorded (headless)
Scope: executor=<dev|qc|all>   (cases out of scope: skipped, owned by other role)
Cases: total N — Pass:a Fail:b NeedTest:c Skip:d Blocked:e  (pass rate XX%)
Bugs: Critical:w High:x Medium:y Low:z   → docs/test-results/<feature>-bugs.csv
Report: docs/test-results/<feature>-results.md
Metrics: docs/test-results/<feature>-metrics.json
Blockers: <count or none>
Test execution recorded
```

### Interactive
Same summary + next-step menu (→ `ce-test-review` / `ce-test-compound` / done) via the blocking tool, then fire the routed action.

---

## Success Criteria

✅ Every in-scope case has a documented status (Pass/Fail/Need Test/Skip/Blocked); Partial recorded as Fail. When `executor:` filtered, out-of-scope cases are noted as owned by the other role, not marked Fail.
✅ Failures carry expected-vs-actual and (in `mode:code`) code references / root-cause hypothesis.
✅ Bug list is import-ready and follows the schema + severity mapping in `assets/bug-csv-template.md`.
✅ Variants separated; blockers and skips have reasons + re-test triggers.
✅ Metrics captured (time/effort, environment, tools, pass rate).
✅ No unmasked sensitive data in evidence or bug text.
✅ Artefacts written under `docs/test-results/`; next step fired in interactive mode.
