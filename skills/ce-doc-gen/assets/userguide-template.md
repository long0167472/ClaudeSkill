# Documentation Templates (self-contained)

Pick the structure for the chosen `type:`. Always open with a Table of Contents.
Keep UI labels as displayed; translate prose only per `lang:`.

## User Guide
```markdown
# User Guide — <Feature>
<TOC>

## 1. Purpose
- What this feature does (user terms), who uses it, when, business value
## 2. Prerequisites
- Permissions/roles required, data that must exist, configuration, system requirements
## 3. Step-by-Step: <Main Workflow>
1. <Action with location> → <expected result>
2. ...
## 4. Common Scenarios
### Scenario A: <use case> — steps
## 5. Tips & Best Practices
## 6. Troubleshooting
**Problem:** <symptom> · **Cause:** <why> · **Solution:** <steps>
## 7. FAQ
## 8. Related Features
## Appendix (optional) — field reference / permission matrix / formulas
```
Plus a **Screenshot list**: each item with priority HIGH/MEDIUM/LOW and a real-scenario caption.

## Test Guide
```markdown
# Test Guide — <Feature>
## 1. Test Scope (in / out / environment / duration estimate)
## 2. Prerequisites (env setup, test data, tools, access)
## 3. Test Case Execution
### Category: <GUI/Functional/API>
#### <TC_ID>: <name>
**Purpose / Pre-condition / Steps (1,2,3 → expected) / Pass if**
## 4. Variant Testing
## 5. Recording Results (pass/fail, evidence, bug reporting, skip/blocked)
## 6. Known Issues & Workarounds
## 7. FAQ
```

## Troubleshooting Guide
```markdown
# Troubleshooting Guide — <Feature>
## 1. Quick Start (common issues jump-links, escalation contact)
## 2. Error Codes & Solutions
### Error: <code/message> — Meaning / Causes / Solutions (1,2,3) / Still failing? <escalation>
## 3. Common Problems & Solutions (symptom → causes → step solutions)
## 4. Variant-Specific Issues
## 5. Data Recovery
## 6. Performance Issues (expected vs slow, how to improve)
## 7. When to Contact Support (what info to provide)
## 8. FAQ
```

## Quick Reference (1 page)
```markdown
# <Feature> Quick Reference
## Most Used — Step 1 / Step 2 / Step 3 (shortened)
## Common Errors — | Error | Fix |
## Key Info — limits / timing / requirements
```

## Writing rules
- Procedures: numbered, start with an action verb (Click, Enter, Select), include exact UI location.
- Examples: show real (synthetic) values, both valid and invalid where useful.
- Error messages: quote exactly, explain trigger, give fix.
- Never embed real personal/customer data.
