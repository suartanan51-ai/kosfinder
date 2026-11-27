# KOSFINDER - TEST PLAN
## Tahap 6: Uji Terima

**Acuan:** docs/PRD.md  
**Petunjuk:** Jalankan setiap skenario pada HP atau emulator. Isi kolom Hasil nyata dan Lulus setelah pengujian. Jangan menandai lulus sebelum skenario benar-benar diuji.

| ID | AC terkait | Langkah pengujian | Hasil yang diharapkan | Hasil nyata | Lulus |
|---|---|---|---|---|---|
| TP-001 | US01-AC1 | Buka aplikasi saat tersedia kos berstatus approved di Supabase. | Daftar menampilkan kos yang telah disetujui. | | |
| TP-002 | US01-AC2 | Buka daftar ketika belum ada kos berstatus approved. | Aplikasi menampilkan informasi bahwa data kos belum tersedia. | | |
| TP-003 | US01-AC3 | Matikan internet, lalu buka atau muat ulang daftar kos. | Pesan kegagalan koneksi tampil dan aplikasi tidak crash. | | |
| TP-004 | US02-AC1 | Pilih salah satu kos dari daftar. | Detail menampilkan nama, harga, fasilitas, foto kamar, dan lokasi. | | |
| TP-005 | US02-AC2 | Matikan internet, lalu buka detail kos. | Aplikasi menampilkan pesan kesalahan dan tidak crash. | | |
| TP-006 | US03-AC1 | Cari kos menggunakan nama lengkap, sebagian nama, dan variasi huruf besar-kecil. | Hasil sesuai kata pencarian; pencarian tidak membedakan kapitalisasi jika memang didukung. | | |
| TP-007 | US03-AC2 | Terapkan filter rentang harga dengan data kos yang berada di dalam dan di luar rentang. | Hanya kos dalam rentang harga yang ditampilkan. | | |
| TP-008 | US03-AC3 | Masukkan kata pencarian yang tidak cocok atau rentang harga tanpa hasil. | Pesan kos tidak ditemukan ditampilkan. | | |
| TP-009 | US04-AC1 | Login sebagai pemilik, isi nama, harga, fasilitas, foto dari galeri, dan lokasi GPS, lalu kirim pengajuan. | Data tersimpan dengan status pending dan foto serta lokasi tercatat. | | |
| TP-010 | US04-AC2 | Login sebagai pemilik, ubah data kos miliknya lalu hapus kos miliknya. | Perubahan dan penghapusan berhasil sesuai hak akses. | | |
| TP-011 | US04-AC3 | Login sebagai Pemilik A, lalu coba ubah atau hapus kos milik Pemilik B. Ulangi dengan mengirim permintaan yang tidak hanya mengandalkan tombol UI. | Backend/RLS menolak perubahan dan penghapusan; data Pemilik B tetap tidak berubah. | | |
| TP-012 | US04-AC4 | Matikan internet ketika menyimpan pengajuan atau perubahan kos. | Pesan kegagalan tampil dan aplikasi tidak menyatakan penyimpanan berhasil. | | |
| TP-013 | US04-AC5 | Login sebagai pemilik, lengkapi formulir tetapi jangan pilih foto, lalu kirim. | Pengajuan ditolak dan aplikasi meminta foto kamar. | | |
| TP-014 | US04-AC6 | Nonaktifkan GPS atau tolak izin lokasi, lalu coba mengirim pengajuan. | Aplikasi meminta GPS diaktifkan dan izin lokasi diberikan; pengajuan tidak dikirim. | | |
| TP-015 | US05-AC1 | Login menggunakan akun pemilik valid dan akun admin valid. | Login berhasil dan akses sesuai peran masing-masing. | | |
| TP-016 | US05-AC2 | Coba login dengan email atau password yang tidak valid. | Pesan kesalahan tampil dan pengguna tidak mendapat akses. | | |
| TP-017 | US06-AC1 | Login sebagai admin dan buka halaman pengelolaan pengajuan ketika ada pengajuan pending. | Daftar pengajuan yang menunggu persetujuan tampil. | | |
| TP-018 | US06-AC2 | Sebagai admin, setujui salah satu pengajuan pending. | Status berubah menjadi approved dan kos tampil pada daftar pencari. | | |
| TP-019 | US06-AC3 | Sebagai admin, tolak salah satu pengajuan pending dengan alasan penolakan. | Status berubah menjadi rejected dan kos tidak tampil pada daftar pencari. | | |
| TP-020 | US06-AC4 | Buka halaman pengajuan admin ketika tidak ada pengajuan pending. | Aplikasi menampilkan informasi bahwa belum ada pengajuan. | | |
| TP-021 | US06-AC5 | Sebagai pemilik, buka kos berstatus rejected, perbaiki data, lalu kirim ulang. | Status kembali menjadi pending dan alasan penolakan sebelumnya dibersihkan. | | |
| TP-022 | US04-AC1, US04-AC5 | Isi formulir dengan harga kosong, nol, negatif, atau input tidak valid, lalu kirim. | Input tidak valid ditolak dengan pesan yang jelas; data tidak tersimpan. | | |
| TP-023 | US04-AC1 | Coba mengirim pengajuan tanpa mengisi lokasi GPS. | Pengajuan ditolak dan pengguna diminta mengambil lokasi GPS. | | |
| TP-024 | US05-AC1, US05-AC2 | Logout, lalu coba membuka fitur khusus pemilik atau admin tanpa login. | Fitur terlindungi tidak dapat diakses tanpa autentikasi. | | |
| TP-025 | US06-AC2, US06-AC3 | Login sebagai pemilik biasa, lalu coba melakukan tindakan persetujuan atau penolakan pengajuan. | Backend menolak tindakan karena pengguna bukan admin. | | |
| TP-026 | US01-AC1, US06-AC3 | Pastikan kos pending dan rejected tidak muncul pada daftar pencari. | Hanya kos berstatus approved yang terlihat oleh pencari. | | |
