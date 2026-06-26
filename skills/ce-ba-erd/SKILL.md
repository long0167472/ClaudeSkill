---
name: ce-ba-erd
description: "Model entities, attributes, relationships, cardinality, and data rules as an ERD with a Mermaid erDiagram and an entity dictionary. Use when the user says 'vẽ ERD', 'mô hình dữ liệu', 'data model', 'entity relationship', or ce-ba-spec dispatches ERD work. Standalone artifact skill in the BA spec stage."
argument-hint: "[analysis/requirement path or text] [lang:en|vi] [mode:headless]"
---

# ERD / Data Modeling

`ce-ba-erd` produces an entity-relationship model: a Mermaid `erDiagram`, an entity dictionary, a relationship table with cardinality, and data rules (including PII flags). Standalone artifact skill; `ce-ba-spec` dispatches `spec:erd` here, or the user invokes it directly.

**When directly invoked, always produce an ERD.** If input is thin, model what's there and flag gaps.

This skill is **self-contained**. Its template lives under its own `references/`.

**Pipeline position:** part of the spec stage — `ce-ba-analyze` → (`ce-ba-spec` →) **`ce-ba-erd`** → `ce-ba-review`.

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (analysis/requirement), **free text** (entities of interest). **Defaults:** `lang:en`, interactive.

**If no input is provided, ask** (blocking tool): "What should I model? Share the analysis/requirement or list the core entities." Wait for the reply.

### Input edge cases
- **Analysis present** — inherit the business objects + states; don't re-derive.
- **Screen specs present** — reconcile screen fields with entities (flag mismatches).
- **No anchor** — model but flag "domain assumptions labeled".

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask the 1-2 highest-value gaps one at a time. |
| **Headless** | `mode:headless` / dispatched | No questions; infer, label assumptions, write, emit summary. |

## Language
English instructions; `lang:vi` emits the ERD doc in Vietnamese. Default `lang:en`.

## Interaction Method
Platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time. Skip in headless.

---

## Core Principles

1. **Cardinality is explicit** — every relationship states 1-1 / 1-N / N-N and matches the business rule.
2. **N-N is resolved** — introduce a junction entity; never leave it dangling.
3. **Keys present** — every entity has a primary key; foreign keys identified.
4. **PII flagged** — customer fields marked for masking.
5. **Variant-aware** — region-specific entities/fields (e.g. NEFT detail for SIEL) conditioned.
6. **Carry assumptions/open-questions/risks + a quality checklist.**

---

## Workflow

1. Parse flags; read analysis/requirement; inherit business objects.
2. Fill `references/erd-template.md`: Mermaid erDiagram, entity dictionary, relationship table, data rules, PII fields.
3. Reconcile with any screen specs; resolve gaps (interactive) or label them (headless).
4. Write to `docs/ba-specs/<topic>-erd.md`.
5. Hand off → `ce-ba-review` via `Skill` (interactive) / emit summary (headless).

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "vẽ ERD" - "mô hình dữ liệu" - "data model" - "entity relationship" - "erDiagram" </trigger_phrases>
<manual_override> Use `/ce-ba-erd [analysis] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ ERD written (headless)
File: docs/ba-specs/<topic>-erd.md
Entities: n   Relationships: n   N-N resolved: yes/n-a   PII fields: n
Open questions: n   Assumptions: <count or none>
ERD written
```

### Interactive
Same summary + next-step menu (→ `ce-ba-review` / done), fired via `Skill`.

---

## Success Criteria

✅ Every entity has a PK; FKs identified; cardinality stated per relationship.
✅ N-N resolved via junction entity; data rules + PII fields listed.
✅ Mermaid erDiagram parses; screen/ERD field mismatches reconciled or flagged.
✅ Written under `docs/ba-specs/`; next step fired in interactive mode.
