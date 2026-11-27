# ARCHITECTURE
## Aplikasi KosFinder – Versi 1

### 1. Arsitektur Aplikasi

KosFinder menggunakan arsitektur sederhana dengan alur:

Flutter Screen → Provider → Repository → Supabase

Tanggung jawab setiap bagian:

- **Screen:** Menampilkan halaman, formulir, daftar, detail, dan navigasi.
- **Provider:** Mengelola state, memanggil repository, serta menyediakan data kepada screen.
- **Repository:** Menangani operasi data seperti mengambil, menambah, mengubah, dan menghapus data kos.
- **Supabase:** Menyediakan autentikasi, PostgreSQL database, penyimpanan foto, dan keamanan data melalui RLS.

State management menggunakan Provider. Navigasi menggunakan Navigator bawaan Flutter agar tidak membutuhkan package tambahan.

### 2. Halaman dan Navigasi

1. **Home / Daftar Kos**
   - Dapat dibuka tanpa login.
   - Menampilkan kos dengan status approved.
   - Menyediakan pencarian nama dan filter rentang harga.

2. **Detail Kos**
   - Menampilkan nama, harga, fasilitas, foto kamar, dan lokasi.

3. **Login**
   - Digunakan oleh pemilik kos dan admin.

4. **My Kos**
   - Menampilkan data kos milik pemilik yang sedang login.
   - Menyediakan tindakan tambah, edit, dan hapus.

5. **Form Tambah/Edit Kos**
   - Mengisi nama, harga, fasilitas, foto kamar, dan lokasi.
   - Foto diambil melalui galeri perangkat.
   - Lokasi diambil melalui GPS.
   - Foto dan lokasi wajib tersedia sebelum pengajuan dikirim.

6. **Admin - Pengajuan Kos**
   - Menampilkan pengajuan yang menunggu pemeriksaan.
   - Admin dapat menyetujui atau menolak pengajuan.
   - Pengajuan yang ditolak dapat diperbaiki dan dikirim ulang oleh pemilik.

7. **About**
   - Menampilkan identitas mahasiswa: 2415051119 - I Nengah Suartana.

### 3. Struktur Database

Database menggunakan PostgreSQL melalui Supabase.

#### Tabel profiles

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid | Primary key, mengacu auth.users.id |
| role | text | owner atau admin |
| created_at | timestamptz | Waktu pembuatan |

Setiap akun memiliki satu profil. Akun baru mendapatkan role owner. Role admin ditetapkan secara khusus melalui pengelolaan database.

#### Tabel kos

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid | Primary key |
| owner_id | uuid | Foreign key ke profiles.id |
| name | text | Nama kos |
| price | numeric(12,2) | Harga sewa |
| facilities | text | Informasi fasilitas |
| photo_path | text | Lokasi file foto di Storage |
| address | text | Alamat atau keterangan lokasi |
| latitude | double precision | Koordinat lintang GPS |
| longitude | double precision | Koordinat bujur GPS |
| status | text | pending, approved, atau rejected |
| rejection_reason | text | Alasan penolakan, boleh kosong |
| reviewed_by | uuid | Admin yang memeriksa, boleh kosong |
| reviewed_at | timestamptz | Waktu pemeriksaan, boleh kosong |
| created_at | timestamptz | Waktu pembuatan |
| updated_at | timestamptz | Waktu perubahan |

Relasi:
- Satu profil pemilik dapat memiliki banyak data kos.
- Satu data kos dimiliki oleh satu pemilik.
- reviewed_by mengacu ke profil admin yang melakukan pemeriksaan.

Foto disimpan di Supabase Storage pada bucket `kos-photos`. Database hanya menyimpan path foto.

### 4. Aturan Akses dan RLS

RLS wajib aktif pada tabel profiles dan kos.

**profiles:**
- Pengguna dapat membaca profilnya sendiri.
- Admin dapat membaca profil untuk kebutuhan pengelolaan.
- Pengguna tidak boleh mengubah role sendiri.
- Perubahan role admin dilakukan melalui pengelolaan database yang berwenang.

**kos:**
- Pengunjung dapat membaca kos dengan status approved.
- Pemilik dapat membaca seluruh data kos miliknya.
- Pemilik hanya dapat menambahkan data dengan owner_id miliknya sendiri dan status pending.
- Pemilik hanya dapat mengubah atau menghapus data miliknya sendiri.
- Pengajuan yang ditolak dapat diperbarui dan dikirim kembali dengan status pending.
- Admin dapat membaca seluruh pengajuan dan mengubah status pemeriksaan.
- Pemilik tidak boleh mengubah status menjadi approved sendiri.

**Storage:**
- Foto kos yang sudah dipublikasikan dapat dibaca oleh pengunjung.
- Pemilik hanya dapat mengunggah, mengubah, dan menghapus foto pada folder miliknya sendiri.
- Akses Storage juga dilindungi policy, bukan hanya pembatasan pada tampilan Flutter.

### 5. Konfigurasi Supabase

URL project dan anon/publishable key diberikan melalui dart-define ketika aplikasi dijalankan atau dibangun.

Contoh menjalankan aplikasi:

flutter run --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co --dart-define=SUPABASE_ANON_KEY=ANON_KEY

Contoh build APK:

flutter build apk --release --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co --dart-define=SUPABASE_ANON_KEY=ANON_KEY

Nilai konfigurasi tidak ditulis langsung di source code. Service role key tidak boleh dimasukkan ke aplikasi Flutter.

### 6. Package yang Dibutuhkan

| Package | Alasan | User Story |
|---|---|---|
| provider | State management | US01–US06 |
| supabase_flutter | Auth, database, dan Storage | US01, US04, US05, US06 |
| image_picker | Memilih foto kamar dari galeri | US04 |
| geolocator | Mengambil koordinat GPS dan memeriksa izin lokasi | US04 |

Package tersebut merupakan rencana kebutuhan. Instalasi package baru harus menunggu persetujuan pengguna.

### 7. Build dan Distribusi

1. Jalankan flutter analyze.
2. Jalankan flutter test.
3. Jalankan dan periksa aplikasi pada perangkat.
4. Build APK release dengan dart-define.
5. Periksa APK hasil build.
6. Buat GitHub Release dan lampirkan APK.

### 8. Prinsip Implementasi

- Menggunakan satu state management, yaitu Provider.
- Tidak menggunakan microservices atau cache tambahan.
- Tidak menambahkan fitur di luar PRD.
- Semua pembatasan akses penting ditegakkan melalui RLS.
- Migrasi database diperiksa terlebih dahulu dan hanya dijalankan setelah mendapat izin pengguna.
