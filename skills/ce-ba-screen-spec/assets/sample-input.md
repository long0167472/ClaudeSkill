# Sample input (dry-run) — ce-ba-screen-spec

**Screen:** "Process Refund" (CS Hub).
**Purpose:** CS agent xử lý hoàn tiền cho một return đã duyệt.
**Fields:** refund amount (number, ≤ order total), refund method (select: original | NEFT),
bank account (text, required CHỈ khi method=NEFT, masked PII), note (textarea, optional).
**States:** loading order; populated; error (amount > total); NEFT detail block ẩn/hiện theo method.
**Permissions:** chỉ CS agent có quyền unmasking thấy full bank account; agent thường thấy masked.
**Actions:** Submit (enabled khi hợp lệ → tạo Refund, chuyển sang confirmation), Cancel.

Expected: screen spec với bảng fields đầy đủ validation + error message ("Refund amount cannot exceed
order total"), state table, permission notes (PII masking by role), action table với precondition/result.
