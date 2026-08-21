# Chia tiền — Schema cơ sở dữ liệu local (SQLite)

> **Deprecated (2026-06-07):** Schema SQLite/Drift không còn dùng trong app.
> Lưu trữ hiện tại: **Hive JSON boxes** + cache snapshot `share_views/`.
> Tham chiếu nghiệp vụ: `docs/CHIA_TIEN_PRODUCT_SPEC.md` v1.3.

Tài liệu mô tả **bảng** dùng cho lưu trữ **offline-first** trên thiết bị, phù hợp `CHIA_TIEN_PRODUCT_SPEC.md` (v1.2). Triển khai gợi ý: **Drift** / **sqflite** + migration theo phiên bản schema.

### Danh sách bảng (tóm tắt)

| Bảng | Mục đích |
|------|----------|
| `local_profile` | Danh tính người dùng trên máy |
| `friends` | Danh bạ bạn bè |
| `groups` | Nhóm |
| `group_members` | Thành viên + vai trò |
| `group_invites` | Lời mời vào nhóm |
| `expense_items` | Mục chi tiêu |
| `expense_participants` | Ứng viên / chấp nhận / phần chia |
| `expense_payers` | Người ứng tiền & số tiền |
| `payments_to_leader` | Báo trả / xác nhận với trưởng nhóm |
| `treasurer_reimbursements` | Hoàn trả người đã ứng |
| `sync_events` | Event log đồng bộ |
| `sync_outbox` | Hàng đợi gửi hub (tuỳ chọn) |
| `expense_delete_votes` | Phiếu đồng ý xóa mục |
| `member_leave_requests` | Xin rời nhóm |
| `activity_feed_cache` | Cache feed (tuỳ chọn) |
| `app_metadata` | Phiên bản schema, v.v. |

---

## 1. Quy ước chung

| Quy ước | Chi tiết |
|---------|----------|
| **Khóa chính** | `TEXT` dạng **UUID** (v4), trừ bảng nhỏ có thể dùng `INTEGER` autoincrement nội bộ (không đồng bộ). |
| **Thời gian** | `TEXT` ISO-8601 UTC hoặc `INTEGER` Unix ms — chọn **một** và dùng thống nhất. |
| **Tiền tệ** | `INTEGER` — số **đồng** (VND), không dấu thập phân; hoặc minor unit nếu sau này đa tiền tệ. |
| **Trạng thái xóa mục** | Không `DELETE` cứng trên ledger; dùng `deleted_at` / `tombstone_at` + event. |
| **Đồng bộ** | Mọi thay đổi có thể tái tạo từ **`sync_events`** (append-only); snapshot bảng phụ trợ UI. |

---

## 2. Bảng danh tính & thiết bị

### 2.1. `local_profile`

Thông tin **người dùng trên máy này** (một dòng hoặc key-value).

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | UUID cố định `local` |
| `display_name` | TEXT | |
| `avatar_uri` | TEXT NULL | Đường dẫn local |
| `device_label` | TEXT NULL | Hiển thị khi BLE |
| `updated_at` | TEXT / INTEGER | |

---

## 3. Bảng bạn bè

### 3.1. `friends`

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | UUID |
| `display_name` | TEXT NOT NULL | |
| `phone` | TEXT NULL | |
| `email` | TEXT NULL | |
| `avatar_uri` | TEXT NULL | |
| `qr_note_uri` | TEXT NULL | Ảnh QR thanh toán (local) |
| `created_at` | TEXT / INTEGER | |
| `updated_at` | TEXT / INTEGER | |

**Index:** `CREATE INDEX idx_friends_name ON friends(display_name);`

---

## 4. Bảng nhóm & thành viên

### 4.1. `groups`

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | UUID nhóm |
| `title` | TEXT NOT NULL | |
| `currency_code` | TEXT NOT NULL DEFAULT 'VND' | |
| `category` | TEXT NULL | Du lịch, ăn uống… |
| `owner_member_id` | TEXT NOT NULL FK | Trùng `group_members.id` của chủ |
| `group_version` | INTEGER NOT NULL DEFAULT 0 | Theo hub sau sync |
| `needs_sync` | INTEGER NOT NULL DEFAULT 0 | 0/1 badge |
| `created_at` | TEXT / INTEGER | |
| `updated_at` | TEXT / INTEGER | |

### 4.2. `group_members`

Mỗi dòng = một **thành viên** trong nhóm (liên kết `person` có thể là bạn bè hoặc chỉ tên).

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | UUID |
| `group_id` | TEXT NOT NULL FK → `groups.id` | ON DELETE CASCADE |
| `friend_id` | TEXT NULL FK → `friends.id` | NULL nếu nhập tay |
| `display_name` | TEXT NOT NULL | Denormalize để hiển thị |
| `role` | TEXT NOT NULL | `owner` \| `member` |
| `joined_at` | TEXT / INTEGER | |
| `left_at` | TEXT NULL | Khi đã rời (lịch sử) |
| `leave_approved_by` | TEXT NULL FK → `group_members.id` | |
| `created_at` | TEXT / INTEGER | |

**Unique:** `UNIQUE(group_id, friend_id)` nếu `friend_id` NOT NULL (tuỳ policy).

**Index:** `CREATE INDEX idx_gm_group ON group_members(group_id);`

### 4.3. `group_invites`

Lời mời vào nhóm (inbox).

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | |
| `group_id` | TEXT NOT NULL FK | |
| `inviter_member_id` | TEXT NOT NULL FK → `group_members.id` | |
| `invitee_friend_id` | TEXT NOT NULL FK → `friends.id` | Hoặc map sang local user |
| `status` | TEXT NOT NULL | `pending` \| `accepted` \| `declined` \| `expired` |
| `pending_sync` | INTEGER NOT NULL DEFAULT 0 | Chờ gặp hub |
| `created_at` | TEXT / INTEGER | |
| `responded_at` | TEXT NULL | |

---

## 5. Bảng chi tiêu (mục)

### 5.1. `expense_items`

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | |
| `group_id` | TEXT NOT NULL FK → `groups.id` | |
| `created_by_member_id` | TEXT NOT NULL FK → `group_members.id` | |
| `title` | TEXT NOT NULL | |
| `amount_total` | INTEGER NOT NULL | Đồng |
| `category` | TEXT NULL | |
| `note` | TEXT NULL | |
| `external_payer_note` | TEXT NULL | Người trả ngoài nhóm — chỉ note |
| `status` | TEXT NOT NULL | `draft` \| `open` \| `locked` \| `settled` (mở rộng) |
| `split_mode` | TEXT NOT NULL DEFAULT 'equal' | `equal` \| `percent` \| `fixed` … |
| `tombstone_at` | TEXT NULL | Xóa mềm — ẩn UI khi đồng bộ |
| `delete_proposed_at` | TEXT NULL | Đang chờ đồng ý tombstone |
| `conflict_flag` | INTEGER NOT NULL DEFAULT 0 | Lệch với hub |
| `created_at` | TEXT / INTEGER | |
| `updated_at` | TEXT / INTEGER | |

**Index:** `CREATE INDEX idx_exp_group ON expense_items(group_id);`

### 5.2. `expense_participants`

**Ứng viên / participant** cho mục (định nghĩa “xuất hiện trong mục” theo spec §8).

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | |
| `expense_id` | TEXT NOT NULL FK → `expense_items.id` | ON DELETE CASCADE |
| `member_id` | TEXT NOT NULL FK → `group_members.id` | |
| `invited_at` | TEXT / INTEGER | |
| `acceptance` | TEXT NOT NULL | `invited` \| `accepted` \| `declined` |
| `accepted_at` | TEXT NULL | |
| `share_amount` | INTEGER NULL | Phần gánh (đồng), tính sau khi accept + rule |
| `share_percent` | INTEGER NULL | Phần trăm ×100 nếu cần |

**Unique:** `UNIQUE(expense_id, member_id)`

### 5.3. `expense_payers`

Ai **ứng** bao nhiêu (nhiều payer).

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | |
| `expense_id` | TEXT NOT NULL FK → `expense_items.id` | ON DELETE CASCADE |
| `member_id` | TEXT NOT NULL FK → `group_members.id` | Người trong nhóm ứng |
| `amount` | INTEGER NOT NULL | Đồng |

**Unique:** `UNIQUE(expense_id, member_id)` (một người một dòng payer / mục)

**Ràng buộc nghiệp vụ (app layer):** tổng `amount` ≈ `expense_items.amount_total` (trừ tip — theo policy).

---

## 6. Thanh toán với trưởng nhóm & hoàn trả

### 6.1. `payments_to_leader`

Báo trả / xác nhận (có thể gắn **theo nhóm** hoặc **theo expense** — chốt sản phẩm).

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | |
| `group_id` | TEXT NOT NULL FK | |
| `payer_member_id` | TEXT NOT NULL FK | Người báo đã trả |
| `leader_member_id` | TEXT NOT NULL FK | Trưởng nhóm nhận |
| `amount` | INTEGER NOT NULL | |
| `expense_id` | TEXT NULL FK | NULL = góp vào tổng net chung |
| `status` | TEXT NOT NULL | `reported` \| `confirmed` \| `rejected` |
| `reported_at` | TEXT / INTEGER | |
| `resolved_at` | TEXT NULL | |
| `reject_reason` | TEXT NULL | |

### 6.2. `treasurer_reimbursements`

Trưởng nhóm **hoàn** cho người đã ứng.

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | |
| `group_id` | TEXT NOT NULL FK | |
| `payer_member_id` | TEXT NOT NULL FK | Người nhận hoàn |
| `amount` | INTEGER NOT NULL | |
| `status` | TEXT NOT NULL | `pending` \| `sent` \| `confirmed` |
| `created_at` | TEXT / INTEGER | |
| `confirmed_at` | TEXT NULL | |

---

## 7. Event log (đồng bộ & audit)

### 7.1. `sync_events`

Append-only; merge trên hub.

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `event_id` | TEXT PK | UUID |
| `group_id` | TEXT NOT NULL FK | |
| `group_version_after` | INTEGER NULL | Sau merge (hub) |
| `event_type` | TEXT NOT NULL | Xem danh mục §11 spec |
| `actor_member_id` | TEXT NULL FK | |
| `payload_json` | TEXT NOT NULL | JSON chi tiết |
| `created_at` | TEXT / INTEGER | `timestamp` thiết bị |
| `received_at` | TEXT NULL | Khi nhận từ hub |

**Index:** `CREATE INDEX idx_sync_group_ver ON sync_events(group_id, group_version_after);`

### 7.2. `sync_outbox` (tuỳ chọn)

Event chờ gửi khi chưa gặp hub.

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | |
| `event_id` | TEXT NOT NULL | Trùng hoặc map `sync_events` |
| `group_id` | TEXT NOT NULL | |
| `payload_json` | TEXT NOT NULL | |
| `created_at` | TEXT / INTEGER | |

---

## 8. Xóa mục & xung đột

### 8.1. `expense_delete_votes`

Ai đã **đồng ý** tombstone.

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `expense_id` | TEXT NOT NULL FK | |
| `member_id` | TEXT NOT NULL FK | |
| `vote` | TEXT NOT NULL | `agree` \| `disagree` |
| `voted_at` | TEXT / INTEGER | |

**PK:** `(expense_id, member_id)`

---

## 9. Rời nhóm (yêu cầu)

### 9.1. `member_leave_requests`

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | |
| `group_id` | TEXT NOT NULL FK | |
| `member_id` | TEXT NOT NULL FK | Người xin rời |
| `status` | TEXT NOT NULL | `pending` \| `approved` \| `rejected` |
| `requested_at` | TEXT / INTEGER | |
| `resolved_at` | TEXT NULL | |
| `resolver_member_id` | TEXT NULL FK | Chủ duyệt |

---

## 10. Hoạt động / feed (tuỳ chọn)

Có thể **không lưu** mà `SELECT` từ `sync_events` + join. Nếu cần hiệu năng:

### 10.1. `activity_feed_cache`

| Cột | Kiểu | Ghi chú |
|-----|------|---------|
| `id` | TEXT PK | |
| `group_id` | TEXT NULL | NULL = global |
| `event_id` | TEXT NOT NULL FK → `sync_events.event_id` | |
| `summary_text` | TEXT NOT NULL | Hiển thị nhanh |
| `created_at` | TEXT / INTEGER | |

---

## 11. View / truy vấn gợi ý (không phải bảng)

- **`v_expense_net_per_member`:** Cộng `share_amount` và `expense_payers.amount` theo `group_id` để hiển thị **Tổng hợp trưởng nhóm** (`net = share_sum − advance_sum` theo §7.4 spec).
- **Điều kiện rời nhóm:** `NOT EXISTS` bản ghi trong `expense_participants` / `expense_payers` join `expense_items` where `group_id = ?` và `tombstone_at IS NULL`.

---

## 12. `app_metadata`

Key-value toàn app.

| Cột | Kiểu |
|-----|------|
| `key` | TEXT PK |
| `value` | TEXT |

Ví dụ: `schema_version` → `1`; `last_sync_at` → ISO time (tuỳ).

---

## 13. Phiên bản migration

| `schema_version` | Ghi chú |
|------------------|---------|
| `1` | Bảng cốt lõi: friends, groups, group_members, expense_*, payments*, sync_events |

Migration Drift/sqflite tăng dần `schema_version` trong `app_metadata`.

---

## 14. Liên kết tài liệu

- Đặc tả nghiệp vụ: `docs/CHIA_TIEN_PRODUCT_SPEC.md`
- Màn hình & Figma: `docs/FIGMA_DESIGN_PROMPTS.md`
- Triển khai SQLite (Drift): `docs/DATABASE_SETUP.md` — file `lib/core/database/`

**Phiên bản schema doc:** 1.0 — 2026-04-03
