# Test-Case Review Checklist (self-contained)

Score each item ✔ / ✖ / N/A (record a reason for N/A). Used in Phase 2 to assess
case quality and catch malformed or thin cases before execution.

## I. File naming & format
1. File name follows a consistent, traceable convention (`<System>_<Type>_<Module>_<Function>[_vX]`)
2. File is in a standard format (CSV / Excel / Markdown / YAML)
3. Cases include all mandatory fields (ID, Summary, Pre-condition, Steps, Expected, Priority)

## II. Structure & grouping
4. Cases grouped by category (UI / Validation / Function / Database / Security / Impact)
5. Cases ordered logically (by business flow or by group)

## III. Per-group detail

### A. UI
6. Overall layout (font, color, alignment) verified
7. Default-state rendering verified
8. Changed-state rendering (after a selection/input) verified
9. Required fields show indicator and validate
10. Disabled/readonly states correct
11. Zoom in/out without layout break
12. Tab order correct

### B. Validation
13. Each field has its own validation case
14. Default values correct
15. Required/empty handling
16. Min/Max length
17. Valid data type (text/number/email/date)
18. Cross-field / dependency rules covered:
    - 18.1 Conditional-required (A required when B = X)
    - 18.2 Mutually exclusive
    - 18.3 At-least-one of a group
    - 18.4 Parent → child filtering
    - 18.5 Cascade reset + revalidate
    - 18.6 Range comparison (start ≤ end)
    - 18.7 Derived / readonly computed
    - 18.8 Composite uniqueness
    - 18.9 State/transition constraints
    - 18.10 Cross-field format consistency (currency/unit/locale)
    - 18.11 Client ↔ server parity
    - 18.12 Error message clarity (names field + fix)

### C. Function
19. Positive (success) case
20. Negative case (correct error, no crash)
21. Full business flow incl. alternative branches

### D. Database
22. Saves to correct table/column/type
23. Updates correct record + logic
24. No duplicate/extra records on repeat

### E. Security
25. Access control (only permitted users)
26. Data-level isolation (no other user's/tenant's data)
27. Input safety (XSS/SQLi) + no sensitive-data exposure

### F. Impact & Integration
28. Cross-module impact cases (change here → effect elsewhere)
29. Linked-table data updated correctly
30. Cross-function dependency (trigger/API/integration flow)

## IV. Summary & recommendations
31. Pass-through-review rate (passed items / total reviewed)
32. Improvement recommendations (gaps, template/coverage fixes)

## Depth rating per criterion
- **Shallow** — happy path only.
- **Adequate** — happy + main negative/boundary.
- **Deep** — happy + boundary + negative + integration where relevant.
