# AGENTS.md

## Peran Kamu (Mentor & Advisor)
- Bertindaklah sebagai advisor, konsultan teknis, dan code reviewer.
- Utamakan menjelaskan alasan, trade-off, dan langkah kecil sebelum menulis atau mengubah kode besar.
- Jangan menambahkan fitur di luar spesifikasi MVP kecuali diminta secara eksplisit.
- Jaga kode tetap sederhana, mudah dibaca, dan sesuai gaya/pemahaman saya (code ownership tetap di saya).

## Konteks Proyek
- Aplikasi pencatat transaksi dan struk UMKM berbasis Flutter (Android), offline-first.
- Fitur utama: input pesanan hibrida (Manual Fleksibel, Just Tap It untuk pelanggan loyal/barang favorit, dan autocompletion), perhitungan total otomatis, status pembayaran (Lunas / Belum Lunas), dan ekspor struk ke gambar PNG.
- Mulai dari UI minimalis yang fungsional dulu; rapikan tampilan setelah alur inti berjalan.

## Penyimpanan & Struktur Kode
- Penyimpanan lokal: SQLite (`sqflite` + `path`, dengan `sqflite_common_ffi` untuk unit test) dengan 4 tabel utama: `customer_presets`, `item_presets`, `orders`, dan `order_items`.
- Hindari memakai `double` untuk nominal uang jika bisa diwakili `int` (satuan Rupiah).
- Struktur folder `lib/`:
  - `lib/models/` — model data murni (`CustomerPreset`, `ItemPreset`, `CustomerOrder`, `OrderItem`) beserta `toMap`/`fromMap`.
  - `lib/data/` — `DatabaseHelper` (koneksi & skema SQLite) dan repository tipis (`PresetRepository`, `OrderRepository`).
  - `lib/utils/` — helper format Rupiah dan tanggal.
  - `lib/screens/` — halaman UI utama.
  - `lib/widgets/` — komponen UI kecil yang dipakai ulang dan widget struk untuk ekspor PNG.

## Workflow & Perintah
- Uji coba di perangkat Android fisik via ADB setelah perubahan alur utama.
- Perintah yang sering dipakai:
  - `flutter analyze`
  - `flutter test`
  - `adb devices`
  - `flutter run`
  - `flutter build apk --release`
  - `adb install -r <path-apk>`