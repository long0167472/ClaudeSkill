---
name: ce-ba-compound
description: "Capture durable BA knowledge from a session — domain rules, conventions, stakeholder preferences, recurring requirement ambiguity — into a searchable local store so the next analysis and spec inherit it. Use when the user says 'compound the BA learnings', 'lưu lại kiến thức nghiệp vụ', 'save what we learned', or finishes a BA cycle. This is business/domain knowledge, distinct from ce-compound (dev solutions) and ce-test-compound (QC process). Final stage of the BA compound loop."
argument-hint: "[feature/cycle name] [BA artifact paths] [lang:en|vi] [mode:headless]"
---

# Compound BA Knowledge

`ce-ba-compound` turns a finished (or in-progress) BA cycle into durable **business knowledge**: the domain rules, conventions, stakeholder preferences, and recurring requirement ambiguities worth carrying to the next cycle. It writes them into `docs/ba-knowledge/` so `ce-ba-analyze` and `ce-ba-spec` (via the knowledge research agent) inherit them instead of re-deriving the domain.

**When directly invoked, always capture at least one learning** (or state honestly that the cycle produced none worth recording).

This skill is **self-contained**. Its knowledge schema and template live under its own `references/` and `assets/`. It never reads from an external method pack.

**Pipeline position:** terminal stage after `ce-ba-review` / `ce-ba-work`. It reads BA artifacts and writes learnings; it does not change specs.

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (meeting record, analysis, specs, review), **free text** (feature/cycle name). **Defaults:** `lang:en`, interactive.

**If no artefacts/cycle is identified, ask** (blocking tool): "Which BA cycle should I compound? Name the feature and point me to the analysis, specs, and review (whatever exists)." Wait for the reply.

### Input edge cases
- **Only conversation, no artefact files** — synthesize from the conversation; record it, noting evidence is conversational.
- **A review exists** — its P1/P2 findings and confidence gaps are prime learning material (recurring ambiguity, missing-rule patterns).
- **A code fix surfaced** — that learning belongs in `ce-compound` (`docs/solutions/`); cross-reference, don't duplicate.
- **A QC/testing learning surfaced** — that belongs in `ce-test-compound` (`docs/test-learnings/`); cross-reference, don't duplicate.
- **An existing learning covers the same area** — update it rather than create a near-duplicate (Phase 4).

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask the gathering questions one at a time. |
| **Headless** | `mode:headless` / invoked by another skill | No questions; synthesize from artefacts + conversation, write the learning, emit the summary. |

## Language
Instructions are English; `lang:vi` emits the learning doc in Vietnamese. Default `lang:en`.

## Interaction Method
Use the platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time. Skip in headless mode.

---

## Core Principles

1. **Business knowledge only** — domain rules, conventions, stakeholder preferences, recurring ambiguity. Route code learnings to `ce-compound` and QC learnings to `ce-test-compound`.
2. **Reusable, scoped** — every learning states when it applies (region/actor/module); name the boundary, don't over-generalize.
3. **Update over duplicate** — check `docs/ba-knowledge/INDEX.md` first; update an existing learning instead of near-duplicating.
4. **Searchable** — frontmatter (domain, category, tags) + INDEX row so the research agent can retrieve it.
5. **Honest** — if nothing durable emerged, say so; don't manufacture learnings.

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

1. **Gather.** Read the named artefacts (meeting/analysis/spec/review) + conversation. Identify candidate learnings.
2. **Classify & route.** For each candidate pick a category (`references/ba-knowledge-schema.md`). Send code learnings to `ce-compound`, QC learnings to `ce-test-compound`; keep business knowledge here.
3. **Check for existing.** Search `docs/ba-knowledge/INDEX.md` for the same domain+category. If found, plan an update.
4. **Write 1-3 learnings.** Use `assets/ba-knowledge-template.md`; each has What / When it applies / How to apply / Source. Write to `docs/ba-knowledge/<slug>.md` (or update existing).
5. **Update INDEX.** Add/refresh the row in `docs/ba-knowledge/INDEX.md` (seed from `assets/ba-knowledge-index-template.md` if absent). Mark superseded/stale learnings in the Status column.
6. **Summarize.** Interactive: confirm + offer to end the loop. Headless: emit the summary block.

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "compound the BA learnings" - "lưu lại kiến thức nghiệp vụ" - "save what we learned" - "capture BA knowledge" - "ghi nhận domain rule" </trigger_phrases>
<manual_override> Use `/ce-ba-compound [cycle name] [artefacts] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ BA knowledge captured (headless)
Files: docs/ba-knowledge/<slug>.md (+ INDEX updated)
Learnings: n   Categories: <list>   Updated existing: <count>
Routed elsewhere: <ce-compound / ce-test-compound refs or none>
BA knowledge captured
```

### Interactive
Same summary + confirmation that the loop is complete, fired via `Skill` if continuing.

---

## Success Criteria

✅ 1-3 durable learnings captured (or an honest "none worth recording").
✅ Each learning has domain/category/tags frontmatter, a clear scope (when it applies), and a reusable how-to.
✅ INDEX updated; existing learnings updated rather than duplicated; stale ones marked.
✅ Code/QC learnings routed to `ce-compound` / `ce-test-compound`, not duplicated here.
✅ Learnings written under `docs/ba-knowledge/`; retrievable by the knowledge research agent.
