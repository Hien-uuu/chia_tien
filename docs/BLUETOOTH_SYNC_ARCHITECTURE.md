# Kiến trúc đồng bộ Bluetooth (Chia tiền)

> **Deprecated (2026-06-07):** Dự án pivot sang **chia sẻ snapshot LAN + view-only** cho thành viên.
> Kiến trúc mới: **`docs/LAN_SHARE_ARCHITECTURE.md`** — code trong `lib/data/share/`, `lib/data/datasources/remote/`.
> **`lib/sync/` và dependency BLE đã gỡ** (Phase 3 hoàn tất). Tài liệu này chỉ để tham chiếu lịch sử.

Tài liệu này bám **§2 CHIA_TIEN_PRODUCT_SPEC.md** (bản BLE) và mô tả cách triển khai trong code (`lib/sync/`), phần BLE vật lý có thể thay bằng adapter thật sau.

---

## 1. Mô hình hub (chủ nhóm)

```mermaid
flowchart LR
  subgraph hub["Thiết bị chủ nhóm (Hub)"]
    GV[groupVersion]
    EL[event log đã merge]
    MERGE[Merge delta]
  end
  subgraph members["Thành viên"]
    D1[Delta local]
    D2[Delta local]
  end
  D1 -->|"phiên BLE"| MERGE
  D2 -->|"phiên BLE"| MERGE
  MERGE --> EL
  MERGE --> GV
```

- **Hub** giữ **`groupVersion`** và **chuỗi `sync_events`** là nguồn chân lý sau merge.
- **Thành viên** chỉ gửi **delta** (event có trên máy nhưng chưa có trên hub hoặc bản mới hơn theo quy tắc merge).
- **Không** yêu cầu kết nối liên tục: chỉ cần **phiên đồng bộ** (lần lượt / theo lượt).

---

## 2. Phiên đồng bộ (session)

| Bước | Hub | Thành viên |
|------|-----|------------|
| 1 | Bật “Chủ nhóm / Hub”, có thể **quảng bá** dịch vụ BLE (GATT) hoặc hiển thị mã ghép | Chọn “Thành viên”, **quét** hub |
| 2 | Chấp nhận kết nối theo lượt | Gửi **handshake**: `devicePublicId`, `groupId` (nếu biết), `lastSeenVersion` |
| 3 | Merge delta → tăng `groupVersion`, ghi `sync_events` | Nhận snapshot / danh sách event mới |
| 4 | Ngắt phiên; mỗi máy lưu SQLite local | Tương tự |

Trong app hiện tại, **`SyncCoordinator`** + **`MockBleTransport`** mô phỏng bước 1–4 để UI và luồng metadata hoạt động; **GATT/BLE thật** thay bằng lớp implement `SyncTransport` (xem dưới).

---

## 3. Gói tin tối thiểu (JSON)

Khớp bảng `sync_events` / payload:

```json
{
  "v": 1,
  "kind": "handshake",
  "devicePublicId": "uuid",
  "displayName": "Tên hiển thị",
  "groupId": "optional",
  "lastGroupVersion": 0
}
```

```json
{
  "v": 1,
  "kind": "delta",
  "events": [ { "eventId": "...", "eventType": "...", "payloadJson": "{}" } ]
}
```

Merge policy chi tiết: **mục 11 + BA** trong spec (xung đột).

---

## 4. Kết bạn lần đầu (không Internet)

**Bluetooth không thay thế danh bạ**: theo spec, **bạn bè** vào từ tab Bạn bè / QR note. **Lần đầu gặp** có thể kết hợp:

1. **Mã ngắn + QR** (`FriendPairScreen`): mỗi máy có `device_public_id` (UUID lưu `app_metadata`). Hiển thị **mã 6 ký tự** (hash hiển thị) + QR chứa `chia://pair?d=<uuid>`.
2. Người kia **nhập mã** (hoặc quét QR bằng app camera sau này) + **tên hiển thị** → tạo bản ghi `friends` local.
3. Khi **đồng bộ BLE** sau đó, payload handshake có thể mang thêm **friend id** / **displayName** để các máy **khớp** danh bạ (event `FriendLinked` — có thể bổ sung sau).

**Lưu ý**: hai máy **không** chia sẻ SQLite; chỉ trùng khớp qua **mã/QR + BLE**.

---

## 5. Mở rộng BLE thật

1. Thêm package (ví dụ `flutter_blue_plus`).
2. Implement `SyncTransport` với:
   - **Service UUID** cố định (hằng trong `sync_config.dart`).
   - **Characteristic** ghi/nhận chunk JSON (MTU 20–512 tùy thiết bị).
3. Android: `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`, vị trí (nếu OS yêu cầu để scan).
4. iOS: `NSBluetoothAlwaysUsageDescription` trong `Info.plist`.

Code hiện tại giữ **interface** và **mock** để không chặn build khi chưa cấp quyền / chạy emulator.
