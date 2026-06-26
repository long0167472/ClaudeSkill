---
name: ce-init
description: "Bootstrap the full context/ Wiki Context System and CLAUDE.md for a project, deep enough for another AI to do real work. Runs a 4-phase, checkpoint-gated process (Inventory → Generation → Self-critique → Coverage audit), then builds the context-index and CLAUDE.md, and gates on a rubric. Use ONCE per project at onboarding. Trigger when the user says 'ce-init', 'khởi tạo context', 'bootstrap context', 'dựng wiki context', 'setup context cho dự án mới', or wants to build context/ from source + PRD. NOT for pulling a single PYC release doc — that is ce-pyc-init."
argument-hint: "[project name] (optional — auto-detected from repo if omitted)"
disable-model-invocation: true
---

# CE Init — Project Context Bootstrap

Builds the `context/` Wiki Context System + `CLAUDE.md` for a project from source code + design docs, deep enough that another AI can read it and actually do work. One-time, run by the Tech Lead at project onboarding.

**This is NOT `ce-pyc-init`.** `ce-pyc-init` pulls one PYC release doc from Confluence and splits it per-API for a sprint. `ce-init` builds the whole project knowledge base. Different jobs.

## Why a checkpointed skill, not a single prompt

AI bootstrap is ~70–80% accurate. The remaining 20–30% is hidden business rules and experience-based edge cases only the team knows. So every phase **STOPS for human review** — never auto-run end to end. The skill's job is to drive the phases in order, re-inject the right phase prompt when context drifts, and enforce the gates.

## Reference files (load on demand)

- `references/bootstrap-prompt.md` — the complete 4-phase prompt (the contract). Phases are separated by `═══` rulers so any single phase can be re-pasted independently.
- `references/context-index-prompt.md` — builds `context/indexes/context-index.md` after Phase 4.
- `references/claude-md-prompt.md` — builds `CLAUDE.md` after context is validated.
- `references/validation-and-rubric.md` — Step 3 human validate/enrich + the rubric gate.

## The flow (4 steps, mirrors the team SOP)

| Step | Output | Gate |
|---|---|---|
| 1. Gather raw data | Raw data ready | — |
| 2. Run 4-phase bootstrap | `context/` draft + coverage report | Coverage audit: 0 Missing P1 |
| 3. Human validate & enrich + rubric | `context/` validated v2 | Rubric: ≥80% answers ≥2 pts, 0 critical hallucination |
| 4. Generate CLAUDE.md | `CLAUDE.md` live | Clean-session rubric re-run passes |

---

## Step 0: Prerequisites (check, don't assume)

1. **Confirm CWD is the repo root** (`git rev-parse --show-toplevel`). All `context/` paths are relative to repo root.
2. **Check graphify graph exists:** look for `graphify-out/GRAPH_REPORT.md` (or `mbccs_backend/graphify-out/` in this project's layout). Phase 1 and `architecture/overview.md` rely on god-node / community data from it.
   - If missing: tell the user to run `graphify .` first. Do **not** silently proceed without it — offer to continue with reduced fidelity only after the user explicitly acknowledges.
3. **Locate raw data** (see Step 1).

## Step 1: Gather raw data

Per the SOP, you don't need 100% of docs — use what exists, the wiki fills in via the Learning Loop. Locate and note what's available:

| Type | Source | Priority |
|---|---|---|
| Source code | repo (highest priority) | Cao nhất |
| PRD / SRS | Confluence export / file | Cao |
| Solution Design | Confluence export / file | Cao |
| Coding convention | file / Confluence | TB |
| Client rules | compiled text file | TB |
| Jira tickets | CSV export (title+desc) | Tham khảo |

List what you found and what's absent, so the human knows which sections will carry `[NEEDS HUMAN INPUT]`.

## Step 2: Fill PROJECT INFO — auto-detect first, ask only the gaps

The bootstrap prompt opens with a PROJECT INFO + MATERIALS block. **Do not interview the user for what the repo already answers** (per the team's "no questions when the file has the answer" principle). Auto-detect, then confirm + ask only true gaps:

- **Auto-detectable from repo:** project name (build file / dir), tech stack + versions (`pom.xml`/`build.gradle`/`package.json`/`*.cfg.xml`), architecture style (module layout, number of deployables), repo shape (mono/multi), DB migration tool, ERD presence, multi-region (grep for region branching).
- **Usually must ask:** client/business domain, multi-tenant strategy, which materials to pin, priority of features the human cares about.

Present detected values for one-shot confirmation, ask only the unknowns. Then fill the PROJECT INFO + MATERIALS block at the top of `references/bootstrap-prompt.md`.

## Step 3: Run the 4-phase bootstrap (STOP between every phase)

Open `references/bootstrap-prompt.md`, fill PROJECT INFO/MATERIALS, then execute **phase by phase**:

- **Phase 1 — Expected Inventory.** Scan PRD + repo → inventory of 5 categories (features / services-modules / data-models with grouping-unit + DB scope + table count + cross-boundary FK / client-rules / known-issues), each tagged `[FROM DOCS|FROM CODE|ASSUMPTION]`. Save to `context/indexes/_expected-inventory.md`. **STOP — wait for the user to review the inventory before generating any content.**
- **Phase 2 — Generation.** Only after inventory approval. Generate in the fixed order: architecture → features → APIs → services → business-logic → governance (coding-standards, api-standards, client-rules, known-issues) → data-models (overview + per-grouping-unit entity files) → index. **Read the exact relevant source before writing each file.** After each file, list its `[NEEDS HUMAN INPUT]` / `[LOW CONFIDENCE]` items. STOP at the user's chosen checkpoints (per-file or per-batch — ask their preference).
- **Phase 3 — Self-critique.** Re-read each written file against source; fix ungrounded sentences, add missing enum values / state machines / regional variants; verify FK annotation style matches architecture. Output revised files + remaining `[NEEDS HUMAN INPUT]`.
- **Phase 4 — Coverage audit (gate).** Compare `_expected-inventory.md` vs files generated → report Missing / Thin / Extra using the per-type Definition of Done. Consolidate all `[NEEDS HUMAN INPUT]` into one P1/P2/P3 report (Priority | File | Section | Missing info | Who can answer). **Gate: 0 Missing P1.**

**Context-drift recovery:** if the conversation between phases gets long (lots of human review interleaved), re-paste just the next phase's section from `references/bootstrap-prompt.md` (split on the `═══` rulers) so the AI doesn't lose the contract. This is exactly why the prompt is kept copy-pasteable per phase.

### After Phase 4 — build the index

Run `references/context-index-prompt.md` with the full list of generated file paths → produces `context/indexes/context-index.md` (DIRECTORY, FEATURE MAP, SERVICE MAP, QUICK LOOKUP, NEW DEVELOPER START HERE, 3 example queries). The index is the single entry point.

## Step 4: Human validate & enrich + rubric gate

Follow `references/validation-and-rubric.md`:

1. **4-axis review** with someone who knows the project (1–2h): features complete? rules correct (esp. `client-rules/` — where AI misses most)? services detailed enough? known-issues real?
2. **Resolve P1/P2** from the Phase 4 report — these must be done before using CE on a real ticket.
3. **Rubric test** in a *clean session* (no pinned files): run the question set + rubric. Record Scorecard + Gap Log → patch → context v2.
   - **Gate: ≥80% of questions score ≥2 AND 0 CRITICAL hallucinations.**

## Step 5: Generate CLAUDE.md

Run `references/claude-md-prompt.md` with project context + the file list from `context-index.md` + the real critical rules surfaced during validation. CLAUDE.md is a **navigation pointer, not content** — sections: Project Overview · Wiki Navigation (start at context-index.md) · Graphify · CE Workflow (8 bước) · Critical Rules · Quick Reference.

**Final validation:** new clean session, pin nothing → run the question set → must pass the rubric gate (≥80%, 0 critical hallucination).

## Final checklist (Phần 2 SOP)

- [ ] Raw data gathered
- [ ] Inventory reviewed
- [ ] `context/` generated via all 4 phases
- [ ] Coverage audit: 0 Missing P1
- [ ] All `[NEEDS HUMAN INPUT]` / `[LOW CONFIDENCE]` resolved
- [ ] Rules validated (team confirmed `client-rules/`)
- [ ] `known-issues/` has entries
- [ ] `context-index.md` is the single entry point
- [ ] `CLAUDE.md` live
- [ ] Rubric gate passed

Then proceed to Phần 3 — Compound (Learning Loop) to keep context current via CE step 8.
