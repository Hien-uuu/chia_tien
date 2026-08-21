# Chia tiền — Đặc tả sản phẩm (bản đã chỉnh sửa)

Tài liệu này gom **logic nghiệp vụ**, **chia sẻ LAN (snapshot read-only)**, **offline & lưu local**, và **ánh xạ giao diện hiện có**. Cuối file là **góc nhìn BA** (phần cần chốt, rủi ro, câu hỏi mở).

> **Pivot 2026-06:** Không còn đồng bộ BLE đa máy. Chi tiết kỹ thuật: `docs/LAN_SHARE_ARCHITECTURE.md`. BLE cũ: `docs/BLUETOOTH_SYNC_ARCHITECTURE.md` (deprecated).

---

## 1. Mục tiêu sản phẩm

- **Quản lý và chia tiền** trong nhóm, **không phụ thuộc internet/cloud** trong giai đoạn đầu.
- **Chủ nhóm (Máy A)** nhập / sửa / đối soát trên app với **Hive** local.
- **Thành viên (Máy B)** quét QR `chia://view` → tải **snapshot** tại thời điểm share → **chỉ xem** (read-only). Cập nhật = chủ **share lại**, thành viên quét QR mới.
- Giai đoạn hiện tại ưu tiên **chi tiêu “trả sau”** (đã chốt hoạt động → nhập bill → chia → đối soát). Giai đoạn sau mở rộng **“tính trước khi đi”** (planned expense) **không cần đổi kiến trúc cốt lõi** nếu dùng **event log + trạng thái mục** trên máy chủ.

---

## 2. Kiến trúc chia sẻ LAN (đã chốt)

### 2.1. Mô hình một người ghi (single writer)

| Vai trò | Ghi dữ liệu | Nhận cập nhật |
|---------|-------------|---------------|
| **Chủ nhóm** | Có — Hive trên máy chủ | Tự sửa trên app |
| **Thành viên xem** | Không — chỉ cache snapshot JSON | Quét QR mới từ chủ |

- Chủ bật **phiên Share** (HTTP server tạm + token + TTL) → QR chứa IP, port, token, `groupId`.
- Thành viên `GET /view/{token}/manifest` + `GET /view/{token}/bundle` → lưu `share_views/` → UI `readOnly`.
- **Không** merge delta, **không** xung đột giữa máy thành viên.

### 2.2. Event log trên máy chủ

Chủ vẫn có thể dùng **event / version** nội bộ cho audit và export bundle (`groupVersion` trong snapshot). Các quy tắc event (mục 9, 11) áp dụng **trên máy chủ**; thành viên chỉ thấy **kết quả đã tính** trong snapshot.

---

## 3. Vai trò & quyền

| Vai trò | Quyền cốt lõi |
|---------|----------------|
| **Chủ nhóm (= trưởng nhóm / người thu hộ)** | Tạo nhóm; mời từ **danh bạ bạn bè**; thu hồi lời mời (theo policy); tạo/sửa **danh sách & mục chi**; cấu hình **ai ứng tiền / ai tham gia chia / cách chia**. Xem **bảng tổng hợp net** (mục 7.4): **ai phải nộp cho mình bao nhiêu**, **mình phải trả lại ai bao nhiêu** sau khi đã **bù trừ ứng vs phần gánh**. **Là điểm thu** các khoản còn phải nộp; **xác nhận** khi thành viên báo đã trả. **Hoàn trả** cho người có số dư **âm** (đã ứng nhiều hơn phần gánh) theo bảng net. **Merge event trên hub** (nguồn chân lý khi đồng bộ). |
| **Thành viên (xem snapshot)** | Quét QR từ chủ → chọn tên trong nhóm → xem **số net**, lịch sử chi, tổng hợp trưởng nhóm ở chế độ **read-only**. **Không** sửa mục, **không** báo trả / xác nhận thanh toán trên app (chủ cập nhật trên máy chủ). |
| **Thành viên (chủ nhóm — cùng máy chủ)** | Toàn quyền như chủ: nhập liệu, đối soát, share lại cho người khác xem. |

**Trưởng nhóm:** mặc định **trùng chủ nhóm**. Sau này có thể tách vai (ủy quyền thu hộ) nếu cần — vẫn chỉ **một** điểm thu hộ được chốt tại một thời điểm.

**Người tạo mục** (nếu cho phép thành viên tạo): **được đề xuất xóa** như chủ nhóm, **đã chốt** rule: **chỉ đề xuất xóa/xóa mềm khi chưa có xác nhận thanh toán liên quan**; nếu đã có xác nhận thì **bắt buộc dùng reverse event** (phiếu hoàn tác có log), **không xóa cứng** để giữ audit.

---

## 4. Bạn bè, lời mời nhóm, chấp nhận

### 4.1. Lời mời

Payload tối thiểu: `groupId`, `inviterId`, `createdAt`, tùy chọn `expiresAt`.

### 4.2. Trạng thái

- **Gửi** → **Chấp nhận / Từ chối** qua **QR** (`chia://invite` / `chia://invite-ack`) — lưu local trên từng máy (Hive).
- **Vào nhóm để xem số liệu**: không qua lời mời membership tự động; thành viên **quét QR share** `chia://view` từ chủ (có thể sau khi đã là bạn trong danh bạ).

### 4.3. Gắn UI

- Tab **Bạn bè**, màn **Thêm bạn** (danh bạ + QR note) là nguồn để **mời**.

---

## 5. Danh sách chi tiêu & “chấp nhận mục”

### 5.1. Định nghĩa

- **Chủ nhóm** chọn **danh sách ứng viên tham gia** mục (multi-select).
- **Chỉ thành viên trong nhóm** mới có thể **chấp nhận** tham gia mục.
- **Chấp nhận mục** = **cam kết gánh phần chia** cho mục đó (không phải “xem cho vui”).

### 5.2. Chia tiền

- **Mặc định**: chia **đều** trong tập **đã chấp nhận**.
- **Mở rộng** (sau): chia **theo %**, **theo số tiền cố định**, **trừ người không dùng** — “đều” chỉ là một chế độ.

### 5.3. Ràng buộc logic

- Không ai bị tính tiền nếu **chưa chấp nhận** mục (dù có trong danh sách ứng viên).

---

## 6. Nhiều người ứng tiền + người ngoài nhóm (ghi chú)

### 6.1. Ba lớp dữ liệu cho mỗi mục

1. **Tổng mục** (ví dụ 500.000đ).
2. **Người ứng tiền (payers)**: một hoặc nhiều; mỗi người một **số tiền đã ứng**; tổng ứng **khớp tổng mục** (hoặc có **quy tắc tip/bù trừ** — cần chốt).
3. **Người gánh phần chia**: chỉ **thành viên đã chấp nhận** mục.

### 6.2. Người ngoài nhóm

- **Chỉ ghi chú** (hiển thị trong chi tiết mục, ví dụ: “Người trả ngoài nhóm: …”).
- **Không** đưa vào **sổ nợ giữa thành viên** (trừ khi sau này thêm “khách ảo”).

### 6.3. Nhiều người ứng — **đã chốt: một cửa qua trưởng nhóm**

- Mục vẫn ghi **đầy đủ ai ứng bao nhiêu** (nhiều payer) để **sổ sách minh bạch** và để bước sau **hoàn trả đúng người**.
- **Đối với phần các thành viên phải đóng** (sau khi chia): họ **không** trả lẻ từng người ứng; **mọi khoản đóng gom về trưởng nhóm**.
- **Người ứng** không xác nhận từng lần thành viên trả; họ được **hoàn tiền từ trưởng nhóm** sau kỳ thu (luồng riêng: báo đã nhận hoàn trả / trưởng nhóm xác nhận — tùy MVP).

---

## 7. Luồng thanh toán & trạng thái (**đã chốt**)

### 7.1. Thành viên đóng phần của mình

1. Thành viên **báo đã trả cho trưởng nhóm** (đúng số phần phải trả theo sổ — có thể theo từng mục hoặc theo tổng nợ với trưởng nhóm, tùy thiết kế màn hình).
2. **Trưởng nhóm** xác nhận hoặc từ chối (có thể kèm lý do).
3. Trạng thái gợi ý giống luồng hai bên:

| Trạng thái | Ý nghĩa |
|------------|---------|
| `Chưa trả` | Chưa báo với trưởng nhóm |
| `Đã báo trả (chờ trưởng nhóm)` | Chờ xác nhận |
| `Đã xác nhận` | Trưởng nhóm xác nhận đã nhận |
| `Từ chối` | Trưởng nhóm từ chối; cần xử lý tiếp |

### 7.2. Sau khi thu: **hoàn trả người đã ứng tiền**

- Trưởng nhóm **chi trả lại** cho từng người đã ứng (ngoài đời: chuyển khoản / tiền mặt).
- Trong app: ghi nhận **lệnh hoàn trả / đã hoàn** (event + trạng thái) để sổ **khép**: ai đã được trả lại bao nhiêu, còn nợ hoàn trả cho ai.

### 7.3. UI

Màn **Xác nhận thanh toán** điều chỉnh semantic: **người nhận tiền mặc định là trưởng nhóm** (không còn chọn nhiều payer cho từng lần báo trả của thành viên).

### 7.4. Tổng hợp nhóm: **quy về trưởng nhóm** (một số net / bù ứng) (**đã chốt**)

Trong **mỗi nhóm** (và sau này có thể lọc theo **kỳ hoạt động** hoặc danh sách chi), có chức năng **gộp tất cả các mục** đủ điều kiện vào **một bảng đối soát** với **trưởng nhóm**, để tiện thu–chi **một lần** thay vì bám từng mục.

#### 7.4.1. Dữ liệu gốc (vẫn là từng mục)

- Với mỗi mục đã có **phần gánh** (sau khi thành viên chấp nhận) và **ai ứng bao nhiêu**, hệ thống cộng dồn theo từng người `i` trong nhóm:
  - **`share_i`** = tổng **phần phải gánh** của `i` trên các mục có mặt (theo rule chia từng mục).
  - **`advance_i`** = tổng **tiền đã ứng** (đã chi hộ) của `i` trên các mục có ghi nhận `i` là payer (kể cả trưởng nhóm nếu tự ứng).

*(Người ngoài nhóm chỉ note → không vào `share`/`advance` nội bộ.)*

#### 7.4.2. Số net một dòng cho mỗi người

**Định nghĩa chốt:** `net_i = share_i − advance_i` (phần phải gánh trừ đi tổng đã ứng trên các mục đang gộp).

- **`net_i > 0`**: Tổng phần gánh **lớn hơn** tổng đã ứng → `i` **còn nợ quỹ** (theo nghĩa đối soát với trưởng nhóm) số tiền **`net_i`** → thực tế **`i` nộp cho trưởng nhóm** `net_i` (sau khi đã “trừ” phần đã ứng trong từng mục).
- **`net_i < 0`**: Đã ứng **nhiều hơn** phần phải gánh → **`-net_i`** là số **trưởng nhóm cần hoàn** cho `i` (đúng tinh thần “trừ khoản nợ, ngược lại thì được nhận lại”).
- **`net_i = 0`**: **Khớp** — không phải nộp thêm, không được nhận thêm từ quỹ (trừ các khoản đã báo trả / xác nhận riêng nếu tracking tách bạch — ưu tiên hiển thị **số còn lại** sau chứng từ đã xác nhận, xem 7.4.4).

**Trưởng nhóm** áp dụng **cùng công thức** nếu họ vừa là thành viên gánh vừa payer — không ngoại lệ logic.

#### 7.4.3. Giao diện cho trưởng nhóm

- **Danh sách “cần thu”**: các `i` có `net_i > 0`, kèm số tiền (và trạng thái đã báo trả / đã xác nhận nếu có).
- **Danh sách “cần chi” (hoàn)**: các `i` có `net_i < 0`, kèm số **`|net_i|`** cần hoàn.
- Có thể hiển thị thêm **tổng thu dự kiến − tổng hoàn dự kiến** để trưởng nhóm đối chiếu tiền mặt một lần.

#### 7.4.4. Liên hệ với báo trả / xác nhận

- Bảng net là **tính toán từ ledger** các mục; các event **`PaymentToLeaderReported` / `LeaderPaymentConfirmed`** (và hoàn trả payer) là **thực tế đã khớp** trên từng khoản hoặc trên **tổng net** (cần chốt hiển thị: đối soát **theo tổng** hay vẫn drill-down theo mục).
- **Khuyến nghị UX**: luôn cho phép **mở rộng một dòng net** → xem **các mục** đóng góp vào `share` và `advance` (minh bạch, giảm tranh cãi).

#### 7.4.5. Phạm vi gộp (MVP vs sau)

- **MVP**: toàn bộ mục **đang active / chưa khoá sổ** trong nhóm (định nghĩa “đủ điều kiện” cùng rule tombstone).
- **Sau**: lọc theo **hoạt động** / **kỳ** (metadata trên danh sách chi) để chỉ cộng các mục thuộc kỳ đó.

---

## 8. Rời nhóm (**đã chốt**)

### 8.1. Điều kiện bắt buộc

- Thành viên chỉ được **xin rời nhóm** khi **chưa từng xuất hiện trong bất kỳ mục chi tiêu nào** của nhóm đó.

### 8.2. Định nghĩa “xuất hiện trong mục”

**Đã chốt cho triển khai:** Có bất kỳ liên kết nào giữa thành viên và một `expense_item`, gồm: **ứng viên do chủ chọn**, **payer (người ứng)**, **participant đã/kể cả chưa chấp nhận** (đã nằm trong cấu hình mục).  
→ Có một trong các vai trò đó trên **bất kỳ mục nào** thì **không** đủ điều kiện “xin rời thường”.

### 8.3. “Chưa chấp nhận mục” vẫn không vượt điều kiện

- Chỉ **chưa bấm chấp nhận** nhưng **đã bị chủ thêm vào ứng viên / payer của mục** vẫn là **đã xuất hiện trong mục** → không rời theo luồng này, trừ khi chủ **gỡ** họ khỏi mục trước khi phát sinh nợ (event & policy riêng).

### 8.4. Duyệt & lịch sử

- **Duyệt rời nhóm** bởi **chủ nhóm / trưởng nhóm**.
- Sau khi rời: **lịch sử** vẫn ghi **thời điểm rời** và người duyệt.

---

## 9. Xóa mục / audit minh bạch (**đã chốt** — áp dụng máy chủ)

> Với mô hình LAN share, chỉ **chủ** ghi/xóa trên Hive. Thành viên xem snapshot đã export; không có xung đột đa máy. Phần dưới mô tả **policy trên máy chủ** (và dự phòng nếu sau này mở rộng multi-writer).

### 9.1. Vấn đề

Nếu **xóa không có event** hoặc không audit, ledger lệch → không chấp nhận cho công cụ chia tiền.

### 9.2. Cơ chế event (không xóa tức thì toàn mạng)

- **Xóa** là **event**, không phải hiệu ứng tức thời trên mọi máy:  
  **`ExpenseDeleteProposed`** → các bên đồng bộ ý → **`ExpenseTombstoned`** (xóa mềm, vẫn audit).
- **Máy người đề xuất xóa:** mục **ẩn khỏi UI mặc định** hoặc hiển thị **“Đề xuất xóa / chờ đồng bộ”**.
- **Các máy khác:** nhận thông báo dạng *“[Người X] đã xóa mục … — bạn có đồng bộ?”*
  - **Đồng ý** → cùng **tombstone** `expenseId`, **`groupVersion`** tăng, **một ledger thống nhất** trên các máy đã đồng ý và sau sync với hub.
  - **Không đồng ý** → **trên thiết bị đó mục vẫn hiển thị / vẫn tồn tại trong dữ liệu local** cho đến khi có giải pháp; đồng thời vào **trạng thái xung đột** (badge “lệch với nhóm”). Khi **gặp hub**: **quy tắc ưu tiên chủ nhóm chốt** hoặc **màn giải quyết**, tránh kẹt vô hạn.

### 9.3. Ai được đề xuất xóa (**đã chốt**)

- **Chủ nhóm** hoặc **người tạo mục** (nếu là thành viên và được phép tạo mục).
- **Đã chốt an toàn sổ sách:**
  - **Chưa** có xác nhận thanh toán (hoặc chưa có luồng tiền khóa) liên quan → cho phép đề xuất tombstone thông thường.
  - **Đã** có xác nhận thanh toán / luồng tiền → **không xóa cứng**; bắt buộc **reverse event** (hoàn tác có log), giữ **audit**.

---

## 10. Trạng thái mục chi (chuẩn bị cho “tính trước”)

| Trạng thái | Giai đoạn hiện tại | Giai đoạn sau |
|------------|--------------------|---------------|
| `Locked / Actual` | Bill đã chốt, đã có tổng tiền | Có thể thêm `Planned` trước chuyến |
| `Open participation` | Đang chờ thành viên chấp nhận mục | Tương tự cho planned |
| `Settled` | Các nghĩa vụ liên quan mục đã xử lý xong | Giữ nguyên ý |

**“Chấp nhận trước”** khi planned = cam kết sẽ gánh phần khi **khóa bill**.

---

## 11. Danh mục event tối thiểu (gợi ý triển khai)

1. `GroupCreated`  
2. `MemberInvited`  
3. `MemberInviteAccepted` / `MemberInviteDeclined`  
4. `MembershipRevoked` (tùy policy)  
5. `ExpenseListCreated` / `ExpenseItemCreated`  
6. `ExpenseItemUpdated`  
7. `ExpenseParticipationInvited` (ứng viên)  
8. `ExpenseParticipationAccepted`  
9. `ExpenseParticipationDeclined`  
10. `PayersSet` / `SplitRuleSet`  
11. `PaymentToLeaderReported` (thành viên báo đã trả cho trưởng nhóm)  
12. `LeaderPaymentConfirmed` / `LeaderPaymentRejected`  
13. `TreasurerReimbursementRecorded` / `PayerReimbursementConfirmed` (hoàn trả người ứng — tùy gộp tên khi code)  
14. `ExpenseDeleteProposed` / `ExpenseTombstoned`  
15. `MemberLeaveRequested` / `MemberLeaveApproved` / `MemberLeft`  
16. `ExpenseParticipantRemoved` (chủ gỡ ứng viên khỏi mục — tùy policy)  
17. `SyncCheckpoint` (hub phát snapshot — tùy triển khai)

---

## 12. Ánh xạ giao diện hiện có (Flutter)

| Màn / thành phần | Ghi chú logic |
|------------------|---------------|
| Danh sách nhóm | Nhóm chủ (Hive) + mục **“Nhóm đang xem”** (snapshot cache) |
| Nhóm mới | Tạo nhóm trên máy chủ |
| Chi tiết nhóm | Chủ: FAB thêm mục, menu share QR. Thành viên: banner **Chỉ xem** + `exportedAt` |
| Chia sẻ xem | `ShareSessionScreen` — HTTP tạm + QR `chia://view` |
| Quét QR | `friend_qr_scan_screen` — nhận view / invite / pair |
| Thêm chi tiêu | Tạo mục + payers + ứng viên tham gia + rule chia |
| Chi tiết chi tiêu | 3 lớp + trạng thái từng người |
| Xác nhận thanh toán | `PaymentToLeaderReported` → `LeaderPaymentConfirmed/Rejected`; sau đó luồng hoàn trả payer (event 13) |
| Tab Bạn bè / Thêm bạn | Nguồn `MemberInvited` |
| Bottom nav | Tab Lịch sử / Tài khoản: nên bổ sung nhật ký local |

---

## 13. Góc nhìn BA — đánh giá sau **các chốt mới**

### 13.0. Các quyết định đã ghi nhận trong tài liệu (v1.1)

| Chủ đề | Chốt |
|--------|------|
| Xóa mục | Event `ExpenseDeleteProposed` → đồng ý thì `ExpenseTombstoned`; từ chối → mục **vẫn** trên máy đó + xung đột; hub/chủ nhóm chốt cuối. |
| Rời nhóm | Chỉ khi **chưa từng xuất hiện** trong mục nào (định nghĩa đủ 3 vai trò mục 8.2); duyệt chủ/trưởng nhóm. |
| Quyền xóa | Chủ nhóm hoặc người tạo mục; **có tiền đã xác nhận** thì reverse event, không xóa cứng. |
| Luồng tiền | **Một cửa:** thành viên trả cho **trưởng nhóm**; ghi nhiều payer trên mục để **hoàn trả sau** cho đúng người. |
| Tổng hợp nhóm | **Một bảng net** (`share − advance`) cho mọi thành viên + trưởng nhóm; **thu / hoàn** theo số đã bù trừ; drill-down theo mục. |

### 13.1. Quyết định còn mở (nên chốt trước code sâu)

1. **Tổng ứng vs tổng mục**: tip / làm tròn / lẻ; ai “ăn” số lẻ 1 đồng?  
2. **Sửa mục** khi đã có **chấp nhận tham gia** hoặc đã có **báo trả cho trưởng nhóm**: mức cho sửa, có **khóa mục** không?  
3. **Hoàn trả payer**: bắt buộc hai chiều xác nhận (trưởng báo đã chuyển ↔ payer xác nhận nhận) hay chỉ một chiều + ghi chú?  
4. **Gỡ ứng viên khỏi mục**: cho phép khi nào (chưa chấp nhận, chưa khóa bill…)?  
5. **Đồng hồ / thứ tự event**: ưu tiên `groupVersion` trên hub hơn timestamp máy.  
6. **Bảo mật LAN share**: token phiên, TTL, chỉ cùng Wi-Fi?

### 13.2. Rủi ro sản phẩm & vận hành

- **Kỳ vọng “giống online”**: snapshot **không** realtime; thành viên cần **quét lại** khi chủ cập nhật — UI phải nói rõ `exportedAt`.  
- **Cùng mạng LAN**: hai máy phải cùng Wi-Fi (hoặc hotspot); IP đổi → QR mới.  
- **Gian lận / mất niềm tin**: luồng **hai bên xác nhận** giúp nhưng không thay thế **kỷ luật nhóm**; cần **nhật ký** đủ cho tranh chấp nhỏ.  
- **Pháp lý & phi chức năng**: app có thể là “công cụ ghi nhớ & đối soát”; không tự động hóa chuyển khoản trừ khi tích hợp sau.

### 13.3. Tiêu chí nghiệm thu MVP (gợi ý)

- Tạo nhóm offline, thêm bạn, mời, chấp nhận qua QR.  
- Một mục: **nhiều payer** + chia cho người **đã chấp nhận**; tổng nợ với **trưởng nhóm** đúng.  
- Vòng **báo trả cho trưởng nhóm → xác nhận / từ chối** có lịch sử.  
- Vòng **hoàn trả payer** tối thiểu (ghi nhận + trạng thái), dù chưa tích hợp ngân hàng.  
- Chủ share QR → thành viên xem read-only đúng số net; quét lại nhận bản mới.  
- Rời nhóm: **chặn** nếu đã có trong bất kỳ mục nào; cho phép khi sạch + duyệt.

### 13.4. backlog UX còn thiếu (nên có trong roadmap)

- **“Tổng hợp trưởng nhóm”**: bảng net + drill-down mục + trạng thái đối soát với `PaymentToLeader…`.  
- **Xóa snapshot cache** / quản lý nhiều bản xem cùng nhóm.  
- **Hộp thư lời mời** đầy đủ hơn.  
- **Nhật ký nhóm** (filter theo mục, theo người) trên máy chủ.  
- **Export** JSON từ Hive (backup chủ).

### 13.5. Checklist stakeholder (cập nhật sau v1.1)

- [x] Mô hình **multi-payer hiển thị trên mục** + **thu về trưởng nhóm** + **hoàn trả payer sau** + **bảng tổng hợp net** (share − advance).  
- [ ] Chốt **làm tròn** và tip.  
- [x] **Policy xóa / tombstone / từ chối đồng bộ / chủ nhóm chốt cuối** (đã mô tả mục 9).  
- [x] **Điều kiện rời nhóm**: chưa từng xuất hiện trong mục nào; duyệt chủ/trưởng.  
- [ ] Chốt **ưu tiên xung đột** khi hai máy sửa cùng mục (ngoài xóa).  
- [ ] Chốt **hai chiều hay một chiều** cho hoàn trả payer.  
- [x] MVP **“trả sau”**; planned expense **phase 2** (mục 10).

### 13.6. Nhận xét BA (có “oke” không?)

- **Mô hình trưởng nhóm thu hộ + hoàn trả payer:** Rất **ổn** cho nhóm bạn bè offline: ít nhánh UI, ít tranh “trả nhầm người ứng”, sổ vẫn minh bạch **ai ứng bao nhiêu**. Rủi ro vận hành là **niềm tin vào trưởng nhóm** — phù hợp use case; sau có thể thêm xác nhận hai bên ở bước hoàn trả.  
- **Rời nhóm siết theo “chưa từng xuất hiện trong mục”:** **Rõ ràng**, dễ implement; cần UI **gỡ ứng viên** nếu chủ thêm nhầm người chưa chấp nhận.  
- **Xóa dạng event + local từ chối:** **Hợp lý** nếu luôn có **đường ra** (hub/chủ chốt) và **badge lệch**; tránh user tưởng đã xóa nhóm mà sổ thực tế khác.  
- **Tỷ lệ hoàn thiện spec:** Đủ để đội dev bắt đầu **schema + event**; phần còn lại chủ yếu là **làm tròn, khóa sửa mục, chi tiết hoàn trả**.  
- **Bảng net (7.4):** **Hợp lý** vì đây là **view cộng dồn** từ từng mục — không mâu thuẫn một cửa trưởng nhóm; cần **hiển thị công thức & drill-down** để user tin tưởng số “một dòng”.

---

*Tài liệu có thể chỉnh sửa theo quyết định chốt của bạn; nên gắn version và ngày khi cập nhật.*

**Phiên bản tài liệu:** 1.3 (LAN share pivot)  
**Ngày:** 2026-06-07
