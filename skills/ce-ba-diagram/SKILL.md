---
name: ce-ba-diagram
description: "Generate a Sequence or Activity diagram (Mermaid) from a requirement, use case, or process — with a prose explanation, branch coverage, and assumptions. Use when the user says 'sequence diagram', 'activity diagram', 'vẽ sơ đồ tuần tự', 'flow diagram', or ce-ba-spec dispatches diagram work. Standalone artifact skill in the BA spec stage."
argument-hint: "[seq|activity] [use-case/process path or text] [lang:en|vi] [mode:headless]"
---

# Diagram Generation

`ce-ba-diagram` turns a requirement, use case, or process into a Mermaid **sequence** or **activity** diagram, paired with a prose explanation (a diagram alone is not a spec). Standalone artifact skill; `ce-ba-spec` dispatches `spec:diagram` here, or the user invokes it directly.

**When directly invoked, always produce a diagram + explanation.** If input is thin, diagram what's there and flag gaps.

This skill is **self-contained**. Its Mermaid patterns live under its own `references/`.

**Pipeline position:** part of the spec stage — `ce-ba-analyze` → (`ce-ba-spec` →) **`ce-ba-diagram`** → `ce-ba-review`.

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **diagram-type hint** (`seq` | `sequence` | `activity`), other **flags** (`lang:`, `mode:headless`), **paths** (use case/process), **free text**. **Defaults:** `lang:en`, interactive; infer type from input if not given (multi-actor interaction → sequence; single-actor workflow → activity).

**If no input is provided, ask** (blocking tool): "What should I diagram, and sequence or activity? Share the use case/process." Wait for the reply.

### Input edge cases
- **Use case present** — derive the sequence/activity from its flows; include alternative/exception branches.
- **Both interaction and workflow** — offer both diagrams (sequence + activity) rather than cramming one.
- **No branches in input** — still ask "what happens on failure?" and add the branch, or flag its absence.

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Confirm diagram type if unclear; ask the 1-2 highest-value gaps. |
| **Headless** | `mode:headless` / dispatched | No questions; infer type + branches, label assumptions, write, emit summary. |

## Language
English instructions; `lang:vi` emits the explanation in Vietnamese (Mermaid labels may stay English). Default `lang:en`.

## Interaction Method
Platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time. Skip in headless.

---

## Core Principles

1. **Branches, not just happy path** — every diagram includes failure/alternate branches (`alt`/`opt` or decision diamonds).
2. **Valid Mermaid** — the fenced block must parse.
3. **Explanation required** — prose explanation + actors + key branches + variant accompany the diagram.
4. **Right diagram for the shape** — sequence for cross-actor interaction, activity for single-actor workflow.
5. **Carry assumptions/open-questions/risks.**

---

## Workflow

1. Parse flags; read use case/process; choose diagram type.
2. Build the diagram from `references/diagram-mermaid-patterns.md`; include branches.
3. Write the explanation block; resolve gaps (interactive) or label them (headless).
4. Write to `docs/ba-specs/<topic>-diagram.md`.
5. Hand off → `ce-ba-review` via `Skill` (interactive) / emit summary (headless).

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "sequence diagram" - "activity diagram" - "vẽ sơ đồ tuần tự" - "flow diagram" - "diagram this flow" </trigger_phrases>
<manual_override> Use `/ce-ba-diagram [seq|activity] [use case] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ Diagram written (headless)
File: docs/ba-specs/<topic>-diagram.md
Type: <sequence|activity>   Branches: n   Variant: <list or none>
Mermaid valid: yes   Assumptions: <count or none>
Diagram written
```

### Interactive
Same summary + next-step menu (→ `ce-ba-review` / done), fired via `Skill`.

---

## Success Criteria

✅ Correct diagram type for the shape; Mermaid parses.
✅ Failure/alternate branches present (not just happy path).
✅ Prose explanation + actors + key branches + variant accompany the diagram.
✅ Written under `docs/ba-specs/`; next step fired in interactive mode.
