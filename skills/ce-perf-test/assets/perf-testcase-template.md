# Performance Test Case Template (self-contained)

## Recommended columns (import-friendly)
| Field | Meaning |
|-------|---------|
| ID | `TC_PERF_<AREA>_<NNN>` (e.g. `TC_PERF_API_001`) |
| Summary | What is measured, on what scope |
| Pre-condition | Environment, seed data, feature flags, build version, infra config |
| Scope & Component | API endpoint / screen / batch job / integration |
| Workload Model | VUsers or RPS, ramp-up/down, think time, transaction mix, payload size, pattern |
| SLA / NFR Targets | p50/p95/p99, max response, min throughput, max error rate |
| Test Steps | Prep + execution (script, order, duration) |
| Metrics to Collect | latency, TPS/RPS, error %, CPU/RAM/DB connections, queue depth, GC |
| Pass / Fail Criteria | Specific pass condition; when to safe-stop |
| Tooling | k6 / JMeter / Locust / Gatling + APM; script file if any |
| Risk & Dependencies | shared-env impact, production-like data, blackout window |
| Traceability | Story / NFR ID / Solution section |

## YAML example (detailed draft)
```yaml
id: TC_PERF_API_001
summary: "GET list endpoint — latency & throughput under expected load"
pre_condition: "Isolated staging; DB seeded 50k rows; cache warmed 1 pass"
scope_component: "GET /api/v1/items?status=pending"
workload_model:
  pattern: load
  virtual_users: 100
  duration_minutes: 15
  ramp_up_seconds: 120
  ramp_down_seconds: 60
  think_time_seconds: "3-8 random"
  target_throughput_rps: 50
sla_nfr_targets:
  p95_response_ms: 2000
  p99_response_ms: 3500
  max_error_percent: 0.1
test_steps: |
  1. Set up auth token + correlation id
  2. Warm-up 5 min (not recorded)
  3. Run load profile 15 min
  4. Collect APM + DB slow-query logs
metrics_to_collect: ["p50/p95/p99", "actual RPS", "HTTP 4xx/5xx %", "CPU/Mem app & DB"]
pass_fail_criteria: "p95 ≤ 2000ms, error ≤ 0.1%, no sustained CPU > 85% for > 5 min"
tooling: "k6 + Grafana; APM: <project tool>"
risk_dependencies: "Do not run on shared env during peak BAU"
traceability: "NFR-PERF-003; Story <id>"
```

## Load-profile JSON (for k6/JMeter/Locust)
```json
{
  "scenarios": [
    { "name": "Normal Load", "duration": "30m",
      "stages": [ { "duration": "5m", "target": 100 },
                  { "duration": "20m", "target": 100 },
                  { "duration": "5m", "target": 0 } ] }
  ],
  "success_criteria": { "p95_ms": 2000, "max_error_percent": 0.1 }
}
```

## Bottleneck-analysis methodology (include in the design)
- **Response time exceeded** → identify slow endpoint → code vs infra (profiling, query logs) → optimize (cache/index/refactor).
- **Error rate up** → error types → connection-exhaustion/timeout vs code bug → correlate with load.
- **CPU saturates** → profile → flame graph → caching/batch/horizontal scaling.
- **Memory grows** → heap/leak analysis → unbounded cache → GC tuning/cleanup.
