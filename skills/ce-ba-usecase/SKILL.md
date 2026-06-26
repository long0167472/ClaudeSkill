---
name: ce-ba-usecase
description: "Model a detailed use case: actor, user goal, trigger, main flow, alternative and exception flows, business rules, and Given-When-Then acceptance criteria. Use when the user says 'viết use case', 'use case chi tiết', 'model the use case', or ce-ba-spec dispatches use-case work. Standalone artifact skill in the BA spec stage."
argument-hint: "[analysis/requirement path or text] [lang:en|vi] [mode:headless]"
---

# Use Case Modeling

`ce-ba-usecase` produces one detailed, build-ready use case. It is a standalone artifact skill; `ce-ba-spec` dispatches `spec:usecase` work here, or the user invokes it directly.

**When directly invoked, always produce a use case.** If input is thin, generate from what's there and flag gaps.

This skill is **self-contained**. Its template lives under its own `references/`.

**Pipeline position:** part of the spec stage — `ce-ba-analyze` → (`ce-ba-spec` →) **`ce-ba-usecase`** → `ce-ba-review`.

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (analysis/requirement), **free text** (which use case / actor goal). **Defaults:** `lang:en`, interactive.

**If no input is provided, ask** (blocking tool): "Which use case should I model? Share the analysis/requirement or name the actor + goal." Wait for the reply.

### Input edge cases
- **Analysis present** — inherit actor map + glossary + the matching use-case-list entry; don't re-derive.
- **No analysis** — generate but flag "no anchor analysis — domain assumptions labeled".
- **Multiple use cases requested** — one file per use case; don't merge.

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask the 1-2 highest-value gaps one at a time. |
| **Headless** | `mode:headless` / dispatched | No questions; infer, label assumptions, write, emit summary. |

## Language
English instructions; `lang:vi` emits the use case in Vietnamese. Default `lang:en`.

## Interaction Method
Platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time. Skip in headless.

---

## Core Principles

1. **Actor-action / system-response** — the main flow reads as paired steps.
2. **Failure is part of the spec** — alternative + exception flows cover realistic failure points, not just the happy path.
3. **Testable acceptance** — ACs are Given-When-Then so `ce-ba-work` lifts them into UAT and QC traces them.
4. **Variant-aware** — name region/user-type differences.
5. **Carry assumptions/open-questions/risks + a quality checklist.**

---

## Workflow

1. Parse flags; read analysis/requirement; inherit actors/glossary.
2. Fill `references/usecase-template.md`: actor(s), goal, trigger, pre/postconditions, main flow, alternative flows, exception flows, business rules, ACs.
3. Resolve gaps (interactive) or label them (headless).
4. Write to `docs/ba-specs/<topic>-usecase.md`.
5. Hand off → `ce-ba-review` via `Skill` (interactive) / emit summary (headless).

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "viết use case" - "use case chi tiết" - "model the use case" - "use case for" </trigger_phrases>
<manual_override> Use `/ce-ba-usecase [analysis] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ Use case written (headless)
File: docs/ba-specs/<topic>-usecase.md
Flows: main + alt:n + exception:n   ACs: n   Variant: <list or none>
Open questions: n   Assumptions: <count or none>
Use case written
```

### Interactive
Same summary + next-step menu (→ `ce-ba-review` / done), fired via `Skill`.

---

## Success Criteria

✅ Main flow as actor-action/system-response; ≥1 alternative and ≥1 exception flow considered.
✅ Each AC is Given-When-Then (testable); business rules referenced; variant named (or N/A).
✅ Pre/postconditions stated; assumptions/open-questions/risks present.
✅ Written under `docs/ba-specs/`; next step fired in interactive mode.
