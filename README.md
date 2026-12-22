# KilatBon

Aplikasi pencatat transaksi dan struk UMKM berbasis Flutter (Android), **offline-first**. Semua data tersimpan lokal di SQLite; tidak membutuhkan koneksi internet maupun akun/login.

---

## 1. Identitas Tim


| Item | Isi |
| --- | --- |
| Nama Aplikasi | KilatBon |
| Identitas | `Umar Fariz Ali — 25040003 — Peran All` |
| Kelas / Mata Kuliah | `[KELAS / MATA KULIAH]` |
| Tahun | `2026` |
| Kontak Tim | `umarfarizali@gmail.com / stormcl2007ali@gmail.com` |

---

## 2. Alur Program

### Alur Utama (Pengguna)

```mermaid
flowchart TD
    A[HomeScreen<br/>Daftar pesanan hari ini / belum lunas] --> B[Tombol + : Buat Order Baru]
    A --> C[Ketuk kartu : Edit / Lihat Struk]
    A --> D[Chip Lunas / Belum Lunas]
    A --> E[Menu Preset : Kelola preset]

    B --> F[OrderFormScreen]
    F --> G[Input pelanggan manual<br/>atau pilih dari PresetPickerScreen]
    F --> H[Input item hibrida :<br/>preset cepat, Just Tap It, atau manual]
    F --> I[Simpan → saveOrderFromDraft]
    I --> J[Simpan dan keluar → Home]
    I --> K[Simpan dan lihat → ReceiptScreen]

    C --> F
    C --> L[ReceiptScreen]
    D --> M[setOrderPaidStatus]

    L --> N[Ekspor Struk]
    N --> O[Simpan ke Galeri · gal<br/>Album PinStruk]
    N --> P[Bagikan · share_plus]
    O --> Q[markOrderAsExported<br/>hanya jika berhasil]
    P --> Q
    Q --> A

    E --> R[PresetManagerScreen → PresetFormScreen]
    R --> F
```

### Penjelasan Singkat

1. **Home (`lib/screens/home_screen.dart`)**
   - Menampilkan pesanan hari ini **atau** yang masih **Belum Lunas** (`getOrdersByDateOrNotPaid()`).
   - Chip status bisa di-toggle: **Lunas / Belum Lunas** (`setOrderPaidStatus`).
   - Badge **Terekspor / Belum diekspor** mengikuti kolom `is_exported` di tabel `orders`.
   - Aksi per kartu: **Hapus pesanan**, **Edit pesanan**, **Lihat struk**.

2. **Form Order (`lib/screens/order_form_screen.dart`)**
   - Input pelanggan: ketik manual atau buka `PresetPickerScreen` untuk memilih preset pelanggan.
   - Input barang **hibrida**:
     - **Preset per unit** (`quantity × unitPrice`), bisa diambil dari chip cepat / picker preset.
     - **Item kustom** (`customQty` opsional + `totalPrice` langsung) untuk pesanan patokan.
   - Total otomatis dari penjumlahan semua item; seluruh nominal disimpan sebagai `int` (Rupiah).
   - Ada konfirmasi **Buang perubahan?** saat keluar dengan isian belum tersimpan.
   - Penyimpanan lewat `OrderRepository.saveOrderFromDraft()`, lalu bisa langsung membuka struk.

3. **Struk & Ekspor (`lib/screens/receipt_screen.dart`, `lib/utils/receipt_export_helper.dart`)**
   - Merender struk di dalam `RepaintBoundary` lalu menangkapnya ke PNG (`captureWidgetToPng`).
   - **Simpan ke Galeri**: `gal.putImageBytes(...)` ke album `PinStruk` (Android/iOS); fallback ke direktori aplikasi untuk desktop.
   - **Bagikan**: `share_plus` lewat file sementara.
   - `markOrderAsExported()` **hanya dipanggil jika aksi berhasil** — batal/gagal tidak menandai pesanan sebagai "Terekspor".
   - Setelah kembali dari layar struk, daftar Home di-refresh agar badge sinkron.

4. **Kelola Preset (`lib/screens/preset_manager_screen.dart`, `preset_form_screen.dart`)**
   - Dua tab: **Pelanggan** (`name`, `address`, `is_favorite`) dan **Barang** (`name`, `default_price`, `is_favorite`).
   - Bisa tambah/edit/hapus satu per satu maupun batch, serta mode seleksi.
   - Preset adalah master; saat order dibuat, nama/alamat/harga **disalin sebagai snapshot** ke `orders` & `order_items`, jadi perubahan preset tidak mengubah struk lama.

### Struktur Penyimpanan (SQLite: `kilatbon.db`)

| Tabel | Peran |
| --- | --- |
| `customer_presets` | Master pelanggan (nama, alamat, favorit) |
| `item_presets` | Master barang (nama, harga default, favorit) |
| `orders` | Snapshot pesanan (nomor struk, pelanggan, total, `is_paid`, `is_exported`, waktu) |
| `order_items` | Snapshot item pesanan; satu-satunya FK: `order_id → orders.id ON DELETE CASCADE` |

Struktur folder `lib/`: `models/` (model murni + draft), `data/` (`DatabaseHelper` & repository), `utils/` (formatter & helper ekspor), `screens/` (halaman), `widgets/` (komponen dipakai ulang).

---

## 3. Panduan Run

### Prasyarat
- **Flutter SDK** (proyek ini memakai `sdk: ^3.13.7`) dan Dart yang sudah terpasang → cek dengan `flutter --version`.
- **Android SDK** + perangkat Android fisik dengan USB debugging aktif (atau emulator).
- Untuk unit test di desktop, `sqflite_common_ffi` sudah ada di `dev_dependencies` (tidak perlu `sqflite_common_ffi` di `main.dart`).

### Perintah Umum

```bash
# 1. Ambil dependensi
flutter pub get

# 2. Cek statis & unit test
flutter analyze
flutter test

# 3. Cek perangkat yang terhubung
adb devices

# 4. Jalankan/debug di perangkat
flutter run

# 5. Build APK release
flutter build apk --release

# 6. Install APK ke perangkat
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

### Catatan Penting
- **Schema database masih `version: 1`** (belum ada migrasi). Saat mengubah struktur tabel saat development, lakukan **uninstall / Clear Data** aplikasi terlebih dahulu agar tabel dibuat ulang.
- **Izin Galeri**: `AndroidManifest.xml` hanya meminta `WRITE_EXTERNAL_STORAGE` untuk `maxSdkVersion="29"` (Android ≤ 9). Di Android 10+ simpan ke Galeri memakai MediaStore lewat `gal`, tanpa izin storage tambahan.
- **Verifikasi di HP fisik** tetap disarankan setelah perubahan alur utama, terutama untuk tombol Simpan ke Galeri dan Bagikan.
