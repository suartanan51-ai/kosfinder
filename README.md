# KosFinder

KosFinder adalah aplikasi pencarian dan pengelolaan informasi kos berbasis Flutter dan Supabase.

## Fitur

### Pencari Kos
- Melihat daftar kos yang telah disetujui admin.
- Melihat detail informasi kos.
- Mencari dan memfilter kos.
- Melihat jumlah kamar tersedia.

### Pemilik Kos
- Registrasi dan login.
- Menambahkan informasi kos.
- Mengunggah foto kos.
- Menggunakan lokasi GPS.
- Mengubah dan menghapus kos milik sendiri.
- Mengatur jumlah kamar tersedia.

### Admin
- Melihat antrean pengajuan kos.
- Menyetujui pengajuan kos.
- Menolak pengajuan dengan alasan.

## Teknologi
- Flutter dan Dart
- Supabase Authentication
- Supabase PostgreSQL
- Supabase Row Level Security (RLS)
- Supabase Storage

## Persiapan
Pastikan sudah memasang:
- Flutter SDK
- Android Studio dan Android SDK
- Git
- Project Supabase

## Instalasi
Clone repository:

    git clone https://github.com/suartanan51-ai/kosfinder.git
    cd kosfinder

Pasang dependensi:

    flutter pub get

## Konfigurasi Supabase
Siapkan Project URL dan anon/publishable key dari Supabase.

Jalankan SQL migration secara berurutan:
1. `supabase/migrations/001_init.sql`
2. `supabase/migrations/002_room_availability.sql`

Pastikan bucket Storage `kos-photos` tersedia dan kebijakan akses sudah diterapkan.

Jalankan aplikasi dengan konfigurasi:

    flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key

Ganti nilai contoh dengan konfigurasi project milik sendiri.

**Keamanan:** Jangan memasukkan key asli, password, atau file `.env` ke repository. Jangan pernah menggunakan `service_role` key di aplikasi Flutter.

## Menjalankan Pengujian

    flutter analyze
    flutter test

Rencana pengujian tersedia di `docs/test-plan.md`.

## Build APK Release

    flutter build apk --release --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key

APK berada di:

    build/app/outputs/flutter-apk/app-release.apk

## Batasan Versi 0.1.0
- Aplikasi membutuhkan koneksi internet untuk mengakses data Supabase.
- Fitur pembayaran dan percakapan langsung belum tersedia.
- Pengelolaan data kos memerlukan akun pemilik.
- Pengajuan kos harus melalui persetujuan admin sebelum tampil kepada pencari.
