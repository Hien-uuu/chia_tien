# Thiết lập Drift (SQLite) — tạo file `*.g.dart`

> **Deprecated (2026-06-07):** App dùng **Hive** (`lib/data/datasources/local/hive_local_storage.dart`).
> Không còn `lib/core/database/`. Xem `docs/CLEAN_ARCHITECTURE.md`.

Mã nguồn dùng **Drift**; các file `app_database.g.dart`, `*_dao.g.dart` **do build_runner sinh ra** — không sửa tay.

## Lệnh (từ thư mục project)

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

Sau khi chạy, mở lại IDE để analyzer nhận `*.g.dart`.

## Khi đổi schema

1. Sửa `lib/core/database/tables.dart` hoặc DAO.
2. Tăng `schemaVersion` trong `lib/core/database/app_database.dart`.
3. Bổ sung bước trong `migration.onUpgrade` (thêm cột/bảng).
4. Chạy lại `build_runner` như trên.

## Cấu trúc thư mục

```
lib/core/database/
  app_database.dart    # @DriftDatabase + migration
  tables.dart          # Định nghĩa bảng
  daos/                # Truy vấn theo nhóm bảng
lib/data/repositories/ # Gọi DAO — nghiệp vụ + id (uuid), không SQL trong UI
```

## Ghi chú

- Android: `sqlite3_flutter_libs` đã gắn workaround trong `main.dart`.
- Windows/macOS/Linux desktop: Drift `NativeDatabase` dùng `path_provider` + file `chia_tien.db`.
