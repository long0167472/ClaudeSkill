---
name: ce-ba-spec
description: "Generate the right BA artifact from an analysis: use case, screen spec, ERD, sequence/activity diagram, or BRD/PRD/SRS. Picks the artifact by work-type and produces a build-ready spec. Use when the user says 'viết use case', 'mô tả màn hình', 'vẽ ERD', 'sequence diagram', 'write the spec', or hands off an analysis from ce-ba-analyze. Third stage of the BA compound loop."
argument-hint: "[spec:usecase|screen|erd|diagram|brd] [analysis path or text] [lang:en|vi] [mode:headless]"
---

# BA Spec Generation

`ce-ba-spec` is the **dispatcher** of the spec stage: it recognizes the work-type and routes to the matching standalone artifact skill — `ce-ba-usecase`, `ce-ba-screen-spec`, `ce-ba-erd`, or `ce-ba-diagram`. BRD/PRD/SRS documents it generates in-place from its own template. Use it when you don't want to remember which artifact skill to call; call the artifact skill directly when you already know.

**When directly invoked, always produce (or dispatch to produce) an artifact.** If the work-type is unclear, ask which one; if input is thin, generate from what's there and flag gaps — never abandon the workflow.

This skill is **self-contained** for the routing logic + BRD/PRD/SRS template. Dispatched artifact skills are themselves self-contained. It never reads from an external method pack.

**Pipeline position:** `ce-ba-analyze` → **`ce-ba-spec`** → `ce-ba-review` → (`ce-ba-work`) → `ce-ba-compound`.

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **work-type flag** (`spec:usecase` | `spec:screen` | `spec:erd` | `spec:diagram` | `spec:brd`), other **flags** (`lang:`, `mode:headless`), **paths** (an analysis or requirement), and **free text**. Strip flags before reading the rest as paths/text. **Defaults:** `lang:en`, interactive; if no `spec:` flag, infer the work-type from the request or ask.

### Work-type → route
| Flag | Artifact | Routes to |
|---|---|---|
| `spec:usecase` | Use case | `Skill` → `ce-ba-usecase` |
| `spec:screen` | Screen specification | `Skill` → `ce-ba-screen-spec` |
| `spec:erd` | Entity-Relationship Diagram | `Skill` → `ce-ba-erd` |
| `spec:diagram` | Sequence / Activity (Mermaid) | `Skill` → `ce-ba-diagram` |
| `spec:brd` | BRD / PRD / SRS | in-place from `references/brd-prd-srs-templates.md` |

When dispatching, pass the analysis/requirement path, the `lang:` flag, and `mode:` through to the target skill unchanged, so the call signature the BA used (`ce-ba-spec spec:usecase <path>`) produces the same artifact as calling `ce-ba-usecase <path>` directly.

### Input edge cases
- **No work-type given** — infer from wording ("màn hình"→screen, "trả về/quan hệ"→erd, "luồng"→diagram); if still ambiguous, ask which artifact (single-select).
- **Analysis present** — inherit glossary/actors/use-case list; don't re-derive the domain.
- **No analysis, only requirement** — generate the artifact but flag "no anchor analysis — domain assumptions labeled".
- **Multiple artifacts requested** — generate each as a separate file; don't merge a use case and an ERD into one document.
- **Prior knowledge** — before generating BRD/PRD/SRS in-place, dispatch `ce-ba-knowledge-base-researcher` (read-only) to reuse established conventions from `docs/ba-knowledge/`. Dispatched artifact skills run their own consult.

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Confirm work-type if unclear; ask targeted gaps one at a time. |
| **Headless** | `mode:headless` / invoked by another skill | No questions; infer work-type + content, label assumptions, write the artifact, emit the summary. |

## Language
Instructions are English; `lang:vi` emits the artifact in Vietnamese. Default `lang:en`.

## Interaction Method
Use the platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list only if unavailable/errors. One question at a time, single-select when natural. Skip in headless mode.

---

## Core Principles

1. **Right artifact for the work-type** — don't force a use case when a screen spec is needed; route to the skill that fits.
2. **Routing is transparent** — dispatching to `ce-ba-usecase`/`erd`/`screen-spec`/`diagram` must not change the artifact vs calling that skill directly; pass flags through unchanged.
3. **One tier per document** — a use case is behavior; a screen spec is UI; an ERD is data. Keep them in separate files.
4. **BRD/PRD/SRS in-place** — these multi-section documents are generated here from `references/brd-prd-srs-templates.md`, not dispatched.
5. **Every artifact carries assumptions/open-questions/risks + a quality checklist** (enforced by the target skill or, for BRD/PRD/SRS, here).
6. **Variant-aware** — name regional/user-type differences.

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

1. **Resolve work-type.** From `spec:` flag, wording, or a single-select question.
2. **Route or generate.**
   - For usecase / screen / erd / diagram: `Skill`-invoke the matching artifact skill (`ce-ba-usecase`, `ce-ba-screen-spec`, `ce-ba-erd`, `ce-ba-diagram`), passing the analysis path + `lang:`/`mode:` flags unchanged. That skill writes `docs/ba-specs/` and fires its own next step.
   - For brd: generate in-place from `references/brd-prd-srs-templates.md`; keep PII masked; name variants; write to `docs/ba-specs/<topic>-<brd|prd|srs>.md`; then hand off (→ `ce-ba-review`) via `Skill`.
3. **Multiple work-types.** Dispatch/generate each separately; never merge a use case and an ERD into one file.

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "viết use case" - "mô tả màn hình" - "vẽ ERD" - "sequence diagram" - "activity diagram" - "write the spec" - "screen spec" </trigger_phrases>
<manual_override> Use `/ce-ba-spec spec:<type> [analysis] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ BA spec written (headless)
File: docs/ba-specs/<topic>-<type>.md
Work-type: <usecase|screen|erd|diagram|brd>
Anchor: <analysis path or "none — assumptions labeled">
Open questions: n   Assumptions: <count or none>   Variants: <list or none>
BA spec written
```

### Interactive
Same summary + next-step menu (→ `ce-ba-review` / done), fired via `Skill`.

---

## Success Criteria

✅ Correct artifact generated for the requested/ inferred work-type.
✅ Artifact is build-ready (use case has actor/main+alt/exception/AC; screen spec has fields/states/validation/actions; ERD has entities/attrs/relationships/cardinality + dictionary; diagram is valid Mermaid + explanation).
✅ Anchor analysis inherited (glossary/actors) or absence flagged.
✅ Variants named; PII masked; assumptions/open-questions/risks present.
✅ Artifact written under `docs/ba-specs/`; next step fired in interactive mode.
