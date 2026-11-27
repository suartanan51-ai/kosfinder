# PRODUCT REQUIREMENTS DOCUMENT (PRD)
## Aplikasi KosFinder – Versi 1

### 1. Masalah dan Tujuan

**Masalah:** Informasi kos seperti nama, harga sewa, fasilitas, foto kamar, dan lokasi belum terpusat sehingga pencari kos kesulitan memperoleh informasi secara lengkap. Pemilik kos juga membutuhkan sarana untuk mengelola informasi kosnya.

**Tujuan:**
- Menyediakan informasi kos dalam satu aplikasi.
- Memudahkan pencari kos menemukan kos berdasarkan nama dan rentang harga.
- Memudahkan pemilik mengelola informasi kos miliknya.
- Memastikan kos diperiksa admin sebelum ditampilkan kepada pencari kos.

### 2. Pengguna Aplikasi

1. **Pencari kos:** Melihat daftar dan detail kos tanpa harus login.
2. **Pemilik kos:** Login untuk menambah, mengedit, dan menghapus data kos miliknya.
3. **Admin:** Login untuk memeriksa, menyetujui, atau menolak data kos yang diajukan pemilik.

### 3. Ruang Lingkup Versi 1

**Fitur yang termasuk:**
- Menampilkan daftar dan detail kos.
- Menampilkan nama, harga sewa, fasilitas, foto kamar, dan lokasi kos.
- Pencarian berdasarkan nama kos.
- Filter berdasarkan rentang harga.
- Login pemilik dan admin.
- Pemilik menambahkan, mengedit, dan menghapus kos miliknya.
- Mengunggah foto kamar melalui galeri perangkat.
- Mengambil lokasi kos menggunakan GPS perangkat. GPS wajib aktif dan izin lokasi harus diberikan sebelum pengajuan dikirim.
- Admin menyetujui atau menolak pengajuan kos.
- Hanya kos yang telah disetujui admin yang ditampilkan kepada pencari kos.

**Fitur yang tidak termasuk:**
- Pembayaran kos secara online.
- Fitur chat langsung antara pencari dan pemilik kos.
- Rating dan ulasan kos.

### 4. Non-Functional Requirements (NFR)

- **Keamanan:** Hak akses pemilik dan admin harus diperiksa oleh backend. Pemilik tidak boleh mengubah atau menghapus data kos milik pengguna lain.
- **Keandalan:** Aplikasi menampilkan pesan yang jelas ketika koneksi gagal dan tidak menganggap operasi berhasil jika penyimpanan data gagal.
- **Usability:** Navigasi daftar, detail, pengelolaan kos, dan persetujuan admin harus mudah dipahami.
- **Performa:** Daftar kos dan detail ditampilkan tanpa penundaan yang tidak perlu pada koneksi internet yang tersedia.
- **Privasi:** Data akun dan informasi pengguna tidak boleh ditampilkan kepada pengguna yang tidak berwenang.

### 5. User Stories dan Acceptance Criteria

**US01 – Melihat daftar kos**

Sebagai pencari kos, saya ingin melihat daftar kos yang telah disetujui agar dapat menemukan informasi kos.

- **US01-AC1:** Given terdapat kos yang telah disetujui, When pencari kos membuka halaman daftar, Then aplikasi menampilkan daftar kos tersebut.
- **US01-AC2:** Given belum ada kos yang disetujui, When pencari kos membuka halaman daftar, Then aplikasi menampilkan informasi bahwa data kos belum tersedia.
- **US01-AC3:** Given koneksi internet gagal, When pencari kos membuka daftar kos, Then aplikasi menampilkan pesan kegagalan koneksi.

**US02 – Melihat detail kos**

Sebagai pencari kos, saya ingin melihat detail kos agar mengetahui informasi sebelum memilih kos.

- **US02-AC1:** Given pencari kos memilih salah satu kos, When halaman detail dibuka, Then aplikasi menampilkan nama, harga, fasilitas, foto kamar, dan lokasi kos.
- **US02-AC2:** Given data detail gagal dimuat karena koneksi, When pencari kos membuka detail, Then aplikasi menampilkan pesan kesalahan.

**US03 – Mencari dan memfilter kos**

Sebagai pencari kos, saya ingin mencari berdasarkan nama dan rentang harga agar lebih mudah menemukan kos yang sesuai.

- **US03-AC1:** Given terdapat data kos, When pencari kos memasukkan nama kos, Then aplikasi menampilkan hasil yang sesuai dengan pencarian.
- **US03-AC2:** Given pencari kos menentukan rentang harga, When filter diterapkan, Then aplikasi hanya menampilkan kos dalam rentang harga tersebut.
- **US03-AC3:** Given tidak ada hasil yang cocok, When pencarian atau filter diterapkan, Then aplikasi menampilkan informasi bahwa kos tidak ditemukan.

**US04 – Mengelola data kos**

Sebagai pemilik kos, saya ingin menambah, mengedit, dan menghapus data kos milik saya agar informasi kos tetap terkelola.

- **US04-AC1:** Given pemilik telah login, When pemilik mengisi nama, harga, fasilitas, foto, dan lokasi lalu mengirim pengajuan, Then data kos disimpan dengan status menunggu persetujuan. Foto kamar wajib tersedia dan lokasi wajib diperoleh melalui GPS.
- **US04-AC2:** Given pemilik memiliki data kos, When pemilik mengedit atau menghapus data tersebut, Then perubahan diproses sesuai hak aksesnya.
- **US04-AC3:** Given pemilik mencoba mengedit atau menghapus kos milik pemilik lain, When permintaan dikirim ke backend, Then sistem menolak permintaan tersebut.
- **US04-AC4:** Given koneksi gagal saat menyimpan data, When pemilik mengirim pengajuan atau perubahan, Then aplikasi menampilkan pesan kegagalan dan tidak menyatakan data berhasil disimpan.
- **US04-AC5:** Given pemilik belum mengunggah foto kamar, When pemilik mengirim pengajuan, Then aplikasi menolak pengajuan dan meminta foto kamar diunggah.
- **US04-AC6:** Given GPS tidak aktif atau izin lokasi ditolak, When pemilik mencoba mengirim pengajuan, Then aplikasi meminta pemilik mengaktifkan GPS dan memberikan izin lokasi.

**US05 – Login pengguna pengelola**

Sebagai pemilik kos atau admin, saya ingin login agar dapat mengakses fitur sesuai peran saya.

- **US05-AC1:** Given pengguna memasukkan akun yang valid, When login berhasil, Then aplikasi memberikan akses sesuai perannya.
- **US05-AC2:** Given pengguna memasukkan akun yang tidak valid, When login dilakukan, Then aplikasi menampilkan pesan kesalahan dan tidak memberikan akses.

**US06 – Memeriksa pengajuan kos**

Sebagai admin, saya ingin memeriksa pengajuan kos agar hanya kos yang disetujui yang ditampilkan kepada pencari kos.

- **US06-AC1:** Given terdapat pengajuan kos, When admin membuka halaman pengelolaan pengajuan, Then aplikasi menampilkan kos yang menunggu persetujuan.
- **US06-AC2:** Given admin menyetujui pengajuan, When persetujuan berhasil disimpan, Then status kos berubah menjadi disetujui dan kos dapat ditampilkan kepada pencari.
- **US06-AC3:** Given admin menolak pengajuan, When penolakan berhasil disimpan, Then status kos berubah menjadi ditolak dan kos tidak ditampilkan kepada pencari.
- **US06-AC4:** Given tidak ada pengajuan, When admin membuka halaman pengajuan, Then aplikasi menampilkan informasi bahwa belum ada pengajuan kos.
- **US06-AC5:** Given pengajuan kos ditolak admin, When pemilik memperbaiki data dan mengirim ulang, Then pengajuan disimpan kembali dengan status menunggu persetujuan.

### 6. Keputusan atas Pertanyaan yang Dikonfirmasi

1. **Lokasi GPS:** Pemilik wajib mengaktifkan GPS dan memberikan izin lokasi untuk mengambil lokasi kos. Pengajuan tidak dapat dikirim jika GPS tidak aktif atau izin lokasi ditolak.
2. **Foto kamar:** Foto kamar wajib diunggah. Pengajuan tidak dapat dikirim tanpa foto kamar.
3. **Pengajuan ditolak:** Pemilik boleh memperbaiki data kos yang ditolak dan mengirim ulang untuk diperiksa admin. Status pengajuan kembali menjadi menunggu persetujuan.
