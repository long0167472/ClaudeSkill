# Sample input (dry-run) — ce-ba-diagram

**Flow to diagram:** Process refund with fraud gate.
**Actors/systems:** CS Agent, API, Fraud Service.
**Branches:** amount > 5M → fraud review (may reject); within limit → cleared → refund.
**Variant:** SIEL → NEFT path requires bank detail before refund.

Expected dry-runs:
- `seq` → sequenceDiagram CS→API→FraudSvc với `alt amount > threshold ... else ...`, explanation block.
- `activity` → flowchart TD với decision diamond "Amount > limit?" và nhánh fraud review → refund.
Both must include the failure branch (fraud rejected) and a valid Mermaid block.
