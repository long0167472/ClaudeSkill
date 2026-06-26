# Sample input (dry-run) — Return-without-receipt feature

Raw notes for analyzing `ce-ba-analyze`:

> Khách muốn trả hàng nhưng không có hóa đơn. CS cần verify đơn qua số điện thoại + email.
> Ở India (SIEL) hoàn tiền qua NEFT, cần thêm thông tin ngân hàng. Ở SEA/US hoàn về phương thức gốc.
> CS agent thường phải hỏi lại team fraud nếu giá trị > 5 triệu. Bước này hay kẹt 1-2 ngày.
> Có nhắc tới: order, return request, refund, fraud check, NEFT detail.
> Chưa rõ: ai duyệt cuối, SLA bao lâu, có giới hạn số lần trả/khách không.

Expected analysis output should produce: glossary (return request, NEFT, fraud check…), actor map
(customer, CS agent, fraud team, approver?), As-Is process with the fraud-handoff bottleneck,
To-Be proposing a faster fraud gate, a SIEL-vs-SEA/US variant overlay on the refund step, a
use-case list (request return, verify order, process refund), and Open Questions for the unknowns
(final approver, SLA, per-customer limit).
