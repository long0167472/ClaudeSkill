---
name: ce-ba-review
description: "Review a BA artifact (use case, screen spec, ERD, BRD/PRD/SRS, analysis) through five BA-specific lenses — requirement clarity, process consistency, data model, technical handoff, UAT testability — and produce a P1/P2/P3 finding report plus a confidence gut-check. Use when the user says 'review the spec', 'rà soát use case', 'review this BA doc', or hands off an artifact from ce-ba-spec. Fourth stage of the BA compound loop."
argument-hint: "[artifact path] [lang:en|vi] [mode:headless]"
---

# BA Artifact Review

`ce-ba-review` runs **five BA-specific review lenses in parallel** over a BA artifact and consolidates their findings into a single P1/P2/P3 report, plus a confidence gut-check (what's solid, what's shaky, recommendation, gap-closing actions) before handoff to dev/QC. It is the **only writer** in the review stage — the lens agents are read-only and return findings as text.

**When directly invoked, always produce a review** — it can run standalone on any artifact, not only inside the loop.

This skill is **self-contained**. Its lens definitions and confidence checklist live under its own `references/`. The five lens agents live in `.claude/agents/ce-ba-*-reviewer.agent.md`.

**Pipeline position:** `ce-ba-spec` → **`ce-ba-review`** → (`ce-ba-work`) → `ce-ba-compound`.

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (the artifact to review), and **free text**. Strip flags before reading the rest as a path. **Defaults:** `lang:en`, interactive.

**If no artifact is provided, ask** (blocking tool): "Which BA artifact should I review? Point me to the use case / screen spec / ERD / spec doc." Wait for the reply.

### Input edge cases
- **Artifact type unknown** — detect from filename/content (`-usecase`, `-screen`, `-erd`) and apply the lenses that fit; note which lenses were N/A.
- **Clean artifact** — still emit "clean sections" honestly (what's strong) and the confidence gut-check; don't manufacture findings.
- **Multiple artifacts** — review each, then a short cross-artifact consistency note (e.g. screen spec field not in the ERD).

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Run lenses, present the report, offer next step. |
| **Headless** | `mode:headless` / invoked by another skill | Run lenses, write the report, emit the summary; no questions. |

## Language
Instructions are English; `lang:vi` emits the review in Vietnamese. Default `lang:en`.

## Interaction Method
Use the platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list only if unavailable/errors. One question at a time. Skip in headless mode.

---

## Core Principles

1. **Five lenses, BA-specific** — requirement clarity, process consistency, data model, technical handoff, UAT testability. Each is a separate read-only agent.
2. **Agents read; the skill writes** — lens agents return findings as text; only `ce-ba-review` writes `docs/ba-reviews/`. Never let an agent write files.
3. **Severity, not volume** — P1 (must fix before handoff) / P2 (should fix) / P3 (nice to have). Severity is driven by downstream impact, not by lens convenience.
4. **Confidence is honest** — the gut-check names what's shaky, not just what's done.
5. **Clean sections are real** — name genuine strengths; don't pad findings.

---

## Workflow

1. **Parse & detect.** Strip flags; read the artifact; detect its type to choose applicable lenses (`references/review-lenses.md`).
2. **Dispatch lenses (parallel, bounded).** Spawn the five lens agents — `ce-ba-requirement-clarity-reviewer`, `ce-ba-process-consistency-reviewer`, `ce-ba-data-model-reviewer`, `ce-ba-technical-handoff-reviewer`, `ce-ba-uat-testability-reviewer`. Respect the harness active-agent limit; queue and refill. Pass each the artifact path and its lens brief. Each returns findings as text (severity + location + suggested fix). Agents do not write files.
   - *Mirror `ce-code-review`: pass a mid-tier model on dispatch where the harness supports a model override; treat concurrency-limit errors as backpressure, not failure.*
3. **Consolidate.** Merge findings, dedup overlaps, group P1/P2/P3, list clean sections.
4. **Confidence gut-check.** Run `references/confidence-checklist.md`: confident-about / less-confident-about / recommendation / gap-closing actions.
5. **Write.** To `docs/ba-reviews/<topic>-review.md`.
6. **Hand off.** Interactive: next step (→ `ce-ba-work` or `ce-ba-compound`) via `Skill`. Headless: emit summary block.

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "review the spec" - "rà soát use case" - "review this BA doc" - "review the requirement" - "kiểm tra use case" </trigger_phrases>
<manual_override> Use `/ce-ba-review [artifact] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ BA review written (headless)
File: docs/ba-reviews/<topic>-review.md
Findings: P1:a P2:b P3:c   Lenses run: n/5 (N/A: <list>)
Confidence: <High|Medium|Low>   Recommend: <handoff | fix-first>
BA review written
```

### Interactive
Same summary + next-step menu (→ `ce-ba-work` / `ce-ba-compound` / done), fired via `Skill`.

---

## Success Criteria

✅ Up to five lenses run; N/A lenses named with reason.
✅ Findings grouped P1/P2/P3, each with location + suggested fix; clean sections listed honestly.
✅ Confidence gut-check present (confident / less-confident / recommendation / gap-closing actions).
✅ Only `ce-ba-review` wrote a file; lens agents returned text only.
✅ Review written under `docs/ba-reviews/`; next step fired in interactive mode.
