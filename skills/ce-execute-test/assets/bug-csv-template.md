# Bug List Template & Schema (self-contained)

Produced for every Fail/Blocked case. Import-ready CSV for a tracker (Jira/GitHub/etc.),
plus a Markdown summary with statistics.

## Bug ID convention

`BUG-<MODULE_CODE>-<NNN>` — module code = uppercase initials of the module (2–3 letters),
NNN zero-padded sequential. Examples: `BUG-PI-001`, `BUG-ST-013`.

## Severity → Priority mapping

| Reported severity | CSV Severity | Priority |
|-------------------|--------------|----------|
| Critical (crash, data loss, core feature unusable) | Critical | P1 |
| High (core feature broken, workaround exists) | Major | P1 |
| Medium (secondary feature / UX) | Minor | P2 |
| Low (cosmetic, typo, alignment) | Trivial | P3 |
| (unspecified) | Major (default) | P1 |

## Import-ready CSV (11 columns)

Column order is fixed:

```csv
Bug ID,Module,Summary,Description,Steps,Expected,Severity,Priority,Status,Reported By,Reported Date
BUG-PI-001,Project information,"Search shows empty rounds","Error displaying empty rounds when filtering","1. Open search\n2. Enter PRJ001\n3. Search","Only matching project shown",Major,P1,New,QA Team,2026-06-02
```

Field sources:
- **Summary** — short title `[Module] <problem>`.
- **Description** — root-cause/impact prose; for code-mode, what is missing/incorrect.
- **Steps** — numbered reproduction (`\n`-separated in CSV).
- **Expected** — expected result from the case.
- **Status** — `New` on creation.
- **Reported By** — defaults to `QA Team` (override if known).
- **Reported Date** — execution date `YYYY-MM-DD`.

## Full bug block (Markdown, for review)

```markdown
## <BUG-ID>

**Related Test Case:** <TC_ID>
**Title:** [<Module>] <specific problem> — <context>
**Severity:** Critical/High/Medium/Low   **Priority:** P0/P1/P2/P3   **Status:** New
**Variant affected:** <All | variant>
**Component:** <what broke>

**Description:** <feature + what went wrong, business impact>

**Steps to Reproduce:**
1. ...
2. ...

**Expected:** ...
**Actual:** ...
**Evidence:** <screenshot/log — no unmasked sensitive data>
**Root cause (if known):** <hypothesis / code refs>
**Workaround:** <or "None">
```

## Statistics summary (Markdown)

```markdown
# Bug Report Summary — <Feature> — <date>
- Total bugs: N   Reported by: QA Team

## By Severity
| Severity | Count | % |
|----------|-------|---|
| Critical |  |  |
| Major    |  |  |
| Minor    |  |  |
| Trivial  |  |  |

## By Module
| Module | Count |
|--------|-------|

## Bug list
| Bug ID | Module | Summary | Severity |
|--------|--------|---------|----------|
```

## Title quality
- ✅ `[Project Management] Cannot save project when Customer is empty`
- ❌ `Project save error`

Steps must let someone else reproduce; include pre-conditions; never drop a step.
Never place unmasked personal/customer data in any field.
