# Kiến trúc chia sẻ LAN (Chia tiền)

Tài liệu thay thế **`BLUETOOTH_SYNC_ARCHITECTURE.md`** cho pivot sản phẩm mới:

- **Chủ hội (Máy A)** nhập liệu, tính toán, quản lý nhóm trên app (**Hive**, không SQLite).
- Khi muốn cho thành viên xem → **bật phiên Share** (HTTP server tạm) → hiện **QR**.
- **Thành viên (Máy B)** quét QR → tải **snapshot** tại thời điểm đó → **chỉ xem** (read-only).
- Muốn cập nhật → chủ **Share lại**; thành viên quét QR mới.
- **Không** có chiều member → chủ; **không** merge / xung đột.

Triển khai code: `lib/data/share/`, `lib/presentation/providers/share_session_provider.dart`.  
Kiến trúc tổng thể: **`docs/CLEAN_ARCHITECTURE.md`**.

---

## 1. Mô hình tổng quan

```mermaid
sequenceDiagram
  participant Host as Máy A — Chủ
  participant Srv as HTTP server (tạm)
  participant Guest as Máy B — Thành viên

  Host->>Host: Nhập / sửa nhóm trên Hive
  Host->>Srv: Bật Share (token + TTL)
  Host->>Guest: QR chia://view?h=&p=&t=&g=

  Guest->>Srv: GET /view/{token}/manifest
  Srv-->>Guest: metadata (exportedAt, groupVersion, hostName)
  Guest->>Srv: GET /view/{token}/bundle
  Srv-->>Guest: JSON snapshot (gzip nếu lớn)
  Guest->>Guest: Lưu cache local, mở UI readOnly

  Host->>Srv: Tắt Share / hết TTL
  Note over Guest: Xem offline bản đã tải; quét lại để cập nhật
```

| Vai trò | Ghi dữ liệu | Share | Quét QR nhận snapshot |
|---------|-------------|-------|------------------------|
| Chủ hội | Có (Hive chính) | Có | Không (trừ khi test) |
| Thành viên xem | Không (chỉ cache snapshot) | Không | Có |

---

## 2. Thay đổi so với spec BLE cũ

| BLE / multi-sync (cũ) | LAN share (mới) |
|----------------------|-----------------|
| Mỗi máy có bản sao, merge delta | Chỉ chủ ghi; member cache snapshot |
| `sync_events` + hub merge | Bundle export một lần; không merge |
| Thành viên báo trả / chấp nhận mục trên app | **Chủ** cập nhật; member chỉ xem kết quả |
| Phiên BLE lần lượt | Phiên HTTP song song (nhiều GET) |
| Cần gặp hub để đồng bộ | Cần chủ **Share lại** để cập nhật |

---

## 3. QR & deep link

### 3.1. Payload

```
chia://view?h=192.168.1.10&p=9847&t=<token>&g=<groupId>
```

| Tham số | Ý nghĩa |
|---------|---------|
| `h` | IPv4 LAN của máy chủ |
| `p` | Cổng HTTP (mặc định `9847`) |
| `t` | Token phiên (32 ký tự hex) |
| `g` | UUID nhóm được export |

Parse / build: `lib/share/share_uri.dart`.

### 3.2. Bảo mật phiên

- Token ngẫu nhiên, **chỉ hợp lệ khi server đang bật**.
- TTL mặc định **5 phút** (`ShareConfig.sessionTtl`); chủ có thể gia hạn hoặc dừng sớm.
- Server bind `0.0.0.0` — chỉ dùng trong LAN / hotspot tin cậy.
- MVP: HTTP cleartext; Android cần `network_security_config` cho IP LAN (xem §8).

---

## 4. HTTP API (host)

Base: `http://{h}:{p}`

| Method | Path | Mô tả |
|--------|------|-------|
| `GET` | `/view/{token}/health` | `{ "ok": true }` — kiểm tra phiên còn sống |
| `GET` | `/view/{token}/manifest` | Metadata nhẹ trước khi tải bundle |
| `GET` | `/view/{token}/bundle` | Snapshot JSON đầy đủ |

**Không có `POST`** — one-way, không conflict.

### 4.1. Manifest (ví dụ)

```json
{
  "v": 1,
  "groupId": "uuid",
  "groupTitle": "Đà Lạt 2026",
  "groupVersion": 12,
  "exportedAt": "2026-06-07T14:30:00.000Z",
  "hostDisplayName": "An",
  "readOnly": true,
  "currencyCode": "VND"
}
```

### 4.2. Lỗi

| HTTP | Body |
|------|------|
| 404 | Token sai hoặc phiên đã tắt |
| 410 | Phiên hết TTL |

---

## 5. Định dạng bundle (`ShareBundle`)

File logic: `lib/share/share_bundle.dart`. Schema version **`bundleVersion: 1`**.

```json
{
  "bundleVersion": 1,
  "exportedAt": "2026-06-07T14:30:00.000Z",
  "exportedBy": {
    "devicePublicId": "uuid",
    "displayName": "An"
  },
  "readOnly": true,
  "group": { },
  "members": [ ],
  "expenseItems": [ ],
  "expenseParticipants": [ ],
  "expensePayers": [ ],
  "paymentsToLeader": [ ],
  "treasurerReimbursements": [ ],
  "computed": {
    "memberNets": [ ]
  }
}
```

### 5.1. Bảng **có** trong bundle (hiển thị xem)

| Nguồn DB | Ghi chú |
|----------|---------|
| `groups` | Một nhóm (`g` từ QR) |
| `group_members` | Denormalize tên hiển thị |
| `expense_items` | Bỏ mục `tombstone_at` khác null |
| `expense_participants` | |
| `expense_payers` | |
| `payments_to_leader` | Trạng thái báo trả / xác nhận |
| `treasurer_reimbursements` | Hoàn trả người ứng |
| `computed.memberNets` | Từ `LedgerRepository.computeMemberNets` — tránh tính lại lệch |

### 5.2. Bảng **không** export

| Bảng | Lý do |
|------|-------|
| `friends`, `friend_invites` | Không cần cho màn xem nhóm |
| `group_invites` | Chủ quản lý mời |
| `sync_events`, `sync_outbox` | Không còn sync phân tán |
| `expense_delete_votes`, `member_leave_requests` | Thao tác ghi — member không có quyền |
| `activity_feed_cache` | Có thể derive từ bundle hoặc bỏ |

---

## 6. Lưu snapshot phía thành viên

**Không** import vào bảng `groups` chính — tránh nhầm nhóm tự tạo vs nhóm đang xem.

### 6.1. `ShareViewStore`

- Thư mục: `{appDocuments}/share_views/`
- Mỗi lần nhận: `{snapshotId}.json` + index trong `share_views/index.json`
- `ViewSession` (`lib/share/share_models.dart`):
  - `snapshotId`, `groupId`, `groupTitle`, `exportedAt`, `hostDisplayName`, `groupVersion`, `filePath`
  - `readOnly: true` (luôn)

### 6.2. UI read-only

Một `ViewSessionScope` (Provider) hoặc tham số `readOnly` trên route:

| Màn hình | Khi `readOnly` |
|----------|----------------|
| `GroupDetailScreen` | Ẩn FAB thêm mục, menu sửa/xóa |
| `AddExpenseScreen` | Không navigate tới |
| `PaymentConfirmationScreen` | Chỉ xem trạng thái |
| `LeaderSummaryScreen` | Xem bảng net |
| Banner | *"Dữ liệu lúc {exportedAt} — quét QR mới để cập nhật"* |

Repository đọc từ bundle: `ShareViewRepository` (phase 2) — hoặc tạm map `ShareBundle` → model UI.

---

## 7. Cấu trúc `lib/share/`

```
lib/share/
  share_config.dart       # Port, TTL, path API
  share_models.dart       # ShareSessionPhase, ViewSession, manifest DTO
  share_uri.dart          # chia://view parse / build
  share_bundle.dart       # Export từ Drift + JSON ser/de
  share_server.dart       # LocalShareServer (HttpServer)
  share_client.dart       # Tải manifest + bundle
  share_view_store.dart   # Cache snapshot trên máy xem
  share_coordinator.dart  # ChangeNotifier: bật/tắt phiên host
```

### 7.1. Luồng host (`ShareCoordinator`)

1. `startShare(groupId)` → tạo token, build bundle, start server.
2. Lấy IP LAN (`network_info_plus` — phase 2).
3. `qrPayload` → hiển thị `QrImageView`.
4. `stopShare()` hoặc TTL → `LocalShareServer.stop()`.

### 7.2. Luồng guest

1. Quét QR → `ShareViewUri.parse`.
2. `ShareClient.fetchManifest` → xác nhận nhóm đúng.
3. `ShareClient.fetchBundle` → `ShareViewStore.save`.
4. Navigate `GroupDetailScreen` với `ViewSession` + `readOnly: true`.

---

## 8. Platform & phụ thuộc

| Package | Mục đích |
|---------|----------|
| `http` | Client tải bundle |
| `network_info_plus` | IP Wi-Fi (phase 2) |
| `qr_flutter`, `mobile_scanner` | Đã có |

Server: `dart:io` `HttpServer` (không cần Shelf cho MVP).

**Android** `android/app/src/main/res/xml/network_security_config.xml`:

```xml
<network-security-config>
  <base-config cleartextTrafficPermitted="false" />
  <domain-config cleartextTrafficPermitted="true">
    <domain includeSubdomains="true">192.168.0.0</domain>
    <!-- Thực tế: dùng debug manifest hoặc cho phép cleartext cho user LAN -->
  </domain-config>
</network-security-config>
```

Thực tế MVP thường bật `android:usesCleartextTraffic="true"` cho debug/LAN hoặc whitelist theo IP trong `network_security_config`.

**iOS** `Info.plist`: `NSLocalNetworkUsageDescription`, `NSBonjourServices` (nếu sau này dùng mDNS).

---

## 9. Kế hoạch refactor từ `lib/sync/`

### Phase 0 — Tài liệu & skeleton (hiện tại)

- [x] `docs/LAN_SHARE_ARCHITECTURE.md`
- [x] `lib/share/*` skeleton (`share_bundle`, `share_server`, `share_client`, `share_coordinator`, …)
- [x] Deprecate note trong `BLUETOOTH_SYNC_ARCHITECTURE.md`
- [x] Dependency `http` trong `pubspec.yaml`

### Phase 1 — Host share hoạt động

- [x] `ShareBundle.build` export từ Hive
- [x] `LocalShareServer` phục vụ manifest + bundle
- [x] Màn `ShareSessionScreen` (thay `BluetoothSyncScreen` cho chủ)
- [x] Lấy IP LAN thật (`resolveLanHostIp`)

### Phase 2 — Guest nhận & xem

- [x] Quét `chia://view` trong `friend_qr_scan_screen`
- [x] `ShareViewStore` + danh sách “Nhóm đang xem”
- [x] `ShareViewRepository` / adapter đọc bundle cho UI hiện có
- [x] `readOnly` trên các màn nhóm

### Phase 3 — Dọn sync cũ

- [x] Gỡ `SyncCoordinator` khỏi `main.dart` (không còn `lib/sync/`)
- [x] Xóa code BLE (`lib/sync/`, transport, `bluetooth_sync_screen`)
- [x] Gỡ pubspec: `flutter_blue_plus`, `flutter_ble_peripheral`, `ble_gatt_server`, `permission_handler`, Drift/SQLite
- [x] Cập nhật `CHIA_TIEN_PRODUCT_SPEC.md` §2, §4 (member view-only)
- [x] `sync_events` / SQLite schema deprecated — xem `LOCAL_DATABASE_SCHEMA.md`

### Mapping file cũ → mới

| Cũ (`lib/sync/`) | Mới (`lib/share/`) |
|------------------|-------------------|
| `sync_coordinator.dart` | `share_coordinator.dart` |
| `sync_transport.dart` | Không cần interface transport — server/client tách file |
| `sync_models.dart` | `share_models.dart` |
| `sync_config.dart` | `share_config.dart` |
| `group_snapshot_json.dart` | `share_bundle.dart` |
| `flutter_ble_transport.dart` | `share_server.dart` + `share_client.dart` |
| `device_identity.dart` | Giữ; dùng `exportedBy.devicePublicId` |
| `bluetooth_sync_screen.dart` | `share_session_screen.dart` (tạo mới) |

---

## 10. UX copy gợi ý

**Chủ — bật Share**

> Chia sẻ để mọi người **xem** sổ nhóm trên điện thoại của họ. Họ **không thể sửa** — bạn vẫn là người quản lý. Bật lại chia sẻ sau mỗi lần cập nhật.

**Thành viên — sau khi tải**

> Đang xem bản lúc **{time}**. Hỏi chủ quét mã mới nếu cần số liệu mới nhất.

---

## 11. Liên kết

- Schema DB: `docs/LOCAL_DATABASE_SCHEMA.md`
- Đặc tả: `docs/CHIA_TIEN_PRODUCT_SPEC.md` (v1.3)
- BLE (deprecated): `docs/BLUETOOTH_SYNC_ARCHITECTURE.md`

**Phiên bản doc:** 1.1 — 2026-06-07 (Phase 1–3 hoàn tất)
