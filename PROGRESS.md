# PROGRESS.md — KilatBon MVP

## Status Saat Ini
- **Fase aktif**: Langkah 1–3 selesai -> Langkah 4 (helper Rupiah & tanggal di `lib/utils/`) berikutnya.
- **Verifikasi terakhir (18 Des 2026)**: `flutter analyze` bersih (`No issues found!`), `flutter test` lulus (19/19; `test/database_test.dart` 12/12).

## Keputusan Desain yang Sudah Disepakati
1. **Database**: SQLite (`sqflite` + `path`; `sqflite_common_ffi` di `dev_dependencies` untuk unit test).
2. **4 Tabel Inti**:
   - **Master / Preset Permanen**: `customer_presets` (`CustomerPreset`) dan `item_presets` (`ItemPreset`). Tidak berubah saat pesanan dibuat.
   - **Data Pesanan (*one-time snapshot*)**: `orders` (`CustomerOrder`) sebagai entitas kuat dan `order_items` (`OrderItem`) sebagai entitas lemah.
3. **Relasi FK Minimal**: Satu-satunya foreign key adalah `order_items.order_id -> orders.id` (`ON DELETE CASCADE`). `orders` & `order_items` menyalin data preset sebagai snapshot teks/angka (tanpa `customer_preset_id` maupun `item_preset_id`).
4. **Mode Hibrida `OrderItem`**:
   - `OrderItem.perUnit`: `quantity (int)` × `unitPrice (int)` = `totalPrice (int)`.
   - `OrderItem.custom`: `customQty (String?)` opsional + `totalPrice (int)` langsung (untuk pesanan patokan/kustom).
   - Semua nominal uang wajib `int` (Rupiah).
5. **Sumber Autocomplete**: Hanya mengambil dari `customer_presets` dan `item_presets`.

## Keputusan yang Sudah Dikonfirmasi
- `phone` pada `CustomerPreset` diganti `address` (`String?`, opsional).
- `address` juga ikut disalin ke `CustomerOrder.customerAddress` (`String?`) sebagai snapshot untuk struk, sehingga perubahan preset tidak mengubah struk yang sudah dibuat.

## Checklist Langkah MVP
- [x] **Langkah 1**: Setup `pubspec.yaml` (`sqflite`, `path`, `sqflite_common_ffi`) & lengkapi `AGENTS.md`.
- [x] **Langkah 2**: Buat 4 model di `lib/models/` + unit test di `test/models_test.dart`.
- [x] **Langkah 2b**: Finalisasi field `address` (hapus `phone`) dan salin ke `CustomerOrder.customerAddress`.
- [x] **Langkah 3**: Buat `DatabaseHelper` & repository (`PresetRepository`, `OrderRepository`) di `lib/data/` + `test/database_test.dart`.
- [x] **Langkah 4**: Buat helper format Rupiah & tanggal di `lib/utils/`.
- [ ] **Langkah 5**: Bangun UI minimalis fungsional (`lib/screens/`, `lib/widgets/`) untuk input hibrida, daftar pesanan, toggle Lunas/Belum Lunas, dan kelola preset.
- [ ] **Langkah 6**: Ekspor struk ke gambar PNG & uji di perangkat Android fisik via ADB.

## Changes & Reason
- **2026-12-17 — Skema DB diselaraskan dengan keputusan FK minimal**: hapus `customer_preset_id`/`item_preset_id` dari tabel transaksi; pertahankan hanya `order_items.order_id -> orders.id` (`ON DELETE CASCADE`). Alasan: `orders`/`order_items` adalah snapshot, preset hanya sumber input/autocomplete.
- **2026-12-17 — Repository dasar dibuat (`PresetRepository`, `OrderRepository`)**: CRUD preset + insert/update/delete order dengan transaksi untuk operasi multi-tabel. `deleteOrder` disederhanakan (1 query) karena cascade sudah menangani `order_items`. Saat insert, `id` dihapus dari map agar SQLite yang menghasilkan id.
- **2026-12-18 — Tambah field `is_exported` (`is_printed`) pada `orders`/`CustomerOrder`**: menandai struk sudah diekspor/dikirim ke pemesan. Default `false` (`0`). Ditambahkan di schema, model (`toMap`/`fromMap`/`copyWith`), dan repo (`markOrderAsExported`).
- **2026-12-18 — `getOrdersByDateOrNotPaid()` untuk daftar pesanan saja**: query hanya tabel `orders` (pesanan hari ini atau belum lunas) tanpa memuat `order_items`, karena dipakai untuk tampilan list. Untuk detail/edit pesanan, `getOrderById()` memuat `order_items` lalu menggabungkannya via `CustomerOrder.fromMap(..., items: ...)`.
- **2026-12-18 — `updateOrder()` mereset `is_exported` ke `0`**: setelah pesanan diedit, struk dianggap perlu diekspor ulang. Perilaku ini sudah diuji di `test/database_test.dart`.
- **2026-12-18 — `test/database_test.dart` selesai**: 12 test unik memakai `sqflite_common_ffi` untuk CRUD preset, insert order + banyak item, cascade delete, export/paid status, `updateOrder`, filter list, dan delete preset. Duplikat test dibuang agar tiap kasus unik.

## Catatan Teknis
- Karena `DatabaseHelper` masih `version: 1` dan belum ada migrasi, perubahan skema saat development membutuhkan uninstall/clear data app sebelum uji di Android.
