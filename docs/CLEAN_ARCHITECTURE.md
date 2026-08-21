# Clean Architecture — Chia tiền (Hive + LAN Share)

## Mô hình sản phẩm

| Máy A (Chủ) | Máy B (Thành viên) |
|-------------|-------------------|
| Flutter App + **Hive** + HTTP server tạm | Flutter App |
| Nhập / tính / sửa nhóm | Quét QR → tải snapshot **read-only** |
| Bật Share → QR | Không ghi dữ liệu chủ |

**Không Bluetooth. Không SQLite/Drift. Không backend cloud.**

## Lớp kiến trúc

```
presentation/     screens, providers (ShareSessionProvider)
    ↓
domain/         entities, repository interfaces (abstract)
    ↓
data/           HiveLocalStorage, repository impl, HTTP share
    ↓
core/           constants, DI, device identity, utils
```

## Design patterns

| Pattern | Vị trí |
|---------|--------|
| **Repository** | `domain/repositories/*` ↔ `data/repositories/hive_*` |
| **Singleton** | `HiveLocalStorage.instance`, `AppDependencies` |
| **Factory / Composition root** | `AppDependencies.init()` |
| **Coordinator** | `ShareSessionProvider` — phiên HTTP + QR |
| **DTO / Entity** | `domain/entities/*` + `toMap`/`fromMap` |

## Thư mục chính

```
lib/
  core/
    constants/       app_constants, share_config
    device/          device_identity.dart
    di/              app_dependencies.dart
    utils/           split_equal.dart
  domain/
    entities/
    repositories/
  data/
    datasources/local/   hive_local_storage.dart
    datasources/remote/  local_share_server.dart
    repositories/        hive_*_repository.dart
    share/               share_bundle, share_uri
  presentation/
    providers/           share_session_provider.dart
  screens/
```

## Luồng Share (Máy A)

1. `ShareSessionProvider.startShare(groupId)`
2. `ShareBundle.build()` đọc Hive
3. `LocalShareServer` phục vụ `GET /view/{token}/bundle`
4. QR: `chia://view?h=&p=&t=&g=`

## Đã hoàn thành (LAN share)

- [x] Nhận snapshot trên Máy B (`ShareViewRepository` + `ShareViewStore`)
- [x] UI `readOnly` trên màn nhóm / chi tiết / tổng hợp trưởng nhóm
- [x] IP LAN (`core/utils/lan_host.dart`)
- [x] `CHIA_TIEN_PRODUCT_SPEC.md` v1.3

**Phiên bản:** 1.1 — 2026-06-07
