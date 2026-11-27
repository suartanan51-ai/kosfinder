# AGENTS.md

## 1. Konteks Proyek

KosFinder adalah aplikasi pencarian dan pengelolaan informasi kos berbasis Flutter.

Dokumen acuan utama:
- docs/PRD.md
- docs/ARCHITECTURE.md
- docs/TASKS.md

Identitas mahasiswa:
- NIM: 2415051119
- Nama: I Nengah Suartana

Halaman About harus menampilkan:
2415051119 - I Nengah Suartana

## 2. Aturan Kerja Agen AI

- Kerjakan satu task untuk setiap permintaan.
- Jangan mengubah file di luar cakupan task yang diminta.
- Untuk perubahan besar, buat rencana terlebih dahulu dan minta persetujuan.
- Pilih solusi paling sederhana yang memenuhi kebutuhan.
- Jangan menambahkan package baru tanpa persetujuan pengguna.
- Jangan mengubah fitur yang sudah berjalan tanpa alasan dan persetujuan.

## 3. Teknologi

Teknologi utama proyek:
- Flutter untuk aplikasi mobile.
- Provider untuk state management.
- Supabase untuk backend, database, autentikasi, dan penyimpanan file.

## 4. Aturan Keamanan

- Jangan menulis API key, password, atau secret langsung di kode.
- Supabase service_role key tidak boleh digunakan di aplikasi Flutter.
- URL dan anon key dikonfigurasi melalui dart-define.
- Hak akses data harus ditegakkan menggunakan Row Level Security (RLS) di Supabase.
- Jangan hanya mengandalkan penyembunyian tombol untuk membatasi akses.
- Pemilik hanya boleh mengelola data kos miliknya sendiri.
- Admin hanya dapat melakukan tindakan sesuai hak akses admin.

## 5. Aturan Git

- Satu task menghasilkan satu commit.
- Pesan commit harus mencantumkan ID task.
- Jangan mencampur perubahan beberapa task dalam satu commit.
- Periksa git status sebelum dan sesudah commit.

## 6. Definition of Done

Sebuah task dianggap selesai apabila:
- `flutter analyze` berhasil tanpa masalah.
- `flutter test` berhasil.
- Aplikasi sudah dijalankan dan diperiksa pada device.
- Tidak ada perubahan file di luar cakupan task.
- Hasil pekerjaan dan file yang diubah dilaporkan.
- Pengujian yang belum dilakukan harus disebutkan secara jujur.

## 7. Batasan Pengerjaan

- Jangan membuat fitur di luar PRD tanpa persetujuan.
- Jangan menambah package tanpa persetujuan.
- Jangan menjalankan migrasi database tanpa izin pengguna.
- Jangan menggunakan service_role key di aplikasi.
- Jangan menganggap task selesai sebelum pengujian dilaporkan.
