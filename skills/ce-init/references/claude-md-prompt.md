# CLAUDE.md Generation Prompt

Run **after** `context/` is validated and the index exists. `CLAUDE.md` is the first file Claude Code reads each session — it is a **navigation pointer, not content**. Do not paste wiki content into it; point at `context-index.md`.

Fill the bracketed inputs from the validated context + the real critical rules surfaced during Step 4 validation, then run this prompt.

---

```
Generate CLAUDE.md — the first file Claude Code reads each session.
PROJECT CONTEXT: [project, stack, team, work type]
WIKI CONTEXT FILES: [dán từ context-index.md]
CRITICAL PROJECT RULES: [vd "Always run impact analysis before changing shared services";
  "Never deploy to prod without staging approval"; thêm rule thực tế]
GRAPHIFY STATUS: graphify-out/ available
Sections: ## Project Overview · ## Wiki Navigation (start at context-index.md) ·
  ## Graphify (dùng graph.json cho impact analysis) · ## CE Workflow (8 bước) ·
  ## Critical Rules · ## Quick Reference (top 5 câu hỏi → file nào trả lời)
```

---

## Quality bar for CLAUDE.md

- **Pointer, not content.** Every section should route the reader to a `context/` file, not duplicate it. If a session can answer a question from CLAUDE.md alone without opening a wiki file, the rule probably belongs in the wiki instead.
- **Wiki Navigation** must say: start at `context/indexes/context-index.md`, read the 2–4 relevant files, THEN code. Raw grep is last resort.
- **Critical Rules** are the real guardrails surfaced during validation (god-node hazards, bypass flags, prod-deploy gates, session/transaction rules) — these are project-specific, sourced from the team, not generic.
- **CE Workflow (8 bước)** mirrors the team SOP: spec → wiki → rules → impact analysis → plan → implement → verify → compound update (step 8 never skipped).
- **Quick Reference** = top 5 questions → which file answers each.

## Final validation (gate)

New clean session, **pin nothing** → run the rubric question set → must pass:
**≥80% of questions score ≥2 AND 0 CRITICAL hallucinations.**

If it fails, the gap is in the wiki (or the index/CLAUDE.md routing), not the prompt — patch the context and re-run.
