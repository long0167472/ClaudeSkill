# Coverage Review Report Template (self-contained)

```markdown
# Test Coverage Review — <Feature>

**Requirement:** <ref>   **Review date:** <date>   **Reviewer:** <name>

## Coverage Summary
- Total acceptance criteria: Z
- Covered ✅: Y (Y/Z = XX%)
- Partial ⚠️: a
- Not covered ❌: b
- **Verdict:** ✅ Adequate / ⚠️ Some gaps / ❌ Significant gaps

## Traceability Matrix
| Criterion | Summary | Covered? | Test Case(s) | Coverage Type | Depth | Notes |
|-----------|---------|----------|--------------|---------------|-------|-------|
| AC-1 | ... | ✅ | TC_001, TC_002 | happy + validation | Adequate | |
| AC-3 | ... | ⚠️ | TC_004 | happy only | Shallow | missing negative |
| AC-4 | ... | ❌ | none | — | — | **GAP** |

## Coverage Quality (per criterion)
### AC-1
- Coverage: ✅   Depth: Adequate
- Happy ✅ / Boundary ✅ / Negative ❌ / Integration n/a
- Recommendation: add 1 negative case

## Coverage Gaps
### Critical (not covered)
**AC-4: <desc>** — business impact: <H/M/L + why> · why uncovered: <reason> · effort: <hrs> · priority: <HIGH/MED/LOW>
### Partial (shallow)
**AC-3: <desc>** — current: happy only · needed: boundary + negative · effort: <hrs> · priority: <…>
### Deferred (intentional)
**AC-7: <desc>** — status: P2 deferred · re-test when: <trigger>

## Variant Coverage
| Variant | Covered criteria | % | Gaps |
|---------|------------------|---|------|

## Risk Assessment
- High-risk gaps (must fix): ...
- Medium-risk gaps (should fix): ...
- Low-risk gaps (can defer): ...

## Recommendations & Action Plan
| Gap | Effort | Priority | Owner | Target |
|-----|--------|----------|-------|--------|
```

Also emit a `coverage-metrics.json` (`{ "feature", "total", "covered", "partial", "uncovered", "coverage_pct", "verdict", "gaps": {...} }`) when useful for dashboards.
