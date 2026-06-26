# Sample input (dry-run) — anchor analysis excerpt for ce-ba-spec

Use to dry-run each work-type of `ce-ba-spec`.

**Use-case list (from ce-ba-analyze):**
- UC1 Request return — actor: Customer — goal: trả hàng không cần hóa đơn — trigger: khách liên hệ CS.
- UC2 Verify order — actor: CS Agent — goal: xác minh đơn qua phone+email.
- UC3 Process refund — actor: CS Agent — goal: hoàn tiền (NEFT cho SIEL, phương thức gốc cho SEA/US).

**Glossary:** return request, NEFT, fraud check, refund.
**Actors:** Customer, CS Agent, Fraud Team, Approver.
**Variant:** SIEL India dùng NEFT (+bank detail); SEA/US hoàn về phương thức gốc.
**Entities:** Customer, Order, OrderLine, ReturnRequest, Refund, NeftDetail, FraudCheck.

Expected dry-runs:
- `spec:usecase` on UC3 → use case với main/alt/exception flow + AC Given-When-Then, variant SIEL/SEA-US.
- `spec:screen` → screen spec màn hình "Process refund" với fields (amount, method, bank detail nếu NEFT), validation, states, PII masking.
- `spec:erd` → erDiagram cho Customer/Order/ReturnRequest/Refund/NeftDetail + dictionary + cardinality.
- `spec:diagram` → sequence diagram refund với nhánh fraud-review.
- `spec:brd` → PRD ngắn cho feature return-without-receipt.
