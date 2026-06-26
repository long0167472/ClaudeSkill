# BA Knowledge Schema (self-contained)

The schema for durable BA learnings stored under `docs/ba-knowledge/`. One file = one learning. `ce-ba-compound` writes them; the research agents (`ce-ba-knowledge-base-researcher`, `ce-ba-stale-knowledge-checker`) read them.

## Frontmatter
```yaml
---
title: "<short learning title>"
domain: "<domain/area, e.g. returns, refunds, fraud>"
category: domain-rule        # one of the categories below
date: "YYYY-MM-DD"
source: "<artifact path or meeting/cycle name>"
stakeholders: ["<role/name>"]   # whose preference/decision this encodes (optional)
tags: ["<keyword>", "<keyword>"]
status: active                # active | superseded | stale
supersedes: "<prior-learning-filename>"   # optional, when updating
---
```
Quote any value containing `:` or a leading `#` to keep YAML parser-safe.

## Categories
- **domain-rule** — a business/validation rule discovered or clarified (e.g. "NEFT refunds only apply to SIEL India returns"). Record the rule + the condition it applies under.
- **convention** — a naming/modelling/documentation convention the team follows (e.g. "screen IDs use `SCR-<module>-<n>`"). Record the convention + where it applies.
- **stakeholder-pref** — a recurring preference or decision from a specific stakeholder (e.g. "PO X always wants UAT in Given-When-Then"). Record who + what + why.
- **recurring-ambiguity** — a requirement shape that is repeatedly unclear and causes rework (e.g. "regional variant left unspecified"). Record the signature + the clarifying question to ask up front.
- **actor-object-map** — a reusable domain fact about actors/entities/relationships that future analysis can inherit.
- **process-note** — a workflow/handoff fact about how BA work flows to dev/QC.

## Routing rule (BA vs ce-compound vs ce-test-compound)
- If the learning is **how a code bug was fixed** (root cause in code, the patch) → **`ce-compound`** (`docs/solutions/`). Cross-reference, do not duplicate here.
- If the learning is **how the testing itself improves** (QC missed/caught something) → **`ce-test-compound`** (`docs/test-learnings/`).
- If the learning is **business/domain knowledge** (rules, conventions, stakeholder preferences, recurring requirement ambiguity) → **here** (`docs/ba-knowledge/`).
- A single session can produce more than one; send each to its correct store and cross-reference by filename.

## Every learning must include
1. **What:** the rule/convention/preference/ambiguity in one or two sentences.
2. **When it applies:** the condition, region, actor, or module scope (avoid over-generalising — name the boundary).
3. **How to apply:** the reusable action future BA work should take (e.g. "before writing a return spec, confirm region because SIEL and SEA/US flows differ").
4. **Source:** the artifact/meeting it came from, so it can be re-verified.

## Update-over-duplicate
Before writing, search `docs/ba-knowledge/INDEX.md` for the same domain+category. If a learning already covers the area, **update it** (bump `date`, set `supersedes` if replacing) instead of creating a near-duplicate. Stale learnings get `status: stale` rather than deletion, so history survives.
