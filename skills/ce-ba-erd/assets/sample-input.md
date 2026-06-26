# Sample input (dry-run) — ce-ba-erd

**Entities:** Customer, Order, OrderLine, ReturnRequest, Refund, NeftDetail, FraudCheck.
**Rules:** một Order có nhiều OrderLine; một Order có thể có 0..1 ReturnRequest; mỗi ReturnRequest sinh 0..1 Refund; NeftDetail chỉ tồn tại cho refund SIEL India; Refund ≤ tổng giá trị Order.
**PII:** Customer.name/phone/email, NeftDetail.bankAccount → mask.

Expected: erDiagram với cardinality đúng (Order ||--|{ OrderLine; Order ||--o| ReturnRequest;
ReturnRequest ||--o| Refund; Refund ||--o| NeftDetail), entity dictionary đủ PK/FK, relationship table,
data rule "Refund ≤ Order total", PII fields flagged, variant note NEFT cho SIEL.
