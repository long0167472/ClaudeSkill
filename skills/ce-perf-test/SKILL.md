---
name: ce-perf-test
description: "Design performance test cases from non-functional requirements: pick test types (baseline/load/stress/spike/soak), define workload models, set measurable SLA targets and metrics, and document a bottleneck-analysis methodology. Produces performance test specs plus load profiles. Use when the user says 'design performance tests', 'load test', 'stress test', 'thiết kế test hiệu năng', or hands off NFRs/a test plan."
argument-hint: "[solution/NFR doc] [test-plan] [tool:k6|jmeter|locust|gatling] [lang:en|vi]"
---

# Design Performance Tests

`ce-perf-test` turns **non-functional requirements** into a measurable performance test design: test types, workload models, SLA targets, metrics, and a bottleneck-analysis plan. It is the performance branch of the QC pipeline.

**When directly invoked, always produce a design.** If numeric targets are missing, proceed with clearly-labeled assumptions rather than abandoning.

This skill is **self-contained**. Its performance test-case template, load-profile shape, and design checklist live under its own `assets/` and `references/`. It never reads from or links to an external method pack — the knowledge is internalized so the skill is portable.

**Pipeline position:** `ce-test-plan` → **`ce-perf-test`** (for scenarios flagged performance-relevant). It designs the perf strategy + scenario specs; executing the load tests is an operational step outside this skill.

---

## Arguments

Whole string is one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`tool:`, `lang:`, `mode:headless`), **paths** (solution/NFR doc, test plan), **free text** (which scenarios/endpoints, baseline data). **Defaults:** `lang:en`, interactive; tool unspecified until chosen.

**If no NFR/perf context is provided, ask** (blocking tool): "Which scenarios should I design performance tests for, and what are the targets (response time, throughput, concurrent users)? Share NFRs or a solution doc." Wait for the reply. If numeric NFRs are missing after asking, proceed with explicit **ASSUMED — confirm with PO** placeholders.

### Input edge cases
- **NFRs absent entirely** — design the scenarios and structure; mark every target ASSUMED and list them in a "confirm with PO" block.
- **New system, no baseline** — include a Baseline test type explicitly to establish one; note targets are provisional until baseline exists.
- **Shared/non-isolated environment** — flag the risk loudly; recommend isolation or off-peak windows; results from shared envs are advisory.
- **Tool unspecified** — ask once; if unanswerable, design tool-agnostic specs + load profiles and note the chosen tool can be filled later.

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask scenario/target/tool questions one at a time. |
| **Headless** | `mode:headless` / invoked by another skill | No questions; infer, mark assumptions, write the design, emit the summary. |

## Language
English instructions; `lang:vi` emits the design prose in Vietnamese (technical terms like latency/throughput/RPS may stay English). Default `lang:en`.

## Interaction Method
Platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time. Skip in headless.

---

## Core Principles

1. **Measurable criteria** — every test case has a numeric pass/fail (no "fast").
2. **Realistic workload** — model real user behavior (ramp, think time, transaction mix), not artificial spikes only.
3. **Baseline + target** — capture current performance if the system exists; state required targets.
4. **Metric clarity** — at minimum latency percentiles (p50/p95/p99), throughput, error rate, and relevant resources.
5. **Bottleneck methodology** — define how to investigate when a target is missed, before running.
6. **Variant awareness** — performance may differ by region/config/load pattern.
7. **Assumptions explicit** — missing NFRs become labeled assumptions to confirm, never silent guesses.

## Design Quality Bar

The design is ready when an engineer can build the scripts without re-deciding strategy:
- Each high-risk scenario has ≥1 case with a justified test type.
- Each case has a complete workload model (VUsers/RPS, ramp, duration, think time, mix, payload).
- Each case has numeric SLA targets linked to an NFR (or labeled ASSUMED) and a metric list.
- Each case has an explicit pass condition AND a safe-stop condition.
- A bottleneck-analysis methodology is documented.

---

## Support Files (read on demand)

- `assets/perf-testcase-template.md` — the performance test-case fields (workload model, SLA targets, metrics, pass/fail, tooling, risk) + load-profile JSON shape + bottleneck methodology. **Read in Phase 3–5.**
- `references/perf-design-checklist.md` — test-type selection guide + design self-check. **Read in Phase 2 and re-checked in Phase 6.**

---

## Workflow

### Phase 1: Extract performance requirements
From the docs: response-time targets, throughput targets, concurrency, resource limits, error-rate tolerance, batch windows. Note baselines (if any) and environment constraints (isolation, seed data). Mark any missing number as **ASSUMED — confirm with PO**.

### Phase 2: Select test types & scenarios
Read `references/perf-design-checklist.md`. For each high-risk scenario (high volume, heavy compute, heavy I/O, external sync), choose one or more of Baseline / Load / Stress / Spike / Soak — each with a one-line rationale. Avoid duplication (combine baseline+load into an ordered suite rather than two near-identical cases).

### Phase 3: Design workload models
Read `assets/perf-testcase-template.md`. For each case define: pattern, target VUsers/RPS, ramp-up/down, duration, think time, transaction mix, payload/filter size.

### Phase 4: Define SLA + metrics
Per case: link to the NFR (or assumption); set p50/p95/p99, max response, min throughput, max error rate; list metrics to collect (latency, TPS/RPS, error %, CPU/RAM/DB connections, queue depth, GC).

### Phase 5: Pass/fail + bottleneck plan
Per case: an explicit pass condition and a safe-stop condition. Add the bottleneck-analysis methodology (response time exceeded → endpoint/profiling/query; error rate up → connection/timeout/code; CPU saturates → profiling/scaling; memory grows → leak/cache).

### Phase 6: Verify & write
Re-run the design checklist. Write the design + load profiles (+ optional script stubs for the chosen tool) under `docs/perf-tests/` (repo-relative; create dir). Open with feature, scope, and the ASSUMED-targets block if any. Confirm with absolute paths.

### Phase 7: Handoff
Print the one-line summary (scenarios, test types, tool, assumptions to confirm). In interactive mode, note that results can later be recorded via `ce-execute-test` and learnings captured via `ce-test-compound`. In headless mode, emit the summary and end.

---

## Worked Example (abridged)

Input: NFR "list endpoint p95 < 2s @ 100 concurrent", `tool:k6`.

`docs/perf-tests/items-list-perf-design.md` (excerpt):
```markdown
### TC_PERF_API_001 — list endpoint under expected load (Load)
Workload: 100 VUsers, ramp 2m, sustain 15m, think 3–8s, target 50 RPS.
SLA: p95 ≤ 2000ms, p99 ≤ 3500ms, error ≤ 0.1% (NFR-PERF-003).
Metrics: p50/p95/p99, actual RPS, 4xx/5xx %, app+DB CPU/Mem.
Pass: p95 ≤ 2000ms AND error ≤ 0.1%. Safe-stop: error > 5% sustained 2m.
Bottleneck: if p95 exceeded → break down by endpoint → query logs vs CPU profile.
```
Summary: `Scenarios 1 · Types load · tool k6 · assumptions 0`.

---

## What It Captures
- Performance scenarios with workload models, numeric SLAs, metrics, pass/stop conditions, and a bottleneck plan.

## What It Creates
- `docs/perf-tests/<feature>-perf-design.md` + load profiles (+ optional script stubs).

## Common Mistakes to Avoid

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| "Should be fast" | Numeric p95/p99/throughput/error targets |
| Instant-spike-only load | Realistic ramp, sustain, think time, mix |
| Silent default targets | ASSUMED targets labeled, listed for PO |
| No safe-stop condition | Every case has a safe-stop |
| No plan for misses | Bottleneck methodology documented up front |
| Running on shared env unflagged | Risk flagged; isolation/off-peak recommended |

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "design performance tests" - "load test" - "stress test" - "thiết kế test hiệu năng" - "performance test design" </trigger_phrases>
<manual_override> Use `/ce-perf-test [NFR/solution] [plan] [tool:..] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ Performance test design written (headless)
File: docs/perf-tests/<feature>-perf-design.md (+ load profiles)
Scenarios: N   Types: <baseline/load/stress/spike/soak>   Tool: <tool>
Assumptions to confirm: <count or none>
Performance test design written
```

### Interactive
Same summary + next-step note.

---

## Success Criteria

✅ Requirements extracted with specific targets (assumptions labeled).
✅ Baseline captured if available; Baseline test added if a new system.
✅ Workload models realistic and graduated (ramp/sustain/spike).
✅ Metrics include p95/p99/throughput/error rate + relevant resources.
✅ Each case has a measurable pass/fail + safe-stop condition.
✅ Bottleneck methodology documented.
✅ Design + load profiles written under `docs/perf-tests/`.
