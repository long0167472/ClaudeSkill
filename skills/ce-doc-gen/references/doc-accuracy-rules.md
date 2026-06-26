# Documentation Accuracy Rules (self-contained)

Applied in Phase 2, before writing. The goal: the guide matches the real product, and an
end-user guide reads as business guidance — not a technical report.

## End-user orientation (for User / Troubleshooting / Quick Reference)
- Write for daily users (not developers). Explain what to do, in what order, what result.
- Verification against source/PRD is **internal** — never paste checklists, file paths,
  grep commands, or implementation descriptions into the guide.
- Avoid dev jargon (CRUD, handler, manifest…). Use plain verbs: create, edit, delete, export, view-only.
- Permissions described **by role and allowed action** ("view-only reports", "can record but not approve").
  Long technical group/permission lists go in an Appendix if needed for audit.
- Column/metric explanations focus on business meaning; detailed formulas/mappings go in an Appendix.

## Verify before writing
**A. Dashboard vs CRUD** — do not assume a dashboard has Create/Edit/Delete. Check the
view/widget source. If it is display-only, state "view-only, no CRUD"; if it has forms/popups, describe them.

**B. Field names** — read the view/template to get exact field names. **Keep field names in
their on-screen language** (usually English, e.g. `Project Code`, `Burned (MM)`); the description
is translated, the field name is not.

**C. Table structure** — read the table markup; describe hierarchical structure (e.g. Year→Quarter→Month)
and column grouping (colspan) accurately.

**D. Filters & search** — count and name filters exactly as shown; describe each type (dropdown/input/date/checkbox).

**E. Metrics & columns** — take column names from the header markup; read the logic to understand
how each metric is computed; present `Column | Meaning | How computed / source`.

**F. Buttons & actions** — enumerate buttons from the markup; confirm a handler exists; describe
only buttons that actually exist. Keep button labels as shown (`Search`, `Export`, `Save`).

## Version info
Capture document version, release date, and module/app version from the source manifest.

## Sensitive data
All examples use synthetic data. Never embed real personal/customer values in samples or screenshots.
