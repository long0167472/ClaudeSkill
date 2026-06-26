# Change-Risk Rubric (self-contained)

Score **each group of changes** (not each line) 1–5 on every axis. Group by layer first:
UI (markup/JS/styles) · controller/route · service/model · data (migration/SQL) ·
config · integration (HTTP/RPC/cron).

| Axis | 1 (low) | 5 (high) |
|------|---------|----------|
| **Business / user impact** | Few users, workaround exists | Core flow, money/billing, SLA-bound |
| **Complexity & coupling** | Few dependencies | Core/shared, many callers, async/workflow |
| **Data & consistency** | Read-only UI | Migration, constraint, multi-table sync |
| **Security & permissions** | No auth/ACL touched | Permission, token, personal data, injection surface |
| **Observability / testability** | Easy to reproduce | Flaky, time-dependent, external API |

## Roll-up to overall risk

- Take the highest axis score and the average as signals.
- **Hotspot rule:** any axis = 5 → overall is at least **High**.
- Levels: **Low** (mostly 1–2) · **Medium** (some 3) · **High** (a 4–5 or a hotspot) · **Very High** (multiple 5s, e.g. core + data + security).

## Notes
- Do not apply one risk level to a whole large PR — split by module/group.
- Prefer evidence from code (imports, call graph) over intuition.
- Record residual risk explicitly (rollback path, legacy data, migration reversibility).
- A change touching a high-fan-in / central service inherits at least **High** on complexity & coupling.
