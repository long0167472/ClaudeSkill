---
name: ce-ba-analyze
description: "Analyze a domain, process, and use-case shape in one pass: glossary, actor map, As-Is/To-Be process map, and a use-case list. Produces the anchor artifact every later BA skill reads. Use when the user says 'tìm hiểu domain', 'phân tích quy trình', 'analyze the domain', 'process analysis', or hands off a meeting record. Second stage of the BA compound loop."
argument-hint: "[meeting record/requirement path or text] [lang:en|vi] [mode:headless]"
---

# BA Domain & Process Analysis

`ce-ba-analyze` turns a meeting record or a rough requirement into a **structured analysis** that anchors everything downstream: a domain glossary, an actor map, an As-Is/To-Be process map (with bottlenecks, handoffs, exception paths), and a use-case list. Later skills (`ce-ba-spec`, `ce-ba-review`, `ce-ba-work`) read this anchor instead of re-deriving the domain.

**When directly invoked, always produce an analysis.** If input is thin, derive a bounded analysis and push unknowns into Open Questions — never abandon the workflow.

This skill is **self-contained**. Its question bank, process checklist, and analysis template live under its own `references/` and `assets/`. It never reads from an external method pack.

**Pipeline position:** `ce-ba-meeting` → **`ce-ba-analyze`** → `ce-ba-spec` → `ce-ba-review` → `ce-ba-compound`. This is the **anchor** stage.

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (a meeting record, requirement, or notes), and **free text** (a domain/feature description). Strip flags before reading the rest as paths/text. **Defaults:** `lang:en`, interactive.

**If no domain content is provided, ask** (blocking tool): "What domain or feature should I analyze? Share the meeting record / requirement, or describe the area." Wait for the reply.

### Input edge cases
- **Meeting record input** — inherit its business objects/terms as the glossary seed and its open questions as analysis gaps.
- **Thin description** — produce a skeleton glossary + actor map, and list missing facts (actors, rules, region) as Open Questions rather than inventing them.
- **Regional-variant domain** (SIEL India vs SEA/US) — name the variant explicitly in the process map; do not assume one region covers all.
- **Knowledge reuse** — consult prior knowledge first: dispatch `ce-ba-knowledge-base-researcher` (prior domain rules/conventions in `docs/ba-knowledge/`) and `ce-ba-past-work-researcher` (similar prior analyses/specs). Both are read-only and return text; inherit what applies and reconcile any flagged duplication.

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask the analysis questions one at a time (use the question bank). |
| **Headless** | `mode:headless` / invoked by another skill | No blocking questions; infer from input, label assumptions, write the analysis, emit the summary. |

## Language
Instructions are English; `lang:vi` emits the analysis in Vietnamese. Default `lang:en`.

## Interaction Method
Use the platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list only if unavailable/errors. One question at a time, single-select when natural. Skip in headless mode.

---

## Core Principles

1. **Anchor for the loop** — this artifact is the shared source of truth; make the glossary, actors, and process explicit enough that later skills don't re-derive them.
2. **Layered, not mixed** — keep domain (glossary/actors), process (flow), and use-case shape in separate sections so documents don't blur tiers.
3. **As-Is before To-Be** — describe the current flow honestly (bottlenecks, handoffs, exceptions) before proposing the target flow.
4. **Variant-aware** — every regional/user-type/config variant is named with its difference, not flattened.
5. **Gaps are explicit** — missing facts become Open Questions, never silent assumptions.
6. **Inherit prior knowledge** — consult `docs/ba-knowledge/` (via research agent when available) and reuse established rules/conventions.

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

1. **Parse & seed.** Strip flags; read input. Seed the glossary/actors from a meeting record if present. Dispatch the research agents (`ce-ba-knowledge-base-researcher`, `ce-ba-past-work-researcher`) and fold their text findings into the seed before discovery.
2. **Domain discovery.** Build the glossary (term → meaning), actor map (actor → goal/responsibility), and object/entity list. Use `references/domain-question-bank.md` to drive interactive questions.
3. **Process analysis.** Map As-Is flow, then To-Be; mark bottlenecks, handoffs, exception/alternate paths. Use `references/process-analysis-checklist.md`.
4. **Use-case shaping.** Derive a use-case list (actor + goal + trigger) — names and one-line goals only; detailed flows are `ce-ba-spec`'s job.
5. **Write the anchor.** Fill `assets/domain-analysis-template.md`; write to `docs/ba-analysis/<topic>-analysis.md` with assumptions, open questions, risks, and the quality checklist.
6. **Hand off.** Interactive: offer next step (→ `ce-ba-spec`) via `Skill`. Headless: emit the summary block.

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "tìm hiểu domain" - "phân tích quy trình" - "analyze the domain" - "process analysis" - "domain discovery" - "as-is to-be" </trigger_phrases>
<manual_override> Use `/ce-ba-analyze [meeting record|requirement] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ BA analysis written (headless)
File: docs/ba-analysis/<topic>-analysis.md
Glossary: n terms   Actors: n   Use cases: n   Variants: <list or none>
Open questions: n   Assumptions: <count or none>
BA analysis written
```

### Interactive
Same summary + next-step menu (→ `ce-ba-spec` / done), fired via `Skill`.

---

## Success Criteria

✅ Glossary, actor map, As-Is/To-Be process map, and use-case list are all present and in separate sections.
✅ Bottlenecks, handoffs, and exception paths named in the process map.
✅ Each variant (region/user-type/config) named with its difference (or N/A).
✅ Use-case list has actor + goal + trigger per item (no detailed flows — that's `ce-ba-spec`).
✅ Open questions capture every missing fact; assumptions labeled.
✅ Analysis written under `docs/ba-analysis/`; next step fired in interactive mode.
