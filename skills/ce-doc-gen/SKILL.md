---
name: ce-doc-gen
description: "Generate end-user or QA-facing reference documentation (user guide, test guide, troubleshooting guide, quick reference) from solution and test artifacts. Verifies field names, menu paths, and permissions against the real product before writing. Use when the user says 'write a user guide', 'create documentation', 'generate a test guide', 'viết tài liệu hướng dẫn', or hands off a solution + test cases."
argument-hint: "[solution doc / source path] [test-cases] [type:user|test|troubleshoot|quickref] [lang:en|vi]"
---

# Generate Documentation

`ce-doc-gen` produces audience-appropriate reference docs from a solution and test artifacts. Its hallmark is **accuracy**: it verifies UI labels, menu paths, and permissions against the real product before writing, and keeps prose at the reader's level (no implementation detail in an end-user guide).

**When directly invoked, always produce a document.** If source material is thin, ask one question about type/audience; do not abandon.

This skill is **self-contained**. Its document templates and accuracy rules live under its own `assets/` and `references/`. It never reads from or links to an external method pack — the knowledge is internalized so the skill is portable.

**Pipeline position:** consumes outputs from any QC stage (`ce-test-plan`, `ce-generate-testcase`, `ce-execute-test`) plus the solution/source. Produces standalone guides for review and distribution — it does **not** modify project documentation systems.

---

## Arguments

Whole string is one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`type:` user|test|troubleshoot|quickref|api|admin, `lang:`, `mode:headless`), **paths** (solution doc, source code, test cases, known issues), **free text** (feature name, audience). **Defaults:** infer `type:` from request, else ask; `lang:en`; interactive.

**If no source material is provided, ask** (blocking tool): "What should I document, for whom? Share the solution/source and (optionally) test cases, and say which guide type: user / test / troubleshooting / quick reference." Wait for the reply.

### Input edge cases
- **Solution doc but no source** — write from the solution; clearly mark any UI claim that couldn't be verified against code as "to confirm against UI".
- **Source but no solution** — derive the workflow from the code; this is exactly when the accuracy rules matter most (read views/templates for real labels).
- **Test cases provided** — reuse their steps as worked usage examples and their expected results as the documented outcomes.
- **No screenshots available** — produce the screenshot *list* with priorities (HIGH/MEDIUM/LOW) and capture captions; leave placeholders.

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask type/audience/detail questions one at a time. |
| **Headless** | `mode:headless` / invoked by another skill | No questions; infer type from args, verify, write, emit the summary. |

## Language
English instructions; `lang:vi` emits the guide in Vietnamese. **On-screen UI labels / field names stay in their displayed language** (usually English) in both modes — translate only descriptive prose. Default `lang:en`.

## Interaction Method
Platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time. Skip in headless.

---

## Core Principles

1. **Audience-first** — different docs for different readers; pitch language and depth to them.
2. **Verified accuracy** — confirm field names, menu paths, button existence, and permissions against the real product/source before writing. Do not assume CRUD exists; check the view/widget.
3. **Step-by-step** — numbered, action-verb procedures a reader can follow without ambiguity.
4. **Real examples** — sample (synthetic) data and realistic scenarios, not empty forms.
5. **No implementation leakage** in end-user docs — verification is internal; file paths/grep/code descriptions never appear in a user guide.
6. **Troubleshooting from the reader's view** — symptoms in plain language, then fixes.
7. **Sensitive-data safety** — examples use synthetic data; never embed real personal/customer data.

## Document Quality Bar

The document is ready when the target reader can act from it alone:
- A table of contents and numbered, location-specific procedures.
- Every UI label/menu/permission verified against the product (or marked "to confirm").
- Real examples (valid + invalid where useful) with explained outcomes.
- A troubleshooting section in plain language.
- For user guides: a screenshot list with priorities; technical detail confined to an appendix.

---

## Support Files (read on demand)

- `references/doc-accuracy-rules.md` — the verification rules (dashboard vs CRUD, field names = on-screen language, table structure, filters, buttons, permissions by role) applied before writing. **Read in Phase 2.**
- `assets/userguide-template.md` — section structures for User Guide / Test Guide / Troubleshooting / Quick Reference. **Read in Phase 3.**

---

## Workflow

### Phase 1: Determine type & audience
Pick the document type and reader. Types: User Guide (end users) · Test Guide (QA) · Troubleshooting (support/users) · Quick Reference (1-page) · API doc (developers) · Admin guide (ops). In interactive mode confirm if ambiguous; in headless infer from `type:`/request.

### Phase 2: Extract & verify content
Pull feature overview, workflows, validation rules, business rules, config, and known limitations from the solution; usage examples and error messages from test cases; user-affecting bugs + workarounds from known issues. Then read `references/doc-accuracy-rules.md` and verify each UI claim against the real product/source: field names (kept in on-screen language), menu paths, button existence, table structure, filters, and permissions by role. Record version/release info.

### Phase 3: Structure & write
Read `assets/userguide-template.md` for the chosen type. Write the document with a TOC, numbered procedures (each step: action + location → result), real examples, a troubleshooting section, and — for user guides — a screenshot list with priority (HIGH/MEDIUM/LOW). Keep technical detail in an appendix when needed.

### Phase 4: Write file & handoff
Write to `docs/guides/<type>-<feature-slug>.md` (repo-relative; create dir). Open with version/release info. Confirm with the absolute path. In interactive mode, offer to generate a complementary type (e.g. a Quick Reference alongside a User Guide) and fire it on confirmation. In headless mode, emit the summary and end.

---

## Worked Example (abridged)

Input: solution + source for an Items list screen, `type:user`, `lang:en`.

`docs/guides/user-items.md` (excerpt):
```markdown
## 3. Step-by-Step: Create an Item
1. Click **Create** (top-right of the Items list) → the Create Item form opens.
2. Enter **Name** (required, max 100 chars) → e.g. `Item ABC`.
3. Click **Save** → "Item created" message; the item appears at the top of the list.
## 6. Troubleshooting
**Problem:** "Name is required" won't clear · **Cause:** field left blank · **Solution:** enter a Name and Save.
```
(Verified: `Create`/`Save` buttons exist in the view; the list is editable, not view-only.)
Summary: `Type user · en · screenshots flagged 4 · verified against source`.

---

## What It Captures
- A reader-ready guide whose UI labels, menus, and permissions are verified against the product.

## What It Creates
- `docs/guides/<type>-<feature-slug>.md` (+ screenshot list for user guides).

## Common Mistakes to Avoid

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| Assuming a dashboard has CRUD | Check the view/widget; state "view-only" if so |
| Translating field names to VI | Keep on-screen labels (e.g. `Project Code`); translate prose only |
| File paths / grep / code in a user guide | Verification stays internal; user guide is business-level |
| Empty-form screenshots only | Real-scenario examples with sample data |
| Real customer data in examples | Synthetic data only |
| Listing technical permission groups in the body | Roles + allowed actions in body; technical detail in appendix |

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "write a user guide" - "create documentation" - "generate a test guide" - "viết tài liệu hướng dẫn" - "troubleshooting guide" </trigger_phrases>
<manual_override> Use `/ce-doc-gen [solution|source] [cases] [type:..] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ Documentation generated (headless)
File: docs/guides/<type>-<feature>.md   Type: <type>   Language: <en|vi>
Screenshots flagged: <count>   Accuracy verified against: <source>
Documentation generated
```

### Interactive
Same summary + offer to produce a complementary doc type, fired on confirmation.

---

## Success Criteria

✅ Document matches the target audience's level (language, depth).
✅ Procedures are numbered and specific; a reader can follow them exactly.
✅ UI labels, menu paths, permissions verified against the real product (not assumed), or marked "to confirm".
✅ Real (synthetic) examples included; no implementation leakage in end-user docs.
✅ Common problems addressed with solutions; error messages explained.
✅ Variants documented (or N/A); TOC/navigation present; screenshot list for user guides.
✅ No real personal/customer data embedded.
✅ File written under `docs/guides/`.
