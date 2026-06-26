# Context Index Prompt

Run **after Phase 4** of the bootstrap. Gather the full list of generated `context/` file paths first (`Glob context/**/*.md`), paste them where indicated, then run this prompt.

The index is the **single entry point** — every query starts here. It is the file `CLAUDE.md` will point sessions to first.

---

```
I now have a complete set of context files: [paste the list of paths].
Generate context/indexes/context-index.md containing:
  • DIRECTORY  — all files grouped by category, one description line each
  • FEATURE MAP — for each feature: which services it uses, which rules apply
  • SERVICE MAP — for each service: which features depend on it
  • QUICK LOOKUP — "When changing [service X]" → which files to read;
                   "For [task type]" → which files to read
  • NEW DEVELOPER START HERE — the 5 files to read first, in order, with the reason
  • 3 example queries + their expected answers
The index is the single entry point — every query starts here.
```

---

## Quality bar for the generated index

- **DIRECTORY** must list every file actually generated — cross-check against the `Glob` list, not memory. A file in `context/` but missing from the index is a navigation hole.
- **FEATURE MAP / SERVICE MAP** are the blast-radius tables: feature → schemas + business classes + rules, and service → dependent features. These are what make "what breaks if I change X" answerable without grep.
- **QUICK LOOKUP** should map both "when changing <file/service>" and "for <task type>" to the exact 2–4 files to open — this is what the CE workflow step 2 reads.
- **3 example queries** must have answers that are actually findable from the indexed files (the index's own smoke test).
