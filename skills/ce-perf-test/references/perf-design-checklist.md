# Performance Design Checklist (self-contained)

## Test-type selection
| Type | When to use |
|------|-------------|
| Baseline | Need a comparison point; regression after release |
| Load | Expected steady-state traffic |
| Stress | Find the breaking point / behavior under overload |
| Spike | Sudden traffic surge then drop (flash sale, launch) |
| Soak / Endurance | Resource leaks / degradation over a long run |

## Design self-check (Phase 6)
- [ ] Every high-risk scenario has ≥1 perf case with a rationale for the chosen type(s)
- [ ] Each case has a workload model (VUsers/RPS, ramp, duration, think time, mix)
- [ ] SLA targets are numeric and linked to an NFR (or labeled ASSUMED — confirm with PO)
- [ ] Metrics include p50/p95/p99, throughput, error rate, and relevant resources
- [ ] Each case has an explicit pass condition AND a safe-stop condition
- [ ] Baseline captured if the system already exists
- [ ] Environment/data realism noted (seed volume, isolation, warm-up)
- [ ] Shared-environment / blackout-window risks recorded
- [ ] Bottleneck-analysis methodology documented
- [ ] Duplication avoided (baseline + load combined into an ordered suite, not duplicated)
- [ ] Variant differences considered (region/config/load pattern) or marked N/A
