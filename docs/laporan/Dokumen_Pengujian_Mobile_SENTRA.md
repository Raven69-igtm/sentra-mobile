# DOKUMEN HASIL PENGUJIAN BLACK-BOX MOBILE
## Aplikasi Mobile SENTRA (Sistem Entitas Pelaporan dan Tanggap Respons Aksi)

---

## 1. Identitas Proyek & Tim Pengembang

| Keterangan | Detail |
| :--- | :--- |
| **Nama Sistem** | SENTRA (Sistem Entitas Pelaporan dan Tanggap Respons Aksi) — Aplikasi Mobile Android |
| **Instansi Mitra** | Dinas Sosial, Pemberdayaan Perempuan dan Perlindungan Anak (Dinsos PPPA) Kabupaten Nganjuk |
| **Program Studi** | D4 Teknik Informatika Kampus 3 Nganjuk — Jurusan Teknologi Informasi |
| **Perguruan Tinggi** | Politeknik Negeri Jember (Tahun 2026) |
| **Ketua Tim** | Arief Dwi Firmansyah (`E41253007`) |
| **Anggota Tim** | 1. Alya Namiratuz Zahra (`E41252906`)<br>2. Aryasha Yusuf Pratama (`E41252124`)<br>3. Muhammad Ilham Rifqia F.F.R (`E41253154`)<br>4. Muhammad Rafi Abiyyuza (`E41252478`)<br>5. Muhammad Wahyu Mahardika (`E41252253`)<br>6. Novia Melinda Putri (`E41252197`) |

---

## 2. Tujuan, Metode, & Ruang Lingkup Pengujian

Dokumen ini disusun sebagai laporan hasil pengujian fungsional aplikasi mobile **SENTRA** menggunakan metode **Black-Box Testing**, yaitu pengujian yang berfokus pada kesesuaian fungsi, masukan (*input*), proses navigasi, validasi antarmuka, dan keluaran (*output*) yang diterima pengguna pada perangkat Android tanpa meninjau struktur kode internal.

Ruang lingkup pengujian mencakup **6 modul utama (28 skenario uji)** pada build rilis `app-release.apk` yang terhubung ke server produksi `https://sentra.pbltifnganjuk.com`:
1. Modul Splash Screen & Pelaporan Cepat Anonim (Tanpa Login),
2. Modul Autentikasi, Google Sign-In, OTP Gmail, & Pemulihan Kata Sandi,
3. Modul Beranda, Profil, & Pengaturan Keamanan Akun,
4. Modul Layanan PPPA (Pengaduan Lengkap, Tracking, Riwayat, Statistik, Informasi, & Chat),
5. Modul Layanan PJSRK (Bencana, Rehabilitasi Sosial, Permasalahan Sosial, Riwayat, & Tracking),
6. Modul Notifikasi Real-time, Kondisi Jaringan, Validasi Negatif, & Keamanan Sesi.

---

## 3. Lingkungan Pengujian

| Komponen | Spesifikasi |
| :--- | :--- |
| **Platform & Framework** | Android (`targetSdk 35`) — Flutter (Dart) |
| **Berkas Aplikasi Uji** | `app-release.apk` (`93,3 MB`) |
| **Application ID** | `com.example.sentra_mobile` |
| **Server API Produksi** | `https://sentra.pbltifnganjuk.com/api` (Laravel + MySQL) |
| **Layanan Autentikasi & Push** | Firebase Project `sentra-baru` (Google Sign-In OAuth 2.0 & FCM) |
| **Peta & Geocoding** | OpenStreetMap & Mapbox Geocoding API |
| **Perangkat Uji** | Smartphone Android (jaringan data seluler 4G & Wi-Fi) |

---

## 4. Hasil Pengujian Black-Box Testing

### 4.1 Modul Splash Screen & Pelaporan Cepat Anonim (Tanpa Login)

| ID Uji | Skenario Pengujian | Langkah Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
| :-: | :--- | :--- | :--- | :--- | :-: |
| **MOB-01** | Tampilan *Splash & Welcome Screen* | Buka aplikasi SENTRA pada perangkat Android. | Muncul layar gradasi hijau–biru dengan logo SENTRA, audio sambutan (dapat di-mute), tombol **Pelaporan Cepat**, dan tombol **Masuk atau Daftar**. | Tampilan sesuai rancangan dan tombol navigasi merespons dengan baik. | **LULUS** |
| **MOB-02** | Kirim Laporan Cepat PPPA tanpa login | Klik **Pelaporan Cepat** → pilih **PPPA** → isi NIK, nama, telepon, alamat, deskripsi → klik **Kirim Laporan Sekarang**. | Laporan terkirim tanpa wajib login, muncul dialog hijau **Laporan Terkirim**, badge `ID Laporan`, dan tombol **Salin ID & Selesai**. | Nomor tiket `RKN...` tampil, dapat disalin, dan masuk ke daftar Laporan Cepat Admin PPA. | **LULUS** |
| **MOB-03** | Kirim Laporan Cepat PJSRK tanpa login (*Permasalahan Sosial / Bencana / Rehabilitasi*) | Klik **Pelaporan Cepat** → pilih salah satu layanan **PJSRK** → isi nama, telepon, lokasi, jenis, deskripsi → klik **Submit**. | Laporan terkirim tanpa diblokir login, muncul dialog bertema oranye PJSRK bergaya sama dengan PPPA, badge `ID Laporan`, dan tombol **Salin ID & Selesai**. | Laporan terkirim tanpa login, dialog oranye PJSRK tampil, dan masuk ke Admin Dinsos. | **LULUS** |

### 4.2 Modul Autentikasi, Google Sign-In, OTP Gmail, & Pemulihan Kata Sandi

| ID Uji | Skenario Pengujian | Langkah Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
| :-: | :--- | :--- | :--- | :--- | :-: |
| **MOB-04** | Login manual menggunakan nomor HP / email & sandi | Masukkan nomor HP (atau awalan `62...` / email) dan kata sandi valid → klik **Masuk**. | Pengguna berhasil masuk dan diarahkan ke halaman **Beranda**. | Berhasil masuk ke Beranda dengan lencana *Akun terverifikasi*. | **LULUS** |
| **MOB-05** | Login dengan kredensial salah / akun nonaktif | Masukkan kata sandi salah atau akun yang dinonaktifkan Superadmin → klik **Masuk**. | Sistem menolak akses dan menampilkan pesan kesalahan yang jelas pada layar tanpa crash. | Pesan kesalahan tampil pada notifikasi snackbar merah. | **LULUS** |
| **MOB-06** | Login & Daftar menggunakan **Masuk dengan Google** | Klik **Masuk dengan Google** → pilih akun Gmail → lengkapi data bila akun baru. | Dialog pemilih akun Google muncul tanpa `Error 10` dan pengguna langsung masuk ke Beranda setelah autentikasi sukses. | Login Google berjalan lancar dan akun langsung aktif. | **LULUS** |
| **MOB-07** | Daftar akun manual & verifikasi OTP Gmail | Buka tab **Daftar** → isi seluruh kolom termasuk email Gmail & sandi min. 8 karakter (huruf & angka) → klik **Daftar** → masukkan 6 digit OTP. | Indikator kekuatan sandi tampil rapi, 6 digit OTP dari Gmail dapat diketik/ditempel, akun aktif dan masuk Beranda. | Pendaftaran manual, pengiriman OTP, dan aktivasi akun berhasil. | **LULUS** |
| **MOB-08** | Lupa Kata Sandi 3 tahap (*Email → OTP → Sandi Baru*) | Klik **Lupa Kata Sandi?** → masukkan Gmail terdaftar → masukkan 6 digit OTP → buat sandi baru (min. 8 karakter huruf & angka). | OTP terkirim ke Gmail, verifikasi berhasil, sandi baru tersimpan, dan akun dapat login memakai sandi baru. | Alur 3 tahap berjalan tuntas dan login dengan sandi baru berhasil. | **LULUS** |
| **MOB-09** | Pemulihan sesi otomatis & keluar (*Logout*) | Tutup lalu buka ulang aplikasi, kemudian uji tombol **Keluar dari Akun** di Profil. | Saat aplikasi dibuka kembali pengguna tetap dalam kondisi masuk; saat logout sesi berakhir dan kembali ke halaman Login. | Sesi persisten berfungsi dan logout berjalan bersih. | **LULUS** |

### 4.3 Modul Beranda, Profil, & Pengaturan Keamanan Akun

| ID Uji | Skenario Pengujian | Langkah Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
| :-: | :--- | :--- | :--- | :--- | :-: |
| **MOB-10** | Pencarian layanan & navigasi Beranda | Ketik kata kunci (mis. `Bencana` atau `PPPA`) di kolom pencarian Beranda, lalu cek kartu **PPPA**, **PJSRK**, dan **PSK**. | Hasil pencarian mengarahkan ke layanan terkait; kartu **PSK** menampilkan status *Segera Hadir*. | Navigasi antar menu berjalan responsif dan akurat. | **LULUS** |
| **MOB-11** | Ubah data Profil pengguna | Buka tab **Profil** → ubah nama atau alamat → klik **Ubah Profil**. | Data profil terperbarui dan langsung sinkron dengan data pengguna di Web Admin. | Perubahan data profil berhasil disimpan. | **LULUS** |
| **MOB-12** | Buat / Ubah Kata Sandi SENTRA dari Profil | Pada akun Google yang belum memiliki sandi, buka dialog **Buat Kata Sandi SENTRA** → isi sandi min. 8 karakter (huruf & angka). | Tampilan indikator kekuatan sandi rapi tanpa bertumpuk, sandi tersimpan dan akun dapat login manual. | Berhasil disimpan dan dialog tampil bersih. | **LULUS** |

### 4.4 Modul Layanan PPPA (Pengaduan Lengkap, Tracking, Riwayat, Statistik, Informasi, & Chat)

| ID Uji | Skenario Pengujian | Langkah Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
| :-: | :--- | :--- | :--- | :--- | :-: |
| **MOB-13** | Kirim Pengaduan PPPA Lengkap (3 Tahap) | Buka **PPPA → Buat Laporan** → isi Data Diri, Kronologi (termasuk data anak/terlapor opsional), Waktu & Lokasi → konfirmasi Pratinjau → **Kirim**. | Laporan tersimpan, nomor tiket `RKN...` tampil, dan data masuk lengkap ke panel Admin PPPA. | Berhasil terkirim dan tampil lengkap di Web Admin PPPA. | **LULUS** |
| **MOB-14** | Lacak Status Laporan PPPA (*Tracking*) | Masukkan ID Laporan pada kartu **Lacak Status Laporan** → klik tombol cari. | Stepper progres menampilkan status aktual (`Dikirim`, `Diterima`, `Diproses`, `Selesai`, `Ditolak`, atau `Dirujuk`). | Status progres dan keterangan rujukan sesuai dengan data Web Admin. | **LULUS** |
| **MOB-15** | Filter & pencarian Riwayat Laporan PPPA | Buka menu **Riwayat** → cari nama/ID laporan dan ubah filter status. | Daftar laporan milik akun tampil akurat beserta detail lengkap saat diklik. | Daftar dan detail laporan tampil sesuai filter. | **LULUS** |
| **MOB-16** | Grafik Statistik & Informasi Terkini PPPA | Gulir ke bagian **Statistik Laporan** dan **Informasi Terkini** di halaman PPPA. | Grafik jumlah kasus per kategori serta berita dan foto terbaru dari Admin Web termuat utuh. | Grafik dan gambar informasi termuat tanpa error. | **LULUS** |
| **MOB-17** | Chat Konsultasi dengan Admin PPPA | Buka menu **Konsultasi** → kirim pesan teks → Admin membalas dari panel Web PPPA. | Pesan terkirim instan, muncul indikator mengetik, dan balasan Admin langsung tampil di layar chat mobile. | Komunikasi dua arah berjalan real-time tanpa pesan ganda. | **LULUS** |

### 4.5 Modul Layanan PJSRK (Bencana, Rehabilitasi, Permasalahan Sosial, Riwayat, & Tracking)

| ID Uji | Skenario Pengujian | Langkah Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
| :-: | :--- | :--- | :--- | :--- | :-: |
| **MOB-18** | Kirim laporan **Rehabilitasi Sosial** (+ foto & lokasi peta) | Buka **PJSRK → Rehabilitasi Sosial** → pilih kategori (*Tunawisma/Anak Terlantar*), isi detail, tentukan titik peta GPS, unggah foto → kirim. | Halaman **Laporan Terkirim** bertema oranye PJSRK tampil dengan nomor tiket `RKN...` dan laporan masuk ke Admin Dinsos. | Berhasil terkirim lengkap dengan foto dan titik lokasi peta. | **LULUS** |
| **MOB-19** | Kirim laporan **Pengaduan Bencana** (3 tahap + foto) | Buka **PJSRK → Pengaduan Bencana** → isi *Kejadian* (termasuk kebutuhan mendesak), pilih *Lokasi* peta + foto → *Kirim*. | Laporan terkirim sesuai jam WIB, masuk Admin Dinsos, dan tampil di halaman sukses PJSRK berwarna oranye. | Berhasil terkirim dan seluruh foto dapat dibuka di Admin Dinsos & Mobile. | **LULUS** |
| **MOB-20** | Kirim laporan **Permasalahan Sosial** (+ foto & opsi rahasia) | Buka **PJSRK → Permasalahan Sosial** → isi kategori, judul, uraian, lokasi peta, foto, dan toggle rahasia → kirim. | Laporan masuk ke Admin Dinsos dengan keterangan kerahasiaan sesuai pilihan pengguna. | Tersimpan akurat dan tampil di Admin Dinsos. | **LULUS** |
| **MOB-21** | Riwayat & Lacak Status Laporan PJSRK | Buka **Riwayat Laporan PJSRK** (filter *Diproses/Selesai/Ditolak*) dan uji **Lacak Status Laporan**. | Hanya menampilkan laporan PJSRK milik pengguna aktif, stepper status & detail lokasi/foto termuat lengkap. | Data sinkron penuh dengan status dari Admin Dinsos. | **LULUS** |

### 4.6 Modul Notifikasi Real-time, Kondisi Jaringan, Validasi Negatif, & Keamanan

| ID Uji | Skenario Pengujian | Langkah Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
| :-: | :--- | :--- | :--- | :--- | :-: |
| **MOB-22** | Daftar & filter Notifikasi + warna kategori PJSRK | Buka ikon lonceng **Notifikasi** di Beranda → uji tab *Semua*, *PPA*, *PJSRK*, *Pesan*. | Badge angka belum dibaca terhitung tepat; kartu notifikasi *PJSRK* belum dibaca tampil dengan warna oranye hangat. | Filter kategori dan warna kartu tampil sesuai jenis layanan. | **LULUS** |
| **MOB-23** | Waktu Notifikasi (WIB) & tandai sudah dibaca | Kirim laporan baru lalu buka halaman **Notifikasi** dan ketuk kartu notifikasi belum dibaca. | Waktu tampil **`Baru saja`** sesuai WIB, status berubah sudah dibaca, dan angka badge berkurang. | Waktu notifikasi akurat dan status dibaca tersimpan ke server. | **LULUS** |
| **MOB-24** | Push Notification saat aplikasi di latar belakang | Admin mengubah status laporan di Web saat aplikasi mobile berada di latar belakang (*background*). | Notifikasi muncul di bilah notifikasi Android membawa judul dan pembaruan status laporan. | Notifikasi push diterima di perangkat Android. | **LULUS** |
| **MOB-25** | Uji ketahanan jaringan (*Mode Pesawat / Offline*) | Aktifkan mode pesawat lalu buka Riwayat, Detail, atau Informasi. | Aplikasi tidak tertutup paksa (*force close*); muncul pesan koneksi ramah disertai tombol *Coba Lagi*. | Tidak terjadi crash dan tombol muat ulang bekerja normal. | **LULUS** |
| **MOB-26** | Uji pencegahan ketukan ganda (*Double Tap*) | Tekan tombol kirim laporan atau tombol masuk dua kali dengan cepat. | Tombol otomatis dinonaktifkan saat proses berlangsung sehingga hanya satu pengiriman yang diproses. | Tidak ada laporan atau pengiriman ganda. | **LULUS** |
| **MOB-27** | Uji validasi negatif formulir (input kosong / format salah) | Coba kirim formulir dengan NIK kurang dari 16 digit, nomor HP tidak diawali `0`, atau kata sandi kurang dari 8 karakter. | Pengiriman ditahan sebelum dikirim ke server dan pesan peringatan muncul di bawah kolom terkait. | Semua kolom memvalidasi masukan tidak valid dengan tepat. | **LULUS** |
| **MOB-28** | Uji keamanan sesi saat token dicabut Admin | Akses menu riwayat setelah sesi/token akun dicabut atau akun dinonaktifkan oleh Superadmin. | Aplikasi otomatis menghapus sesi lokal dan mengarahkan pengguna kembali ke halaman Login. | Proteksi sesi dan pengalihan ke halaman Login berjalan baik. | **LULUS** |

---

## 5. Rekapitulasi Hasil Pengujian Black-Box Testing

| No | Modul yang Diuji | Jumlah Skenario | Lulus | Gagal | Persentase Keberhasilan |
| :-: | :--- | :-: | :-: | :-: | :-: |
| 1 | Splash Screen & Pelaporan Cepat Anonim (`MOB-01` s/d `MOB-03`) | 3 | 3 | 0 | 100% |
| 2 | Autentikasi, Google Sign-In, OTP Gmail & Reset Sandi (`MOB-04` s/d `MOB-09`) | 6 | 6 | 0 | 100% |
| 3 | Beranda, Profil & Pengaturan Keamanan Akun (`MOB-10` s/d `MOB-12`) | 3 | 3 | 0 | 100% |
| 4 | Layanan PPPA (Pengaduan, Tracking, Riwayat, Statistik, Informasi, Chat) (`MOB-13` s/d `MOB-17`) | 5 | 5 | 0 | 100% |
| 5 | Layanan PJSRK (Bencana, Rehabilitasi, Permasalahan Sosial, Riwayat, Tracking) (`MOB-18` s/d `MOB-21`) | 4 | 4 | 0 | 100% |
| 6 | Notifikasi Real-time, Kondisi Jaringan, Validasi & Keamanan (`MOB-22` s/d `MOB-28`) | 7 | 7 | 0 | 100% |
| **Total** | **Seluruh Modul Aplikasi Mobile SENTRA** | **28** | **28** | **0** | **100%** |

---

## 6. Kesimpulan Pengujian

Berdasarkan hasil pengujian **Black-Box Testing** terhadap **28 skenario uji** yang mencakup seluruh fitur utama maupun kondisi validasi negatif pada perangkat Android, seluruh fungsi aplikasi mobile **SENTRA** berjalan dengan baik dengan tingkat keberhasilan **100% (28 dari 28 skenario LULUS)**. Aplikasi telah terhubung dengan stabil ke server produksi, mampu menangani pelaporan anonim maupun terautentikasi, menyinkronkan status serta notifikasi secara real-time, dan dinyatakan **layak digunakan**.

---

**Disahkan di Nganjuk, Desember 2026**  
Tim Pengembang SENTRA — Program Studi D4 Teknik Informatika Kampus 3 Nganjuk, Politeknik Negeri Jember
