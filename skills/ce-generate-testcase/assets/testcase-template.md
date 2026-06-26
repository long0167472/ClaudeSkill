# Test Case Template & Schema (self-contained)

Canonical schema for generated test cases. Flat, one row per case, designed to import
cleanly into common test-management tools (Xray/Zephyr/TestRail-style CSV) without reshaping.

## ID convention

`TC_<CATEGORY>_<NNN>` — zero-padded 3 digits, sequential within a category.

| Category | Code | Covers |
|----------|------|--------|
| GUI | `GUI` | layout, visibility, states, formatting |
| Validation | `VAL` | field + cross-field validation |
| Functional | `FUNC` | business logic, flows, calculations |
| Integration | `INT` | cross-module / API / external services |
| Data | `DATA` | persistence, search, sort, pagination |
| Security | `SEC` | access control, isolation, input safety |
| Variant | `VAR` | region / user-type / config-specific behavior |
| Performance | `PERF` | reserved — owned by `ce-perf-test` |

Example: `TC_GUI_001`, `TC_VAL_013`, `TC_FUNC_007`.

## Fields (the 7-field flat schema)

| Field | Meaning | Notes |
|-------|---------|-------|
| ID | Unique identifier | `TC_<CAT>_<NNN>` |
| Summary | One-line objective — what this case verifies | |
| Pre-condition | Setup, data, permissions required before running | `N/A` if none |
| Test Steps | Numbered actions `1. 2. 3.` | imperative; one action per line |
| Expected Results | Observable outcome(s) | measurable; bullets allowed |
| Test Priority | High / Medium / Low | derive from plan P0/P1/P2 |
| Test Data | Concrete input values used | `N/A` if none |

Annotation fields travel with each case (as trailing columns in CSV, or explicit keys in YAML):
- **related_requirement** — acceptance-criterion / requirement IDs (e.g. `AC-1, AC-2`).
- **variant** — `Global` or the specific variant (region/user-type/config).
- **tier** — the test-pyramid level this case runs at (see below). Drives **who executes** it.
- **executor** — `dev` or `qc`, **derived from `tier`** (see mapping). Stamped on every case so `ce-execute-test` can filter by `tier:dev` / `tier:qc`.
- **notes** — workarounds, dependencies, or `[SKIP] until <trigger>` for known issues.

## Tier & executor (who is responsible — Dev ensures vs QC executes)

QC **designs all cases** (this skill / `ce-generate-testcase`) at the **black-box API/UI level** — QC does not author unit/component internals. The `executor` stamp splits *responsibility for running them*, not design:

| tier | executor | What it covers | Who runs it & how |
|------|----------|----------------|--------------------|
| `functional` | **dev** | the functional acceptance set QC designed — verified through **API or UI** (GUI, Validation, Functional, Workflow, Database, Security, Impact) | **Dev must ensure these pass** before handoff. Dev's *means* is their own unit/component tests + running the API/UI case (automation/manual). These are Dev's pre-QC quality gate. |
| `integration` | **qc** | cross-module / service / external-dependency behavior | **QC executes** on the Dev-verified build |
| `regression` | **qc** | change-risk surface across the system | **QC executes** (scope from `ce-test-plan` change-risk) |
| `performance` | **qc** | load / stress | **QC executes** (designed by `ce-perf-test`) |
| `uat` | **qc** | user-using-the-system acceptance, from BA's UAT scenarios | **QC executes** |
| `exploratory` | **qc** | free / unscripted testing | **QC executes** |

**Interface tag** (for `functional` cases): add `interface: api` or `interface: ui` so Dev/QC know whether the case is run via API (e.g. Postman from `ce-api-test-design`) or UI (browser/manual).

**Derivation rule:** category ∈ {GUI, Validation, Functional, Workflow, Database, Security, Impact} → `tier: functional`, `executor: dev` (the set Dev must make green). A case scoped as integration / regression / performance / UAT / exploratory → `executor: qc`. **Unit/component is NOT a QC tier** — it is Dev's internal means to satisfy the `functional` cases, never authored here.

## Language label mapping

`lang:en` uses the English headers above. `lang:vi` substitutes:

| English | Tiếng Việt |
|---------|-----------|
| Priority | Mức độ ưu tiên |
| Summary | Mục tiêu |
| Pre-condition | Điều kiện tiên quyết |
| Test Steps | Các bước thực hiện |
| Expected Results | Kết quả mong đợi |
| Test Data | Dữ liệu |

In `lang:vi`, keep on-screen UI element/field names in their displayed language (usually
English, e.g. `Project Code`, `Save`); translate only descriptive prose and step text.

---

## Output format 1 — Markdown grouped table (`format:md`, default)

Group cases by category. Insert a bold header row before each group; do not write
`Case:` inside the steps. **Append two columns — `Tier` and `Executor`** — after `Test Data`
so each case shows its pyramid level and who runs it (e.g. `… | unit | dev |`). Keep the
column order stable so the table stays import-friendly.

```markdown
| ID | Summary | Pre-condition | Test Steps | Expected Results | Test Priority | Test Data |
|----|---------|---------------|------------|------------------|---------------|-----------|
| **GUI** | | | | | | |
| TC_GUI_001 | List page renders all UI regions | User logged in, has access | 1. Open the list page.<br>2. Observe layout.<br>3. Check header, table, filters, pagination. | - Page loads with header and breadcrumb.<br>- Filters, table, and pagination render in order. | Medium | URL: /items |
| **Validation** | | | | | | |
| TC_VAL_001 | Required + max-length on Name | On create form | 1. Submit empty Name.<br>2. Enter 101 chars.<br>3. Enter valid Name. | - Empty → "Name is required".<br>- >100 chars → length error.<br>- Valid → accepted. | High | Name: "" / 101 chars / "ABC" |
```

## Output format 2 — CSV for test-management import (`format:csv`)

One case per row. Steps multi-line via `\n`. Columns map 1:1 to common importers.

```csv
ID,Summary,Pre-condition,Test Steps,Expected Results,Test Priority,Test Data,Related Requirement,Variant,Tier,Executor,Notes
TC_GUI_001,List page renders all UI regions,User logged in,"1. Open list page\n2. Observe layout","Page loads; filters, table, pagination render",Medium,URL: /items,AC-1,Global,functional,dev,
TC_VAL_001,Required + max-length on Name,On create form,"1. Submit empty\n2. 101 chars\n3. Valid","Empty→required; >100→length error; valid→ok",High,"""""/101 chars/ABC",AC-2,Global,functional,dev,
TC_INT_001,Refund posts to NEFT service (SIEL),Approved return; SIEL region,"1. Trigger refund\n2. Inspect NEFT call","NEFT request sent with bank detail",High,acct: synthetic,AC-5,SIEL,integration,qc,
```

Import mapping (typical): ID→Test Key, Summary→Summary, Pre-condition→Precondition,
Test Steps→Test Steps, Expected Results→Expected Result, Test Priority→Priority,
Test Data→Test Data. `Tier`/`Executor` map to custom fields or labels (e.g. a `tier:` label).

## Output format 3 — YAML draft (`format:yaml`)

For version control or automation pipelines.

```yaml
test_cases:
  - id: TC_FUNC_002
    summary: "Create item succeeds with valid data"
    priority: High
    category: FUNC
    variant: Global
    tier: functional      # functional(dev) | integration|regression|performance|uat|exploratory (qc)
    interface: ui         # api | ui  (only for tier: functional)
    executor: dev         # derived: functional→dev ; integration/regression/performance/uat/exploratory→qc
    related_requirement: "AC-1"
    pre_condition: |
      - User on the create form with Create permission
    test_steps: |
      1. Click "Create"
      2. Fill all required fields
      3. Click "Save"
    expected_results: |
      - Success toast shown
      - New item appears at top of the list
    test_data: |
      Name: "Item ABC"; Owner: "QA"
    notes: ""
```
