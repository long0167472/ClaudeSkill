---
name: ce-ba-screen-spec
description: "Describe a screen at build-ready detail: purpose, fields (type/required/validation/error messages), states, permissions, and actions. Use when the user says 'mô tả màn hình', 'screen spec', 'thiết kế màn hình', 'UI spec', or ce-ba-spec dispatches screen work. Standalone artifact skill in the BA spec stage."
argument-hint: "[analysis/use-case path or text] [lang:en|vi] [mode:headless]"
---

# Screen Specification

`ce-ba-screen-spec` produces a build-ready screen description for dev/test/design. Standalone artifact skill; `ce-ba-spec` dispatches `spec:screen` here, or the user invokes it directly.

**When directly invoked, always produce a screen spec.** If input is thin, spec what's there and flag gaps.

This skill is **self-contained**. Its template lives under its own `references/`.

**Pipeline position:** part of the spec stage — `ce-ba-analyze` → (`ce-ba-spec` →) **`ce-ba-screen-spec`** → `ce-ba-review`.

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (analysis/use case), **free text** (screen name/purpose). **Defaults:** `lang:en`, interactive.

**If no input is provided, ask** (blocking tool): "Which screen should I spec? Share the use case/analysis or name the screen + its purpose." Wait for the reply.

### Input edge cases
- **Use case present** — derive fields/actions from the flow; tie actions to use-case steps.
- **ERD present** — reconcile fields with entities (flag fields with no data home).
- **Permission-sensitive screen** — enumerate role differences (e.g. PII unmasking permission).

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask the 1-2 highest-value gaps one at a time. |
| **Headless** | `mode:headless` / dispatched | No questions; infer, label assumptions, write, emit summary. |

## Language
English instructions; `lang:vi` emits the screen spec in Vietnamese. Default `lang:en`.

## Interaction Method
Platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time. Skip in headless.

---

## Core Principles

1. **Build-ready** — a dev can build and a tester can derive cases from this alone.
2. **Every field is fully specified** — type, required, default, validation, exact error message.
3. **All states covered** — loading / empty / populated / error; per-field enabled/disabled/readonly.
4. **Permissions enumerated** — what changes by role; PII fields masked.
5. **Actions are concrete** — each has a trigger, precondition, and result/next screen.
6. **Carry assumptions/open-questions/risks + a quality checklist.**

---

## Workflow

1. Parse flags; read use case/analysis; inherit actors and flow.
2. Fill `references/screen-spec-template.md`: purpose, layout, fields, states, actions, validation.
3. Reconcile with ERD; resolve gaps (interactive) or label them (headless).
4. Write to `docs/ba-specs/<topic>-screen.md`.
5. Hand off → `ce-ba-review` via `Skill` (interactive) / emit summary (headless).

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "mô tả màn hình" - "screen spec" - "thiết kế màn hình" - "UI spec" - "spec the screen" </trigger_phrases>
<manual_override> Use `/ce-ba-screen-spec [use case|analysis] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ Screen spec written (headless)
File: docs/ba-specs/<topic>-screen.md
Fields: n   States: covered   Actions: n   PII fields: n
Open questions: n   Assumptions: <count or none>
Screen spec written
```

### Interactive
Same summary + next-step menu (→ `ce-ba-review` / done), fired via `Skill`.

---

## Success Criteria

✅ Every field has type, required, validation, and exact error message.
✅ All states covered (loading/empty/populated/error); permission/role differences described; PII masked.
✅ Each action has a precondition + result; reconciled with the ERD or mismatches flagged.
✅ Written under `docs/ba-specs/`; next step fired in interactive mode.
