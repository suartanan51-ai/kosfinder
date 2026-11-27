# TASKS - KosFinder

Dokumen ini membagi pengembangan KosFinder menjadi beberapa vertical slice berdasarkan PRD dan ARCHITECTURE.

**Status awal:** TODO

Keterangan:
- Slice 1 sampai 4 merupakan fitur wajib.
- Slice 5 merupakan fitur bonus.
- Setiap slice harus menghasilkan aplikasi Flutter yang dapat dijalankan dan dicoba.
- Package baru hanya boleh ditambahkan setelah mendapat persetujuan.
- File di luar daftar file yang diizinkan tidak boleh diubah tanpa persetujuan.

## Slice 1 - Daftar dan Detail Kos

| ID | Tujuan | Story dan AC | File yang boleh diubah | Cara menguji | Status |
|---|---|---|---|---|---|
| T01 | Menyiapkan konfigurasi koneksi Supabase menggunakan environment configuration yang aman | US01, AC daftar kos; NFR keamanan | lib/main.dart, lib/core/config/supabase_config.dart | Jalankan aplikasi dan periksa koneksi Supabase tanpa mengekspos key rahasia | TODO |
| T02 | Membuat model data Kos sesuai struktur tabel database | US01, AC informasi kos dan detail kos | lib/models/kos.dart | Periksa parsing data kos, terutama harga bertipe angka dan koordinat | TODO |
| T03 | Membuat repository untuk mengambil daftar kos yang sudah disetujui | US01, AC daftar kos; AC daftar kosong dan kegagalan koneksi | lib/repositories/kos_repository.dart | Uji pengambilan daftar kos, daftar kosong, dan kondisi koneksi gagal | TODO |
| T04 | Membuat halaman daftar kos yang menampilkan informasi utama | US01, AC daftar kos | lib/screens/home_screen.dart, lib/widgets/kos_card.dart | Jalankan aplikasi dan periksa daftar kos beserta informasi utamanya | TODO |
| T05 | Membuat halaman detail kos | US02, AC seluruh informasi detail kos | lib/screens/kos_detail_screen.dart, lib/widgets/kos_detail_content.dart | Pilih salah satu kos dan periksa nama, harga, fasilitas, foto, serta lokasi | TODO |
| T06 | Mengintegrasikan navigasi daftar dan detail kos | US01 dan US02, AC daftar dan detail | lib/main.dart, lib/screens/home_screen.dart, lib/screens/kos_detail_screen.dart | Jalankan aplikasi, buka detail dari daftar, lalu kembali ke daftar | TODO |

## Slice 2 - Pencarian dan Filter Kos

| ID | Tujuan | Story dan AC | File yang boleh diubah | Cara menguji | Status |
|---|---|---|---|---|---|
| T07 | Menambahkan pencarian kos berdasarkan nama | US03, AC pencarian berdasarkan nama | lib/repositories/kos_repository.dart, lib/screens/home_screen.dart | Cari kos berdasarkan nama dan periksa hasil yang ditampilkan | TODO |
| T08 | Menambahkan filter kos berdasarkan rentang harga | US03, AC filter harga | lib/repositories/kos_repository.dart, lib/screens/home_screen.dart, lib/widgets/kos_filter.dart | Masukkan rentang harga dan periksa apakah hasil sesuai | TODO |
| T09 | Menampilkan kondisi ketika pencarian atau filter tidak menemukan hasil | US03, AC tidak ada hasil pencarian | lib/screens/home_screen.dart, lib/widgets/empty_state.dart | Masukkan nama atau rentang harga yang tidak memiliki hasil | TODO |
| T10 | Mengintegrasikan pencarian dan filter agar dapat digunakan bersama | US03, AC pencarian dan filter | lib/screens/home_screen.dart, lib/repositories/kos_repository.dart | Uji pencarian nama bersama filter harga dan jalankan aplikasi | TODO |

## Slice 3 - Login Pemilik Kos

| ID | Tujuan | Story dan AC | File yang boleh diubah | Cara menguji | Status |
|---|---|---|---|---|---|
| T11 | Membuat halaman login untuk pemilik dan admin | US05, AC tampilan dan proses login | lib/screens/login_screen.dart | Jalankan aplikasi dan periksa tampilan form login | TODO |
| T12 | Membuat layanan autentikasi menggunakan Supabase Auth | US05, AC login berhasil dan gagal | lib/services/auth_service.dart | Uji login dengan akun valid dan kredensial tidak valid | TODO |
| T13 | Mengambil informasi profil dan role pengguna setelah login | US05, AC pemeriksaan akun dan role | lib/repositories/profile_repository.dart, lib/services/auth_service.dart | Uji pengambilan profil pemilik dan admin | TODO |
| T14 | Mengintegrasikan sesi login dan logout pada aplikasi | US05, AC sesi pengguna | lib/main.dart, lib/services/auth_service.dart, lib/screens/login_screen.dart | Uji login, tutup dan buka kembali aplikasi, lalu uji logout | TODO |

## Slice 4 - Tambah, Ubah, dan Hapus Kos Milik Sendiri

| ID | Tujuan | Story dan AC | File yang boleh diubah | Cara menguji | Status |
|---|---|---|---|---|---|
| T15 | Membuat halaman daftar kos milik pemilik yang sedang login | US04, AC pemilik melihat kos miliknya | lib/screens/my_kos_screen.dart, lib/repositories/kos_repository.dart | Login sebagai pemilik dan periksa daftar kos miliknya | TODO |
| T16 | Membuat form tambah kos dengan informasi wajib | US04, AC tambah kos dan validasi data | lib/screens/kos_form_screen.dart, lib/widgets/kos_form.dart | Uji pengisian nama, harga, fasilitas, foto, dan lokasi | TODO |
| T17 | Mengintegrasikan pemilihan foto kamar dari galeri | US04, AC foto kamar wajib tersedia | lib/services/photo_service.dart, lib/screens/kos_form_screen.dart | Pilih foto dari galeri dan periksa hasil pemilihannya | TODO |
| T18 | Mengintegrasikan pengambilan lokasi menggunakan GPS | US04, AC GPS wajib aktif dan izin diberikan | lib/services/location_service.dart, lib/screens/kos_form_screen.dart | Uji izin lokasi, GPS aktif, dan kondisi GPS tidak tersedia | TODO |
| T19 | Menyimpan data kos baru dengan status pending | US04, AC tambah kos dan pengiriman untuk persetujuan admin | lib/repositories/kos_repository.dart, lib/screens/kos_form_screen.dart | Tambahkan kos dan periksa data serta status pending di database | TODO |
| T20 | Membuat fitur ubah informasi kos milik sendiri | US04, AC pemilik dapat mengubah kos miliknya | lib/screens/kos_form_screen.dart, lib/repositories/kos_repository.dart | Ubah informasi kos milik akun yang sedang login dan periksa hasilnya | TODO |
| T21 | Membuat fitur hapus kos milik sendiri | US04, AC pemilik dapat menghapus kos miliknya | lib/screens/my_kos_screen.dart, lib/repositories/kos_repository.dart | Hapus kos milik akun sendiri dan periksa hasilnya | TODO |
| T22 | Memastikan pembatasan akses pemilik diterapkan oleh RLS | US04, AC pemilik tidak dapat mengubah atau menghapus kos milik pengguna lain; NFR keamanan | lib/repositories/kos_repository.dart | Uji akses dengan dua akun pemilik berbeda dan pastikan database menolak akses yang tidak berhak | TODO |
| T23 | Menangani pengajuan kos yang ditolak agar dapat diperbaiki dan dikirim ulang | US04, AC pengajuan ditolak dapat diperbaiki dan diajukan kembali | lib/screens/my_kos_screen.dart, lib/screens/kos_form_screen.dart, lib/repositories/kos_repository.dart | Uji kos berstatus rejected, perbaiki data, lalu kirim ulang dan periksa status pending | TODO |

| T24 | Membuat halaman antrean pengajuan kos untuk admin | US06, AC admin melihat daftar pengajuan pending dan kondisi antrean kosong | lib/screens/admin_submissions_screen.dart, lib/repositories/kos_repository.dart | Login sebagai admin, buka antrean pengajuan, dan uji kondisi antrean kosong | TODO |
| T25 | Membuat fitur admin menyetujui atau menolak pengajuan kos | US06, AC persetujuan dan penolakan pengajuan serta alasan penolakan | lib/screens/admin_submissions_screen.dart, lib/repositories/kos_repository.dart | Uji persetujuan kos dan penolakan dengan alasan, lalu periksa perubahan status di database | TODO |
## Slice 5 - Ketersediaan Kamar (Bonus)

Slice ini merupakan pengembangan tambahan dan tidak boleh menghambat penyelesaian Slice 1 sampai 4.

| ID | Tujuan | Story dan AC | File yang boleh diubah | Cara menguji | Status |
|---|---|---|---|---|---|
| T26 | Menambahkan informasi ketersediaan kamar pada data kos | Fitur bonus, belum tercantum dalam PRD awal | lib/models/kos.dart, supabase/migrations/002_room_availability.sql | Periksa penyimpanan dan pembacaan informasi ketersediaan kamar setelah disetujui | TODO |
| T27 | Menampilkan informasi ketersediaan kamar pada daftar dan detail kos | Fitur bonus, belum tercantum dalam PRD awal | lib/screens/home_screen.dart, lib/screens/kos_detail_screen.dart, lib/widgets/kos_card.dart | Jalankan aplikasi dan periksa informasi ketersediaan kamar | TODO |

## Catatan Pelaksanaan

1. Kerjakan task sesuai urutan ID dan ketergantungannya.
2. Setelah setiap task selesai, jalankan aplikasi dan lakukan pengujian sesuai kolom cara menguji.
3. Jangan menandai task selesai sebelum pengujian berhasil.
4. Setiap slice harus tetap menghasilkan aplikasi yang dapat dijalankan.
5. Jangan menambahkan package, fitur, atau mengubah file di luar cakupan task tanpa persetujuan.
6. Hak akses harus tetap dilindungi oleh Row Level Security (RLS) di Supabase.
7. Slice 5 hanya dikerjakan setelah Slice 1 sampai 4 selesai dan mendapat persetujuan.



