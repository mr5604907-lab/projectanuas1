# projectanuas1

Aplikasi CLI Manajemen Toko ATK berbasis **Dart** dan **MySQL** untuk UAS mata kuliah **Aplikasi Mobile 1** (Universitas Cokroaminoto Palopo).

## Struktur Proyek
- `bin/projectanuas1.dart` — *Entry point* aplikasi CLI
- `lib/config/database_config.dart` — Konfigurasi database
- `lib/src/database/mysql_connection.dart` — Koneksi MySQL
- `lib/models/barang_atk.dart` — Model data barang
- `lib/repositories/barang_repository.dart` — Akses query tabel
- `lib/services/toko_atk_service.dart` — Logika bisnis & validasi
- `.env.example` — Contoh variabel lingkungan (tanpa password asli)

## Database (`db_toko_atk`)
- `barang_atk` — Data master barang ATK
- `transaksi_atk` — Riwayat transaksi (relasi dengan `ON DELETE CASCADE` dan validasi stok)

## Cara Menjalankan
1. Pastikan MySQL aktif dan database `db_toko_atk` sudah dibuat.
2. Salin `.env.example` menjadi `.env` lalu sesuaikan kredensial lokal.
3. Jalankan:
   ```bash
   dart pub get
   dart analyze
   dart run bin/projectanuas1.dart