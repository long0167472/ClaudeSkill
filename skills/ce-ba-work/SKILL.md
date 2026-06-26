---
name: ce-ba-work
description: "Turn reviewed BA artifacts into handoff deliverables: Jira-ready user stories (Given-When-Then ACs), UAT scenarios, and an execution log — then hand off to dev (ce-plan/ce-work) and QC (ce-test-plan). Use when the user says 'tạo story', 'chuẩn bị bàn giao', 'write Jira stories', 'UAT scenarios', or hands off a reviewed spec. Handoff stage of the BA compound loop."
argument-hint: "[spec/review path] [lang:en|vi] [mode:headless]"
---

# BA Handoff Deliverables

`ce-ba-work` converts reviewed BA artifacts into the things dev and QC actually consume: **Jira-ready user stories**, **UAT scenarios**, and an **execution log**. It is the bridge from BA into the existing dev (`ce-plan` → `ce-work`) and QC (`ce-test-plan`) pipelines. It produces handoff documents — it does not push to Jira/Confluence (out of scope).

**When directly invoked, always produce deliverables.** If a review hasn't run, proceed but flag that handoff is pre-review.

This skill is **self-contained**. Its story and UAT templates live under its own `assets/`.

**Pipeline position:** `ce-ba-review` → **`ce-ba-work`** → handoff to `ce-plan`/`ce-work` (dev) and `ce-test-plan` (QC) → `ce-ba-compound`.

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (spec + review), **free text** (feature name). **Defaults:** `lang:en`, interactive.

**If no artifact is provided, ask** (blocking tool): "Which reviewed spec should I turn into handoff deliverables? Point me to the use case/spec and (if any) its review." Wait for the reply.

### Input edge cases
- **Review present** — fold its P1/P2 findings into story notes (don't hand off known P1s silently).
- **No review** — proceed but mark "pre-review handoff — risks not yet vetted".
- **Multiple use cases** — one story (or epic + stories) per use case; UAT scenarios trace back to use-case ACs.
- **Variant present** — split per-region acceptance where behavior differs (SIEL vs SEA/US).

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask the 1-2 highest-value gaps; offer dev/QC handoff. |
| **Headless** | `mode:headless` / invoked by another skill | No questions; generate deliverables, emit the summary. |

## Language
English instructions; `lang:vi` emits deliverables in Vietnamese. Default `lang:en`.

## Interaction Method
Platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time. Skip in headless.

---

## Core Principles

1. **Stories are independently buildable** — each has a clear value statement and testable Given-When-Then ACs.
2. **UAT traces to ACs** — every UAT scenario references the use-case/story AC it verifies, so QC coverage is traceable.
3. **Carry the review forward** — open P1/P2 findings become explicit story notes, not silent omissions.
4. **Jira-ready, not Jira-pushed** — output is import-ready markdown; pushing via MCP is out of scope.
5. **Clean handoff** — dev can start `ce-plan` and QC can start `ce-test-plan` from these without re-interviewing the BA.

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

1. Parse flags; read the spec + review.
2. **Stories.** For each use case, fill `assets/jira-story-template.md`: title, value statement, description, Given-When-Then ACs, dependencies, review notes.
3. **UAT scenarios.** Fill `assets/uat-scenario-template.md`: per AC, a Given-When-Then UAT scenario incl. negative/edge + per-variant.
4. **Execution log.** Record what was handed off, to whom (dev/QC), and open items.
5. **Write.** To `docs/ba-specs/<topic>-handoff.md` (stories + UAT + log).
6. **Hand off.** Interactive: offer to fire `ce-plan`/`ce-work` (dev) and/or `ce-test-plan` (QC) via `Skill`, then `ce-ba-compound`. Headless: emit summary block.

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "tạo story" - "chuẩn bị bàn giao" - "write Jira stories" - "UAT scenarios" - "handoff to dev" - "Jira-ready" </trigger_phrases>
<manual_override> Use `/ce-ba-work [spec] [review] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ BA handoff written (headless)
File: docs/ba-specs/<topic>-handoff.md
Stories: n   UAT scenarios: n   Variant-split: <yes/no>
Open P1 carried: n   Pre-review: <yes/no>
BA handoff written
```

### Interactive
Same summary + next-step menu (→ `ce-plan` / `ce-test-plan` / `ce-ba-compound` / done), fired via `Skill`.

---

## Success Criteria

✅ Each story has a value statement + testable Given-When-Then ACs + dependencies.
✅ Every UAT scenario traces to an AC; negative/edge + per-variant scenarios included.
✅ Open P1/P2 review findings carried into story notes (or "no review" flagged).
✅ Execution log records the handoff targets and open items.
✅ Deliverables written under `docs/ba-specs/`; dev/QC next steps fired in interactive mode.
