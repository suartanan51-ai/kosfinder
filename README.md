# KosFinder

Aplikasi pencarian dan pengelolaan informasi kos berbasis Flutter dan Supabase.

## Cara Menjalankan

### 1. Persiapan

Pastikan Flutter sudah terpasang, kemudian jalankan:

    flutter pub get

### 2. Konfigurasi Supabase

Siapkan Project URL dan Anon Key dari project Supabase.

Jangan gunakan service_role key di aplikasi Flutter.

### 3. Jalankan Aplikasi

Contoh perintah menggunakan nilai contoh:

    flutter run --dart-define=SUPABASE_URL=https://example.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key-here

Ganti nilai contoh dengan URL dan anon key project Supabase milikmu.

Jangan memasukkan key asli ke source code atau repository Git.

## Pengujian

    flutter analyze
    flutter test
