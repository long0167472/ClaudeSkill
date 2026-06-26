---
name: ce-ba-meeting
description: "Turn raw meeting notes, a transcript, or a voice dump into a structured BA meeting record: decisions, stakeholders, constraints, open questions, and business objects. Use when the user says 'tổng hợp biên bản họp', 'meeting minutes', 'biên bản cuộc họp', 'summarize this meeting', or hands off raw meeting input. First stage of the BA compound loop."
argument-hint: "[meeting note/transcript path or text] [lang:en|vi] [mode:headless]"
---

# BA Meeting Minutes

`ce-ba-meeting` turns raw meeting input into a **BA-grade meeting record** — not a generic summary. It extracts the things a BA must carry forward: decisions made, stakeholders and their positions, constraints, open questions, and the business objects/terms that appeared. It is the **entry point of the BA compound loop**.

**When directly invoked, always produce a record.** If the input is thin, ask one or two clarifying questions or derive a bounded record from what's there — never abandon the workflow.

This skill is **self-contained**. Its extraction checklist and record template live under its own `references/` and `assets/`. It never reads from an external method pack — the knowledge is internalized so the skill is portable across projects.

**Pipeline position:** **`ce-ba-meeting`** → `ce-ba-analyze` (domain/process/use-case shape) → `ce-ba-spec` → `ce-ba-review` → `ce-ba-compound`. This skill produces the record only.

---

## Arguments

The whole argument string arrives as one value — parse it; there is no `$ARGUMENTS_1`/`_2` (those render literally).

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (a note/transcript file), and **free text** (pasted notes or a meeting title). Strip flags before reading the rest as paths/text. **Defaults:** `lang:en`, interactive.

**If no meeting content is provided, ask** (blocking tool): "Share the meeting note, transcript, or voice-dump (file or pasted text), and the meeting title/date." Wait for the reply.

### Input edge cases
- **Voice-dump / messy transcript** — normalize first: who spoke, what was decided, what is still open. Mark anything you inferred from garbled text as an assumption.
- **Very thin input (one or two lines)** — produce a short record, label it "scoped from thin input", and put everything uncertain under Open Questions rather than inventing decisions.
- **Multiple meetings in one dump** — split into separate records (one file each) rather than merging unrelated agendas.
- **PII present** — mask customer PII in the record per project rules; never copy raw customer data into the minutes.

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask clarifying questions one at a time when input is ambiguous. |
| **Headless** | `mode:headless` / invoked by another skill | No blocking questions; infer from input, label assumptions, write the record, emit the summary. |

## Language
Instructions are English; `lang:vi` emits the record in Vietnamese. Default `lang:en`.

## Interaction Method
Use the platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list only if unavailable/errors. One question at a time, single-select when natural. Skip in headless mode.

---

## Core Principles

1. **BA lens, not generic summary** — the record exists to drive analysis next; extract decisions, owners, and business objects, not a narrative recap.
2. **Decisions carry owners and rationale** — every decision names who decided and why, when stated.
3. **Open questions are first-class** — anything unresolved becomes an explicit open question with an owner to chase, not a silent gap.
4. **Business objects feed the domain model** — capture terms/entities/actors mentioned so `ce-ba-analyze` can inherit them.
5. **Assumptions explicit** — anything inferred from messy input is labeled, never presented as fact.
6. **Mask PII** — customer data is masked in the record and never logged raw.

---

## Workflow

1. **Parse & normalize.** Strip flags, read the input, normalize speakers/turns if it's a transcript.
2. **Extract by checklist.** Walk `references/extraction-checklist.md`: decisions, stakeholders + positions, constraints, open questions, business objects/terms, action items + owners.
3. **Resolve gaps.** Interactive: ask the 1-2 highest-value clarifying questions (e.g. unnamed decision owner). Headless: record as assumption/open question.
4. **Write the record.** Fill `assets/meeting-minutes-template.md`; write to `docs/ba-meetings/<topic>-minutes.md`. Always include assumptions, open questions, risks, and the quality checklist.
5. **Hand off.** Interactive: offer the next step (→ `ce-ba-analyze`) fired via `Skill`. Headless: emit the summary block.

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "tổng hợp biên bản họp" - "biên bản cuộc họp" - "meeting minutes" - "summarize this meeting" - "meeting record" </trigger_phrases>
<manual_override> Use `/ce-ba-meeting [note|transcript] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ BA meeting record written (headless)
File: docs/ba-meetings/<topic>-minutes.md
Decisions: n   Stakeholders: n   Open questions: n   Business objects: n
Assumptions: <count or none>   PII masked: yes/n-a
BA meeting record written
```

### Interactive
Same summary + next-step menu (→ `ce-ba-analyze` / done), fired via `Skill`.

---

## Success Criteria

✅ Record separates decisions / stakeholders / constraints / open questions / business objects / action items.
✅ Each decision names owner + rationale when stated; each open question has an owner to chase.
✅ Business objects/terms captured so `ce-ba-analyze` can inherit them.
✅ Assumptions labeled; thin input flagged as such; PII masked.
✅ Record written under `docs/ba-meetings/`; next step fired in interactive mode.
