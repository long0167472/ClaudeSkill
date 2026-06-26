# Sample input (dry-run) — ce-ba-usecase

**Use case to model:** UC3 Process refund.
**Actor:** CS Agent (primary), Fraud Team (secondary), Customer (beneficiary).
**Goal:** hoàn tiền cho khách sau khi return được duyệt.
**Variant:** SIEL India → NEFT (cần bank detail); SEA/US → hoàn về phương thức gốc.
**Known branch:** nếu giá trị > 5 triệu → cần fraud review trước khi hoàn.

Expected: main flow (verify return approved → chọn refund method → xử lý), an alternative flow for
the NEFT/SIEL path, an exception flow for fraud-review-rejected, business rules (refund ≤ order total),
and Given-When-Then ACs including a negative case (over-limit triggers fraud review).
