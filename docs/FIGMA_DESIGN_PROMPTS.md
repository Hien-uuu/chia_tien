# Chia tiền — Claymorphism Design System & Stitch AI Prompts

Tài liệu **thay thế hoàn toàn** bản Figma cũ (flat fintech). Mục tiêu: thiết kế lại **toàn bộ UI** theo **Claymorphism** — khối 3D mềm, bóng trong/ngoài, bo góc lớn, nền pastel — đồng bộ **header, button, card, bottom nav** và hỗ trợ **theme sáng + tối**.

**Cách dùng với Stitch AI**
1. Chạy **§2 Master prompt** (design system) **một lần** để Stitch hiểu style chung.
2. Chạy **§3 Component prompts** để tạo thư viện component.
3. Với từng màn hình, copy prompt trong **§5** (kèm `Light` hoặc `Dark` nếu cần cả hai).
4. Gắn screenshot mẫu Claymorphism (ảnh tham chiếu app drawer/search) vào Stitch làm **style reference**.

**Đồng bộ sản phẩm:** `CHIA_TIEN_PRODUCT_SPEC.md` v1.3 · LAN share · không BLE.  
**Code tham chiếu:** `lib/screens/*.dart`, `lib/widgets/app_bottom_nav.dart`.

---

## 1. Bản đồ màn hình (phạm vi thiết kế)

| Flow | Màn hình | File code | Ưu tiên Stitch |
|------|----------|-----------|----------------|
| **Nhóm** | Danh sách (preview + xem tất cả) | `group_list_screen.dart` | P0 |
| | Tất cả nhóm hoạt động | `ActiveGroupsListScreen` | P1 |
| | Tất cả nhóm đang xem | `ViewedGroupsListScreen` | P1 |
| | Tạo nhóm | `group_new_screen.dart` | P0 |
| | Chi tiết nhóm (chủ) | `group_detail_screen.dart` | P0 |
| | Chi tiết nhóm (read-only) | `group_detail_screen.dart` + banner | P0 |
| | Thành viên nhóm | `group_members_screen.dart` | P1 |
| | Tổng hợp trưởng nhóm | `leader_summary_screen.dart` | P0 |
| | Chia sẻ LAN + QR | `share_session_screen.dart` | P0 |
| | Hoàn trả / bảng net | `reimbursement_screen.dart` | P2 |
| | Rời nhóm | `leave_group_screen.dart`, `leave_group_status_screen.dart` | P2 |
| **Chi tiêu** | Thêm mục chi | `add_expense_screen.dart` | P0 |
| | Chi tiết mục chi | `expense_detail_screen.dart` | P0 |
| | Xác nhận thanh toán | `payment_confirmation_screen.dart` | P1 |
| **Bạn bè** | Danh sách bạn | `friends_screen.dart` | P0 |
| | Thêm bạn (nhập tay) | `add_friend_screen.dart` | P1 |
| | Thông tin cá nhân | `edit_profile_screen.dart` | P0 |
| | Mã QR của tôi | `friend_qr_show_screen.dart` | P0 |
| | Quét QR bạn bè | `friend_qr_scan_screen.dart` | P1 |
| | Quét QR xem nhóm | `friend_qr_scan_screen.dart` (viewGroup) | P0 |
| | Gửi / nhận lời mời | `friend_send_invite_screen.dart`, `friend_invite_*` | P2 |
| | Lời mời đến | `friend_incoming_invites_screen.dart` | P2 |
| **Hệ thống** | Hoạt động | `activity_screen.dart` | P1 |
| | Tài khoản / Cài đặt | `settings_screen.dart` | P0 |
| | Bottom navigation | `app_bottom_nav.dart` | P0 |

---

## 2. Design system — Claymorphism (Light & Dark)

### 2.1. Nguyên tắc Clay (bắt buộc mọi màn)

- **Không góc nhọn:** `border-radius` tối thiểu **16px**, card **24–32px**, pill **999px**.
- **Khối “đất sét”:** surface trắng/xám nhạt (light) hoặc xám đậm (dark), có **độ dày** — nhìn như nút bấm phồng hoặc lõm.
- **Bóng kép:**
  - **Outer:** mềm, blur lớn (floating).
  - **Inner:** highlight sáng góc trên-trái + shadow tối góc dưới-phải (inflated 3D).
- **Nền:** gradient pastel nhẹ (light) hoặc gradient navy–charcoal (dark), **không** nền flat một màu.
- **Typography:** Inter — Title 20–24 SemiBold, Body 14–16 Regular, Label 10–12 Medium caps.
- **Khung:** mobile **390×844**, safe area iOS/Android.

### 2.2. Design tokens

#### Light theme

| Token | Giá trị | Ghi chú |
|-------|---------|---------|
| `bg.gradient` | `#E3EEFF` → `#F0E8FF` → `#FFF6E8` | Nền app, góc chéo |
| `surface.clay` | `#F7F8FC` | Card, bar nổi |
| `surface.clayPressed` | `#ECEEF4` | Tab active / pressed |
| `primary` | `#6B5CE7` | Tím mềm (brand) |
| `primary.deep` | `#5243D9` | Gradient nút |
| `accent.mint` | `#5EEAD4` | Positive / pill |
| `text.primary` | `#2D3142` | |
| `text.secondary` | `#6B7280` | |
| `debt` | `#E11D48` | Nợ |
| `credit` | `#059669` | Được nhận / dương |
| `shadow.outer` | `0 16px 32px rgba(107,92,231,0.12)` | |
| `shadow.inner` | inset highlight `#FFFFFF80`, inset shadow `#A3B1C640` | Clay edge |

#### Dark theme

| Token | Giá trị | Ghi chú |
|-------|---------|---------|
| `bg.gradient` | `#141824` → `#1E2235` → `#252A3D` | |
| `surface.clay` | `#2A2F45` | |
| `surface.clayPressed` | `#353B55` | |
| `primary` | `#8B7CF6` | |
| `primary.deep` | `#6D5CE8` | |
| `text.primary` | `#F3F4F8` | |
| `text.secondary` | `#9CA3B8` | |
| `debt` | `#FB7185` | |
| `credit` | `#34D399` | |
| `shadow.outer` | `0 16px 32px rgba(0,0,0,0.45)` | |
| `shadow.inner` | inset `#FFFFFF15`, inset `#00000050` | Glow viền nhẹ |

### 2.3. Master prompt — Design system (chạy đầu tiên trên Stitch)

```
Design a mobile UI design system for Vietnamese expense-splitting app "Chia tiền", Claymorphism style.

Canvas: 390x844 mobile frames. Font: Inter.

STYLE (mandatory Claymorphism):
- Soft pastel gradient background (light: blue-lavender-cream; provide matching dark variant).
- All UI elements look like soft inflated clay: large border-radius (24-32px cards, full pill buttons).
- Dual shadows on every surface: soft outer drop shadow + inner highlights (light top-left) and inner shadows (dark bottom-right) for 3D volume.
- No sharp corners, no flat Material Design cards.
- Playful but trustworthy fintech feel.

COLOR (light theme):
- Background gradient #E3EEFF to #F0E8FF to #FFF6E8
- Clay surfaces #F7F8FC
- Primary purple #6B5CE7, gradient to #5243D9
- Text #2D3142 / secondary #6B7280
- Debt red #E11D48, credit green #059669

COLOR (dark theme variant on separate frame):
- Background #141824 to #252A3D
- Clay surfaces #2A2F45
- Primary #8B7CF6
- Text #F3F4F8

Create a component sheet with labels in Vietnamese where needed.
```

---

## 3. Component library — prompts thống nhất

Dùng **cùng một bộ** component trên mọi màn. Không tự ý đổi header/button giữa các flow.

### 3.1. App background

**Light:**
```
Claymorphism mobile app background, 390x844. Soft diagonal pastel gradient blue #E3EEFF lavender #F0E8FF warm cream #FFF6E8. Subtle noise texture optional. Empty safe area for content. No UI elements.
```

**Dark:**
```
Claymorphism dark mobile background 390x844. Deep navy charcoal gradient #141824 to #252A3D. Soft ambient purple glow. Minimal, premium night mode.
```

### 3.2. Unified header (`ClayHeader`)

**Cấu trúc cố định:** floating clay bar (margin top 8, horizontal 16), height ~56, pill hoặc super-rounded rect.

| Vùng | Nội dung |
|------|----------|
| Trái | Nút back clay tròn 40px (icon chevron) — hoặc trống ở tab root |
| Giữa | Title 18–20px Bold |
| Phải | 0–2 icon action trong nút clay tròn (search, QR, menu, close) |

```
Claymorphism unified app header component, 390px wide. Floating clay pill bar with inner/outer shadows, not attached to screen edge. Left: circular clay back button 40px. Center: Vietnamese title text bold. Right: optional circular clay icon buttons. Light theme clay white surface on pastel gradient background. Inter font. Export as reusable component "ClayHeader".
```

```
Same ClayHeader component, dark theme variant. Clay surface #2A2F45, light text, purple accent icons #8B7CF6.
```

### 3.3. Section header (danh sách nhóm / bạn)

```
Clay section header row: left bold Vietnamese section title 16px, right side circular clay "+" button 28px and text link "Xem tất cả" in primary purple. Inflated clay style, spacing 24px horizontal.
```

### 3.4. Buttons

| Loại | Mô tả |
|------|--------|
| **Primary** | Pill đầy, gradient tím, chữ trắng, phồng 3D, shadow mềm |
| **Secondary** | Clay surface, chữ tím, không gradient |
| **Ghost** | Chỉ chữ + hover clay |
| **Icon FAB** | Vuông bo 16–20px hoặc tròn 56px, gradient, nổi |

```
Claymorphism button set for mobile app: (1) Primary pill button gradient purple #6B5CE7 to #5243D9, white label, inflated 3D clay with inner highlight. (2) Secondary clay pill, purple text, recessed look. (3) Small circular clay icon button 40px. (4) FAB 56px rounded square with plus icon, floating shadow. Light and dark variants side by side. Vietnamese sample labels: "Lưu thông tin", "Bật chia sẻ", "Thêm".
```

### 3.5. Clay card (nhóm / bạn / mục chi)

```
Claymorphism list card component 342px wide. White/light clay surface, border-radius 28px, dual shadows inflated look. Slots: left 56px rounded square icon area, title 16px bold, subtitle 13px gray, right amount column, bottom optional avatar row pills. Tag chip clay style (green "KHOẢN THU", purple "CHỈ XEM"). Light + dark variants.
```

### 3.6. Clay input field

```
Claymorphism text input: recessed clay container border-radius 16px, inner shadow (pressed-in look), label 12px caps above, placeholder gray. Height 52px. Optional prefix icon. Light and dark.
```

### 3.7. Bottom navigation (`ClayBottomNav`)

**4 tab:** NHÓM · BẠN BÈ · HOẠT ĐỘNG · TÀI KHOẢN — **không** tab giữa FAB (khác design cũ nếu có).

```
Claymorphism bottom navigation bar, 390px wide, floating 16px above bottom with margin horizontal 16. Rounded clay dock border-radius 28px, thick inflated appearance. Four tabs: Groups, Friends, Activity, Account with Vietnamese labels NHÓM BẠN BÈ HOẠT ĐỘNG TÀI KHOẢN. Active tab: inset clay pill highlight purple #6B5CE7, inactive gray icons. Inner and outer shadows. Light theme on pastel background. Dark variant separate frame.
```

### 3.8. Banner & chips

```
Clay info banner: soft purple-tinted clay strip border-radius 16px, icon visibility, Vietnamese readonly message "Chế độ chỉ xem — dữ liệu từ [host] lúc [time]". Inflated clay chip badges for status: unpaid, pending, settled.
```

### 3.9. QR container

```
Claymorphism QR code display: recessed clay frame (debossed inner shadow) border-radius 24px, QR centered on white inset panel, copy button clay pill below. Title "Mã QR của tôi" using unified header.
```

---

## 4. Prompt template (mọi màn hình)

Điền `{SCREEN}`, `{VI_COPY}`, `{SPECIFIC}`:

```
Mobile screen 390x844, Vietnamese app "Chia tiền", Claymorphism design system (match established clay components: ClayHeader, ClayBottomNav, clay cards, clay buttons).

THEME: {Light | Dark} — use design tokens from system doc.

LAYOUT:
- Pastel/dark gradient full background
- ClayHeader: {back?} title "{TITLE_VI}" {right actions?}
- Content padding 24px
- {SPECIFIC screen content}
- ClayBottomNav if tab screen: {active tab index 0-3}

COPY (Vietnamese UI text):
{VI_COPY}

STYLE RULES: inflated clay surfaces, inner+outer shadows, no flat cards, Inter font, primary purple accents, debt red / credit green for money.
```

---

## 5. Prompts theo màn hình (copy vào Stitch)

### Flow A — Nhóm

#### A1. Danh sách nhóm (tab chính) — `group_list_screen`

**Light:**
```
Mobile 390x844 Claymorphism, Light theme. Vietnamese "Chia tiền" groups home tab.

ClayHeader: title "Chia tiền" or logo area, no back button.

Top: large clay summary card gradient purple, inflated 3D, shows "TỔNG QUAN SỐ DƯ" with two balance figures and progress bar clay style.

Section "Nhóm đang hoạt động" with + button and "Xem tất cả" link. ONE clay group card below (latest group): trip name, member avatars, green tag KHOẢN THU, amount.

Section "Nhóm đang xem" with + button and "Xem tất cả". ONE clay view-only card with eye icon, purple border tint, "Từ chủ nhóm · ngày".

Empty state text if needed: "Nhấn + để quét QR chia://view".

ClayBottomNav tab NHÓM active. Pastel gradient background. All clay inflated style.
```

**Dark:** Thay `Light theme` → `Dark theme`, tokens dark §2.2.

#### A2. Tất cả nhóm hoạt động — `ActiveGroupsListScreen`

```
390x844 Claymorphism Light. ClayHeader back + title "Nhóm đang hoạt động". Scrollable stack of 3-4 clay group cards (same card component). No bottom nav. Pastel background.
```

#### A3. Tất cả nhóm đang xem — `ViewedGroupsListScreen`

```
390x844 Claymorphism Light. ClayHeader back + title "Nhóm đang xem". List clay view-session cards with eye icon, host name, snapshot date. Purple accent border clay. No FAB.
```

#### A4. Tạo nhóm — `group_new_screen`

```
390x844 Claymorphism. ClayHeader back + "Nhóm mới". Recessed clay inputs: tên nhóm, loại chuyến đi. Clay category chips. Primary clay pill bottom fixed "Tạo nhóm". Light theme.
```

#### A5. Chi tiết nhóm (chủ, có FAB) — `group_detail_screen`

```
390x844 Claymorphism Light. ClayHeader back + group title + clay icon buttons share members menu.

Clay total trip card large inflated white. Section "PHẦN CỦA BẠN" debt amount red bar chart clay. "Lịch sử chi tiêu" with filter chip.

3 expense clay cards with colored icon squares. Floating clay FAB gradient purple plus bottom right.

ClayBottomNav hidden on inner screen or show if tab — prefer hidden with FAB only.
```

#### A6. Chi tiết nhóm read-only — snapshot

```
Same as A5 but: purple clay banner top "Chế độ chỉ xem — dữ liệu từ [Tên chủ] lúc [giờ]". NO FAB add expense. Header share/members hidden or disabled gray.
```

#### A7. Chia sẻ LAN — `share_session_screen`

```
390x844 Claymorphism. ClayHeader close + "Chia sẻ xem nhóm". Explainer clay text card. State OFF: primary clay button "Bật chia sẻ". State ON: large QR in recessed clay frame, URL text, countdown TTL clay chip, red text "Tắt chia sẻ". Light theme.
```

#### A8. Tổng hợp trưởng nhóm — `leader_summary_screen`

```
390x844 Claymorphism. ClayHeader back + "Tổng hợp trưởng nhóm". Balance clay hero card. Sections "Cần thu" / "Cần hoàn" with member clay rows, amounts red/green, status chips clay. Light + Dark variants.
```

#### A9. Thành viên nhóm — `group_members_screen`

```
390x844 Claymorphism. ClayHeader back + "Thành viên" + clay invite button. Recessed clay search. Member list clay rows: avatar circle, name, badge "Trưởng nhóm" mint clay chip. Pending invites section.
```

---

### Flow B — Chi tiêu

#### B1. Thêm chi tiêu — `add_expense_screen`

```
390x844 Claymorphism Light. ClayHeader back + "Thêm chi tiêu". Recessed clay amount field large. Title, category clay chips. Multi-payer clay rows (avatar + amount). Split rule clay radio cards inflated. Sticky bottom primary clay "Lưu mục chi".
```

#### B2. Chi tiết chi tiêu — `expense_detail_screen`

```
390x844 Claymorphism. ClayHeader back + expense title + edit icon clay (hidden in read-only). Category clay chip center. Payer clay card white inflated. Member net list: debtor rows red amount, lender rows green, "Cân bằng" gray. Payment tap rows clay. Light theme.
```

#### B3. Xác nhận thanh toán — `payment_confirmation_screen`

```
390x844 Claymorphism. ClayHeader "Xác nhận thanh toán". Two clay profile orbs: sender / receiver (trưởng nhóm). Amount hero center. Primary "Xác nhận" / Secondary "Từ chối" clay pills.
```

---

### Flow C — Bạn bè

#### C1. Danh sách bạn — `friends_screen`

```
390x844 Claymorphism Light. ClayHeader title "Bạn bè" + right clay QR icon (my QR, not scanner). Recessed clay search "Tìm bạn...". Clay invite promo card. Friend list clay cards: avatar, name, contact line, tag KẾT BẠN QR. FAB gradient clay bottom right add friend. ClayBottomNav BẠN BÈ active.
```

#### C2. Thông tin cá nhân — `edit_profile_screen`

```
390x844 Claymorphism. ClayHeader back + "Thông tin cá nhân". Large clay avatar circle 128px with camera clay badge. Recessed inputs: TÊN CỦA BẠN*, SĐT/EMAIL. Dashed clay upload area "Mã QR thanh toán". Info clay callout purple tint. Bottom primary clay "Lưu thông tin".
```

#### C3. Mã QR của tôi — `friend_qr_show_screen`

```
390x844 Claymorphism. ClayHeader back + "Mã QR của tôi" + scan icon (friends only). If profile incomplete: clay empty state + primary "Điền thông tin cá nhân". If complete: user name, recessed clay QR frame, copy button, link "Sửa thông tin". Outlined clay "Quét QR bạn bè". Light theme.
```

#### C4. Quét QR xem nhóm — `friend_qr_scan` viewGroup

```
Full screen camera overlay dark. Top clay pill bar title "Quét QR xem nhóm". Bottom clay instruction banner white text: only chia://view from host. Viewfinder rounded clay corners. Minimal UI.
```

#### C5. Quét QR bạn bè — `friend_qr_scan` friends

```
Same camera UI but title "Quét QR bạn bè", instruction mentions profile/invite only, NOT view group.
```

#### C6. Thêm bạn nhập tay — `add_friend_screen`

```
Same layout as C2 but title "Thêm bạn mới", label "TÊN BẠN BÈ", bottom "Lưu liên hệ".
```

---

### Flow D — Hệ thống

#### D1. Hoạt động — `activity_screen`

```
390x844 Claymorphism Light. ClayHeader "Hoạt động". Filter clay chips: Tất cả / Theo nhóm. Timeline clay cards: group icon, event text Vietnamese, time. Empty state clay illustration "Chưa có hoạt động". ClayBottomNav HOẠT ĐỘNG active.
```

#### D2. Tài khoản — `settings_screen`

```
390x844 Claymorphism Light. ClayHeader "Cài đặt". Profile clay hero: avatar initials circle, name, subtitle "Dữ liệu lưu trên thiết bị", edit clay badge.

Clay settings group cards border-radius 32: rows with clay icon tiles — "Chỉnh sửa thông tin cá nhân", "Thông báo", "Chia sẻ LAN", "Xuất dữ liệu", "Quyền riêng tư", "Giới thiệu". Chevron clay. Version footer muted.

ClayBottomNav TÀI KHOẢN active. Dark theme variant on second frame.
```

---

## 6. Batch prompt — thiết kế cả app (Stitch)

Dùng khi muốn Stitch generate nhiều màn một lần:

```
Complete mobile UI redesign for Vietnamese offline expense app "Chia tiền", 390x844, Claymorphism style throughout.

Deliver TWO theme variants: Light (pastel gradient bg) and Dark (navy clay).

MANDATORY shared components across ALL screens:
- ClayHeader floating pill bar (back, title, actions)
- ClayBottomNav 4 tabs NHÓM BẠN BÈ HOẠT ĐỘNG TÀI KHOẢN
- Clay primary/secondary buttons, clay cards, recessed inputs
- Inflated 3D surfaces with inner+outer shadows, 24-32px radius

Screens to design (Vietnamese labels):
1. Groups home: summary card, active group preview, viewed group preview, section + and "Xem tất cả"
2. Group detail with FAB and expense list
3. Group detail read-only with purple banner
4. LAN share QR session screen
5. Leader net summary
6. Add expense form multi-payer
7. Expense detail
8. Friends list + FAB
9. Edit personal profile + QR upload area
10. My profile QR card
11. Settings / Account
12. Activity feed
13. QR scanner overlays (friends vs view group titles)

Product: host shares group via LAN QR snapshot; members view read-only. Friends via encrypted profile QR. No Bluetooth.

Font Inter. Primary purple #6B5CE7 light / #8B7CF6 dark. Playful clay aesthetic like soft iOS clay widgets reference.
```

---

## 7. Checklist sau khi Stitch export

- [ ] File/stitch project tách **Components** vs **Screens**
- [ ] Mỗi component có **Light + Dark**
- [ ] Header và BottomNav **giống pixel** trên mọi tab
- [ ] Card nhóm vs card xem: phân biệt icon mắt + viền tím
- [ ] FAB và nút + section: cùng clay icon button style
- [ ] Export PNG/SVG hoặc link handoff cho Flutter (`lib/theme/`, `lib/widgets/`)
- [ ] Cập nhật `app_colors.dart` / `app_theme.dart` theo token §2.2 khi implement code

---

## 8. Ghi chú implement Flutter (sau thiết kế)

Khi code Claymorphism trong Flutter, ưu tiên:
- `BoxDecoration` + `boxShadow` nhiều lớp (outer + `Inset` simulation qua gradient border)
- Hoặc package `clay_containers` / custom `ClayContainer` widget dùng chung
- `ThemeData` light/dark trong `app_theme.dart` — hiện chỉ có light

---

**Phiên bản:** 2.0 — Claymorphism redesign · Stitch AI · đồng bộ codebase 2026-06
