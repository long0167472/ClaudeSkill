---
name: ce-pyc-init
description: "Fetches a PYC (Phiếu Yêu Cầu) release document from Confluence, splits it into per-API section files, creates a navigable index, and saves everything locally so the team can reference individual sections without loading the full document. Use this when a Tech Lead starts a new PYC sprint and needs to prepare shared context for the team. Trigger when given a Confluence URL or release code like R2026154, or when the user says 'khởi tạo PYC', 'init pyc', 'kéo tài liệu PYC về', or 'chuẩn bị context cho sprint'."
argument-hint: "<Confluence URL hoặc page ID hoặc release code, e.g. R2026154>"
---

# PYC Document Initializer

Pulls a PYC release document from Confluence and breaks it into small, individually-loadable files. This replaces the manual process where Tech Lead copies the full document and pastes it into shared context — which is wasteful when each dev only needs one API's section.

**Who runs this:** Tech Lead, once per PYC release, before the team starts their tasks.

**What this skill does NOT do:** brainstorm, plan, assign tasks, or read Jira. It only fetches and organizes documents.

---

## Step 1: Parse the argument

Extract the Confluence page reference from `$ARGUMENTS`:

| Input form | Action |
|---|---|
| Full URL (`https://biplus.atlassian.net/wiki/spaces/.../pages/1234567/...`) | Extract page ID (the number segment after `/pages/`) |
| Page ID only (`1234567`) | Use directly |
| Release code (`R2026154`) | Search Confluence: `title ~ "R2026154" AND space = "BPS"` |

Nếu argument trống hoặc không nhận dạng được, hỏi user: "Vui lòng cung cấp Confluence URL hoặc release code (ví dụ R2026154)." Không tiếp tục cho đến khi có thông tin này.

---

## Step 2: Fetch the page

Use `mcp__plugin_atlassian_atlassian__getConfluencePage` with the resolved page ID.

Extract from the response:
- **Page title** — used to derive the release ID
- **Page body** — the document content to split
- **Page URL** — recorded in the index for traceability

**Derive the release ID** from the title. Examples:
- `"[PYC] R2026154 - FTTH Installation"` → `R2026154`
- `"Giải pháp R2026131"` → `R2026131`

If the page has child pages (one child per API), use `mcp__plugin_atlassian_atlassian__getConfluencePageDescendants` to fetch them instead — treat each child page as one section.

---

## Step 3: Split the document into sections

Parse the document content by headings. Each section boundary is a top-level heading that introduces an API endpoint, feature group, or major deliverable.

**Splitting rules:**

1. Use H2 (`##`) as the section boundary. If the document uses H3 as the primary API headings (grouped under H2 categories), use H3 instead — adapt to the document's actual structure.
2. A section file contains: its heading + all content below it until the next same-level heading.
3. If a section is fewer than 3 lines of meaningful content (e.g., just a placeholder), merge it into the previous section rather than creating a near-empty file.
4. Preserve sub-headings and formatting within each section.

**Naming the files:**

Convert the heading text to a safe filename:
- `WS_createFTTHOrder` → `WS_createFTTHOrder.md`
- `1. API tạo đơn hàng FTTH` → `api-tao-don-hang-ftth.md`
- Strip leading numbers and punctuation, replace spaces/special chars with hyphens, lowercase.

---

## Step 4: Save to local files

Output directory: `docs/pyc/<release-id>/`

Create the directory if it does not exist. Save each section as a `.md` file using the name derived above.

---

## Step 5: Create the index file

Save `docs/pyc/<release-id>/_index.md`:

```markdown
# <Page title>

- **Release:** <release-id>
- **Source:** <Confluence URL>
- **Fetched:** <YYYY-MM-DD>
- **Sections:** <N>

## API Sections

| File | Section heading | Summary |
|------|----------------|---------|
| [WS_createFTTHOrder.md](WS_createFTTHOrder.md) | WS_createFTTHOrder | <one-line từ intro của section> |
| ... | ... | ... |

## How to use

Mỗi dev khi bắt đầu task, load file section tương ứng thay vì load cả PYC document.

Ví dụ — khi brainstorm cho WS_createFTTHOrder:
  /ce-brainstorm docs/pyc/<release-id>/WS_createFTTHOrder.md
```

The one-line summary for each section should come from the first sentence or introductory line of that section's content — not invented.

---

## Step 6: Report completion

Print a clear summary so Tech Lead can verify and share with the team:

```
✓ PYC <release-id> initialized

  Source : <Confluence URL>
  Saved  : docs/pyc/<release-id>/
  Sections: <N>

  Files:
    _index.md
    WS_createFTTHOrder.md
    WS_updateFTTHOrder.md
    ...

Hướng dẫn team:
  - Đọc docs/pyc/<release-id>/_index.md để xem danh sách section
  - Load file section tương ứng task của mình khi brainstorm/plan
```

---

## Error handling

| Situation | Action |
|---|---|
| Confluence auth error | Tell the user to verify MCP connection and re-run |
| Page not found | Report the page ID and ask user to confirm the URL |
| Page has no headings (flat document) | Save the entire content as `full-document.md` and note in the index that manual splitting may be needed |
| Release ID cannot be derived from title | Ask the user: "Tôi không xác định được release ID từ title '<title>'. Release ID là gì (e.g. R2026154)?" |
