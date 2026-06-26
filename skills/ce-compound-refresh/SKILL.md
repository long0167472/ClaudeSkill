---
name: ce-compound-refresh
description: Consolidate the per-cycle compound learnings of Dev (docs/solutions/), BA (docs/ba-knowledge/), and QC (docs/test-learnings/) and propagate the durable knowledge BACK INTO context/ — the project's canonical source of truth. Reads the three compound folders, maps each learning to the right context doc, folds it into the canonical voice (update / add / consolidate / supersede), syncs the relevant INDEX.md, and records what was propagated. Run when a requirement's release is complete. Use when the user asks to "consolidate the compound into context", "update context from learnings", "refresh the context", or at the close of a release.
argument-hint: "[optional: requirement/release id, store (solutions|ba-knowledge|test-learnings|all), or keyword] [mode:headless]"
---

# Compound Refresh — Propagate Learnings into Context

The three compound stores are the **inbox** of knowledge captured during a cycle. `context/` is the **canonical source of truth** (architecture, features, services, client-rules, standards, known-issues, testing). This skill processes the inbox into the canonical base: it reads what Dev/BA/QC learned this cycle and **updates `context/` so the durable parts live where the whole org looks**, then records what was propagated so nothing is folded in twice.

**Direction is one-way by default:** compound stores → `context/`. The compound capture skills (`ce-compound`, `ce-ba-compound`, `ce-test-compound`) *add* per-cycle learnings; this skill *consolidates* them upward into the canonical context.

**Primary trigger: release of a requirement.** After the three capture skills have run for the shipped requirement, run this once to fold the new, durable knowledge into `context/`.

## Sources → Target

| Source store | Owner | What it holds | Typical context target |
|--------------|-------|---------------|--------------------------------|
| `docs/ba-knowledge/` | BA | domain-rule · convention · stakeholder-pref · recurring-ambiguity · actor-object-map · process-note | `context/client-rules/` (rules), `context/features/` (behavior/flows), `context/regions.md` or variant docs |
| `docs/solutions/` | Dev | solution learnings · patterns · bug-fixes · technical decisions | `context/services/` (service behavior), `context/standards/` (conventions), `context/known-issues/` (bugs/workarounds), `context/architecture/` |
| `docs/test-learnings/` | QC | coverage-gap · recurring-bug-pattern · fragile-area · process-improvement · tooling · ambiguous-requirement | `context/testing/` (strategy/coverage), `context/known-issues/` (recurring bugs/fragile areas) |

The table is the default routing — use judgment. A single learning may touch more than one target; a learning may have no durable home (cycle-specific noise) and should stay in its store, not be forced into the context.

## What "propagate" means

Folding a learning into `context/` is **synthesis, not copy-paste**. Rewrite it in the canonical doc's voice, at the right altitude (a durable rule/behavior, not an incident log), and merge it with what is already there. Five outcomes per target section:

| Outcome | When | Action on the context doc |
|---------|------|-----------------------------------|
| **Add** | The knowledge is new to the context | Add a section/bullet/row in the most relevant existing doc (preferred), or a new doc only when nothing fits |
| **Update** | The context already covers this but the learning sharpens/corrects it | Edit the existing section to reflect the new truth |
| **Consolidate** | Several learnings (or a learning + existing text) cover the same ground | Merge into one canonical statement; archive any context doc that is fully subsumed and removed |
| **Supersede** | The learning shows existing context is now wrong | Archive the old context doc (or section snapshot) to `context/archived/` before replacing; cross-reference archived ↔ new |
| **Skip** | Cycle-specific, too granular, or already fully captured | No context edit; leave the learning in its store |

After any Add/Update/Consolidate/Supersede that creates or moves a doc, **sync the matching `INDEX.md`** (subfolder index and, when a new doc is added, the relevant root index).

## Propagation tracking (don't fold twice)

Each compound learning carries a propagation stamp once folded in:

```yaml
propagated_to: "context/client-rules/refund-rules.md#neft"   # target path (+ anchor)
propagated_date: "YYYY-MM-DD"
```

On each run, **prefer learnings without a `propagated_to` stamp** (new since last refresh). A learning already propagated is re-examined only if its source content changed after `propagated_date`. This makes the skill safe to run every release without re-importing old knowledge.

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Confirm target choices and any contradiction with existing context, one question at a time. |
| **Headless** | `mode:headless` / invoked by another skill | No questions. Apply unambiguous Add/Update/Consolidate; for contradictions or ambiguous targets, leave a clearly-marked recommendation in the report instead of editing. |

## Interaction Method

Use the platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time, single-select when natural. Skip in headless mode.

## Language

Match the language of the target `context/` docs (this project's context is largely English; mirror each doc's own language). The skill's own questions/report follow the user's language.

---

## Archive Format

When a **Supersede** or **Consolidate** action removes or fully replaces content in `context/`, save a snapshot to `context/archived/` **before** making the change. This preserves the history of what each context doc said at each point in time — critical for tracing when a business rule or architectural decision changed.

### File naming

```
context/archived/YYYY-MM-DD_<original-filename>.md
```

Example: `context/client-rules/leave-policy.md` superseded on 2026-06-10 → `context/archived/2026-06-10_leave-policy.md`.

**Section-level supersede:** When only a section (not a whole doc) is replaced, extract the stale section and save it as `context/archived/YYYY-MM-DD_<docname>-<section-slug>.md` rather than archiving the whole doc.

### Archived doc frontmatter additions

Append these fields to the archived copy's existing frontmatter:

```yaml
archived_date: YYYY-MM-DD
archived_reason: superseded | consolidated
superseded_by: <relative path to the updated/successor doc>
```

### Archived doc header note

Insert immediately after the frontmatter:

```markdown
> **Archived on YYYY-MM-DD.** This content was [superseded by / consolidated into] [Title](relative/path/to/current-doc.md).
> For current guidance, see the link above.
```

### Cross-reference in the updated/successor doc

Add or update a `## History` section at the bottom of the doc that received the new content:

```markdown
## History
- **YYYY-MM-DD** — [Brief description of what changed]. See [archived version](../../context/archived/YYYY-MM-DD_filename.md) for prior content.
```

Also add `previous_versions` to its frontmatter:

```yaml
previous_versions:
  - context/archived/YYYY-MM-DD_<filename>.md
```

### When NOT to archive

- **Add** outcome — no existing content is removed; no archive needed.
- **Update** outcome — cosmetic/sharpening edits; the substance is preserved in-place. No archive needed.
- **Skip** — nothing is written; nothing is archived.

## Core Rules

1. **One-way, upward.** Read compound stores; write `context/`. Do not rewrite the source learnings except to add the propagation stamp.
2. **Synthesize, don't dump.** Fold into the canonical doc's voice and altitude — durable rules/behavior, not incident logs. Strip cycle-specific detail.
3. **Prefer the existing doc.** Add a line/section to the closest existing `context/` doc before creating a new file. New docs are a last resort and always get an INDEX row.
4. **Contradictions are the highest-value find.** When a new learning conflicts with existing context, surface it (interactive: ask which is right; headless: flag in report) — do not silently overwrite canonical truth.
5. **Don't fold twice.** Respect the `propagated_to` stamp; re-process only changed sources.
6. **Honor governance.** If `context/GOVERNANCE.md` defines how context docs are structured/owned, follow it.
7. **Index sync is mandatory.** Any doc added/renamed/removed → update the matching `INDEX.md` in the same pass.
8. **Skip is legitimate.** Cycle-specific noise stays in its store; not every learning belongs in the canonical context.

## Workflow

### Phase 0: Scope

Resolve scope from `$ARGUMENTS`:
- A **requirement/release id** or keyword → process only learnings related to that (match on frontmatter/source/tags/content).
- A **store name** (`solutions`/`ba-knowledge`/`test-learnings`) → only that source; default/`all` → all three.
- No hint → process all **un-propagated** learnings across the three stores.

Read `context/GOVERNANCE.md` and `context/INDEX.md` (and subfolder indexes) to learn the canonical structure before mapping.

### Phase 1: Gather Learnings

Discover candidate learnings under the in-scope source folders (exclude `README.md`, `_archived/`). For each, read its content and frontmatter; note category, source artifact, and whether it has a `propagated_to` stamp. Prefer un-propagated learnings (and changed-since-propagated ones). Group by likely target area.

### Phase 2: Map & Synthesize

For each learning (or group landing in the same target):
1. **Pick the target** context doc using the Sources→Target table + judgment + the actual context structure. Prefer an existing doc/section.
2. **Read the target** doc to see what it already says.
3. **Classify the outcome** (Add / Update / Consolidate / Supersede / Skip).
4. **Draft the canonical text** — synthesized, in the doc's voice, at durable altitude. Note any contradiction with existing context.

Investigation depth scales with the learning's reach (a single bug-fix note vs a domain rule that touches several features).

### Phase 3: Apply to context

Execute each non-Skip outcome on the target doc. Read `references/per-action-flows.md` for the Add/Update/Consolidate/Supersede(Replace) mechanics (they describe doc-editing flows; apply them to `context/` docs). After each, **sync the relevant `INDEX.md`**. Keep edits minimal and on-voice — no churn for cosmetics.

### Phase 4: Stamp Propagation

For every learning folded in, add `propagated_to` + `propagated_date` to its source frontmatter so the next run skips it. Do **not** delete source learnings by default — they remain the dated record of *when/why* the knowledge entered the context. Only remove a source learning if it is now fully and verbatim captured AND the user/governance prefers a lean store.

### Phase 5: Report & Commit

Print the report (below), then handle the commit (branch/commit/PR per the repo's state; stage only the files this run changed — `context/` docs, their indexes, and the stamped source learnings).

## Output Format

**Print the full report as markdown.** Structure:

```text
Compound → Context Refresh
==================================
Scope: <requirement/release or "all un-propagated">
Sources read: ba-knowledge: A · solutions: B · test-learnings: C
Propagated: P   Updated context docs: U   New context docs: N
Archived: A   Indexes synced: <list>   Skipped (cycle-specific): S   Contradictions flagged: X
```

Then, grouped **by source store**, for every learning processed:
- learning path · category
- outcome (Add/Update/Consolidate/Supersede/Skip)
- target `context/` doc (+ section/anchor)
- one line on what was folded in (or why skipped)
- contradiction note, if any

In **headless** mode, split into **Applied** (edits written) and **Recommended** (contradictions / ambiguous targets a human must resolve), so the report is a self-contained work plan.

## Relationship to the compound skills

- `ce-compound` (Dev) / `ce-ba-compound` (BA) / `ce-test-compound` (QC) **capture** per-cycle learnings into their own store.
- `ce-compound-refresh` **consolidates** those learnings **upward into `context/`** at release, so the canonical context stays current and the whole org (and fresh agent sessions) reads one source of truth.
- Capture = add to the inbox; refresh = process the inbox into the canonical base.

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "consolidate the compound into context" - "update context from learnings" - "refresh the context" - "tổng hợp compound vào context" - "cập nhật context từ learning" </trigger_phrases>
<manual_override> Use `/ce-compound-refresh [requirement|store|keyword] [mode:headless]` to run directly. </manual_override>
</auto_invoke>

## Success Criteria

✅ All in-scope, un-propagated learnings from the three stores are read and routed (folded or explicitly skipped).
✅ Durable knowledge is synthesized into the right `context/` doc — existing doc preferred, new doc only when nothing fits.
✅ Contradictions with existing context are surfaced, not silently overwritten.
✅ Affected `INDEX.md` files are synced; new docs are indexed.
✅ Every folded learning is stamped `propagated_to` + `propagated_date`; the run is safe to repeat.
✅ Report lists per-source outcomes; headless splits Applied vs Recommended.
