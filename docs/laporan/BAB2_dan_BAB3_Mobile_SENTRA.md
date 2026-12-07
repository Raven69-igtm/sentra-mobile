# Konten Laporan Proyek Tugas Akhir — Bagian Mobile SENTRA

Dokumen ini disiapkan agar dapat langsung disalin ke dokumen Microsoft Word laporan tugas akhir **SENTRA (Sistem Entitas Pelaporan dan Tanggap Respons Aksi)** pada:
- **Subbab 2.1.3 b. Mock Up UI — Mobile Application** (menggantikan teks *placeholder* pada halaman 67–71),
- **Subbab 3.4 Implementasi Kode Program Mobile** (halaman 93), dan
- **Subbab 3.6 Hasil Pengujian Mobile** (halaman 93).

---

## 2.1.3 Mock Up UI

### b. Mobile Application

#### 1) Halaman Splash Screen Mobile dan Laporan Cepat
Merupakan tampilan gerbang awal (*Splash/Welcome Screen*) dan menu **Pelaporan Cepat** aplikasi mobile SENTRA. Pada sisi kiri (*Splash Screen*) ditampilkan latar gradasi hijau–biru dengan logo SENTRA, keterangan *Dinas Sosial dan PPA Kabupaten Nganjuk*, ikon kontrol audio di pojok kanan atas, tombol **Pelaporan Cepat** untuk pelaporan instan tanpa akun, serta tombol **Masuk atau Daftar**. Pada sisi kanan (**Pelaporan Cepat**) terdapat header bertuliskan *"Ada yang perlu dilaporkan?"* beserta pengelompokan dua layanan utama, yaitu kartu **PJSRK** berwarna oranye dengan sub-layanan *Permasalahan Sosial*, *Rehabilitasi Sosial*, dan *Bencana Alam*, serta kartu **PPPA** berwarna hijau untuk layanan *Perempuan & Anak* (*Pengaduan Kekerasan* dan *Pemberdayaan Anak*).

#### 2) Halaman Login, Buat Akun, dan Lupa Kata Sandi
Merupakan rangkaian antarmuka autentikasi pengguna masyarakat pada aplikasi mobile SENTRA yang terdiri atas tiga halaman utama. Halaman pertama (**Masuk ke SENTRA**) menyediakan pengalih tab *Masuk* dan *Daftar*, kolom *Nomor Telepon atau Email*, kolom *Kata Sandi* dengan tombol tampil/sembunyikan sandi, tautan *Ganti Nomor?* dan *Lupa Kata Sandi?*, tombol **Masuk**, serta tombol **Masuk dengan Google**. Halaman kedua (**Buat Akun Baru**) mendukung pendaftaran instan melalui tombol **Daftar dengan Google** maupun pengisian formulir manual (*Nama Lengkap*, *Email (Gmail)* untuk pengiriman kode OTP aktivasi, *Kata Sandi* minimal 8 karakter kombinasi huruf dan angka, *Konfirmasi Kata Sandi*, *Nomor Telepon*, pertanyaan keamanan, jenis kelamin, dan alamat). Halaman ketiga (**Lupa Kata Sandi**) memandu pemulihan sandi melalui tiga tahap berurutan (*Email → OTP → Sandi Baru*) menggunakan verifikasi OTP 6 digit ke Gmail terdaftar.

#### 3) Halaman Home Screen, Profil, dan Notifikasi
Merupakan tampilan utama setelah pengguna berhasil masuk ke aplikasi mobile SENTRA. Halaman kiri (**Beranda / Home Screen**) menampilkan sapaan nama pengguna beserta lencana *Akun terverifikasi*, tombol lonceng notifikasi dengan lencana jumlah pesan belum dibaca, kolom pencarian layanan, kartu menu layanan **PPPA**, **PJSRK**, dan **PSK (Segera Hadir)**, serta bilah navigasi bawah (*Beranda* dan *Profil*). Halaman tengah (**Notifikasi**) menyediakan tab filter (*Semua*, *PPA*, *PJSRK*, *Pesan*, *Laporan*, *Lainnya*) dan daftar kartu pemberitahuan (*Laporan Terkirim* dan *Pesan Baru*) lengkap dengan penanda waktu relatif dan kategori layanan. Halaman kanan (**Profil**) menampilkan avatar inisial pengguna, rincian *Informasi Pribadi* (*Nama Lengkap*, *Jenis Kelamin*, *Nomor Telepon*, *Email*, *Alamat Lengkap*), tombol **Ubah Profil**, pengaturan kata sandi keamanan akun, serta status penautan **Akun Google**.

#### 4) Halaman Fitur Dinas PPPA
Merupakan kumpulan antarmuka layanan **Pemberdayaan Perempuan dan Perlindungan Anak (PPPA)** bertema hijau pada aplikasi mobile SENTRA. Halaman utama **PPPA** memuat ringkasan layanan, tiga menu akses cepat (*Buat Laporan*, *Riwayat*, dan *Konsultasi*), kartu **Lacak Status Laporan**, diagram progres **Perkembangan Laporan** (*Dikirim → Diterima → Diproses → Selesai*), grafik **Statistik Laporan** per kategori kasus, serta daftar **Informasi Terkini** dari admin. Proses pelaporan dilengkapi **Formulir Pengaduan PPPA** bertahap tiga langkah (*Data Diri → Kronologi → Waktu & Lokasi*), halaman **Riwayat Laporan PPA** dengan kolom pencarian dan filter status, serta halaman **Pesan Konsultasi** untuk berkomunikasi dua arah secara langsung dengan *Admin PPA*.

#### 5) Halaman Fitur Dinsos PJSRK
Merupakan kumpulan antarmuka layanan **Pelayanan Jaminan Sosial dan Rehabilitasi Kesejahteraan (PJSRK)** bertema oranye pada aplikasi mobile SENTRA. Halaman utama **PJSRK** menampilkan pengantar layanan, tiga pilihan pengaduan (*Rehabilitasi Sosial*, *Pengaduan Bencana*, dan *Permasalahan Sosial*), serta kartu **Lacak Status Laporan** lengkap dengan stepper progres dan tombol *Lihat Detail Laporan*. Formulir **Rehabilitasi Sosial** menyediakan pilihan kategori (*Tunawisma* atau *Anak Terlantar*), rincian demografi, kondisi saat ditemukan, peta penentuan koordinat GPS, serta unggah foto; formulir **Pengaduan Bencana** dibagi menjadi tiga tahap (*Kejadian → Lokasi → Kirim*) untuk mencatat jenis bencana, waktu, tingkat dampak, jumlah jiwa terdampak, dan rumah rusak; formulir **Permasalahan Sosial** mencatat kategori masalah, judul, uraian, peta lokasi, dan bukti foto; sedangkan halaman **Riwayat Laporan PJSRK** memantau daftar seluruh laporan PJSRK milik pengguna beserta filter statusnya.

---

## 3.4 Implementasi Kode Program Mobile

### 3.4.1 Inisialisasi Aplikasi, Firebase, & Pemulihan Sesi Awal
**Sumber:** `lib/main.dart`  
**Penjelasan:** Menyiapkan environment `.env`, menyinkronkan URL backend `ApiClient`, menginisialisasi Firebase & handler notifikasi latar belakang (FCM), memasang handler global HTTP `401 Unauthorized` agar sesi yang kedaluwarsa otomatis diarahkan ke `LoginPage`, serta memulihkan sesi pengguna melalui `StartupGate` saat aplikasi dibuka.

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  ApiClient.syncBaseUrl();
  await initializeDateFormatting('id_ID', null);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (!kIsWeb) {
    await NotificationService.initialize();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  ApiClient.onUnauthorized = () async {
    await AuthSession.clear();
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  };

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LoginController()),
          ChangeNotifierProvider(create: (_) => RegisterController()),
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => ChatController()),
          ChangeNotifierProvider(create: (_) => LaporanController()),
          ChangeNotifierProvider(create: (_) => NotificationBadgeProvider()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}
```

---

### 3.4.2 Klien HTTP API, Token Bearer Sanctum, & Penanganan Error
**Sumber:** `lib/core/network/api_client.dart`  
**Penjelasan:** Mengelola konfigurasi URL backend (`--dart-define` atau `.env` menuju `https://sentra.pbltifnganjuk.com/api`), menyisipkan header `Authorization: Bearer <token>` secara otomatis melalui interceptor `Dio`, memisahkan `externalDio` agar token SENTRA tidak pernah bocor ke layanan peta pihak ketiga, serta memicu `onUnauthorized` saat server mengembalikan HTTP `401`.

```dart
class ApiClient {
  static String get apiOrigin {
    if (_apiOriginOverride.isNotEmpty) {
      return _stripTrailingSlash(_apiOriginOverride);
    }
    final envOrigin = _readEnv('SENTRA_API_ORIGIN');
    if (envOrigin.isNotEmpty) {
      return _stripTrailingSlash(envOrigin);
    }
    return '$protocol://$baseUrl';
  }

  static void syncBaseUrl() {
    dio.options.baseUrl = '$apiOrigin/api';
  }

  static Dio _createDio() {
    final client = Dio(
      BaseOptions(
        baseUrl: '$apiOrigin/api',
        connectTimeout: const Duration(seconds: 12),
        sendTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.headers['Authorization'] == null) {
            final token = _authToken ?? await AkunPrefs.getToken();
            if (token != null && token.isNotEmpty) {
              _authToken = token;
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) {
          final status = error.response?.statusCode;
          final path = error.requestOptions.path;
          final isAuthEndpoint =
              path.contains('/auth/login') ||
              path.contains('/auth/register') ||
              path.contains('/user');

          if (status == 401 &&
              error.requestOptions.headers['Authorization'] != null &&
              !isAuthEndpoint &&
              !_isHandlingUnauthorized &&
              onUnauthorized != null) {
            _isHandlingUnauthorized = true;
            onUnauthorized!.call();
          }
          handler.next(error);
        },
      ),
    );
    return client;
  }
}
```

---

### 3.4.3 Autentikasi Google Sign-In & Normalisasi Login
**Sumber:** `lib/features/auth/services/google_auth_service.dart` dan `lib/features/auth/repositories/login_repository.dart`  
**Penjelasan:** Membungkus SDK `google_sign_in` lintas platform dengan `GOOGLE_WEB_CLIENT_ID` dari project Firebase `sentra-baru` agar memperoleh `idToken`/`accessToken` yang diverifikasi oleh endpoint `POST /api/auth/google`, serta menormalisasi input nomor telepon (`+62`/`62` → `0`) maupun email saat pengguna masuk secara manual.

```dart
class GoogleAuthService {
  Future<GoogleAuthTokens?> signIn({bool forceAccountPicker = true}) async {
    final googleSignIn = _createClient();
    if (forceAccountPicker) {
      try {
        await googleSignIn.signOut();
      } catch (_) {}
    }
    final GoogleSignInAccount? account = await googleSignIn.signIn();
    if (account == null) return null;

    final GoogleSignInAuthentication auth = await account.authentication;
    return GoogleAuthTokens(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
  }
}

class LoginRepository {
  static String normalizeIdentifier(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.contains('@')) return trimmed;

    final digits = trimmed.replaceAll(RegExp(r'[\s\-\(\)\.]'), '');
    if (digits.startsWith('+62')) return '0${digits.substring(3)}';
    if (digits.startsWith('62') && digits.length >= 10) {
      return '0${digits.substring(2)}';
    }
    return digits;
  }
}
```

---

### 3.4.4 Pemulihan Kata Sandi 3 Tahap via OTP Gmail
**Sumber:** `lib/features/auth/repositories/otp_password_repository.dart`  
**Penjelasan:** Mengimplementasikan komunikasi API pemulihan kata sandi tanpa login dalam tiga langkah berurutan: mengirim OTP 6 digit ke Gmail terdaftar (`/auth/forgot-password/email`), memverifikasi kode OTP untuk memperoleh `reset_token` sementara (`/auth/forgot-password/verify-otp`), dan menyimpan kata sandi baru (`/auth/forgot-password/reset`).

```dart
class OtpPasswordRepository {
  Future<OtpSendResult> sendOtp(String email) async {
    final response = await ApiClient.postRequest(
      Endpoints.forgotPasswordEmail,
      {'email': email.trim().toLowerCase()},
    );
    final data = response.data;
    if (data is Map && data['success'] == true) {
      return OtpSendResult(
        message: data['message']?.toString() ?? 'Kode OTP telah dikirim.',
        expiresInSeconds:
            int.tryParse(data['expires_in_seconds']?.toString() ?? '') ?? 300,
      );
    }
    throw ApiException(message: 'Gagal mengirim kode OTP.');
  }

  Future<String> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await ApiClient.postRequest(
      Endpoints.verifyPasswordOtp,
      {'email': email.trim().toLowerCase(), 'otp': otp.trim()},
    );
    final data = response.data;
    if (data is Map && data['success'] == true && data['reset_token'] is String) {
      return data['reset_token'] as String;
    }
    throw ApiException(message: 'Kode OTP tidak valid atau kedaluwarsa.');
  }
}
```

---

### 3.4.5 Laporan Cepat Anonim PPPA & PJSRK Tanpa Login
**Sumber:** `lib/features/report/services/quick_report_service.dart` dan `lib/features/pjsrk/repositories/pjsrk_quick_report_repository.dart`  
**Penjelasan:** Memungkinkan masyarakat mengirim laporan darurat secara cepat untuk layanan **PPPA** (`/laporan-cepat`) maupun **PJSRK** (`/pjsrk/cepat`) tanpa harus login terlebih dahulu (`idAkun` bersifat opsional; apabila `null`, server mencatat laporan pada akun `guest` dan mengembalikan nomor tiket resmi).

```dart
class PjsrkQuickReportRepository {
  static const String layananBencana = 'pengaduan_bencana';
  static const String layananRehabilitasi = 'rehabilitasi_sosial';
  static const String layananPermasalahan = 'permasalahan_sosial';

  Future<String> kirim({
    int? idAkun,
    required String layanan,
    required String nama,
    required String telepon,
    required String lokasi,
    required String jenis,
    required String deskripsi,
  }) async {
    final response = await ApiClient.postRequest(Endpoints.pjsrkCepat, {
      if (idAkun != null && idAkun > 0) 'id_akun': idAkun,
      'layanan': layanan,
      'nama': nama.trim(),
      'telepon': telepon.trim(),
      'lokasi': lokasi.trim(),
      'jenis': jenis.trim(),
      'deskripsi': deskripsi.trim(),
    });

    final body = response.data;
    if (body is Map && body['data'] is Map && body['data']['id_laporan'] != null) {
      return body['data']['id_laporan'].toString().trim();
    }
    throw ApiException(message: 'Server tidak mengembalikan nomor laporan.');
  }
}
```

---

### 3.4.6 Pengiriman Laporan Lengkap PJSRK (Multipart Foto & GPS)
**Sumber:** `lib/features/pjsrk/repositories/pjsrk_report_repository.dart`  
**Penjelasan:** Menyusun payload `multipart/form-data` berisi data kejadian bencana (jenis, waktu dengan offset WIB `+07:00`, tingkat dampak, jiwa terdampak, rumah rusak, kebutuhan mendesak), koordinat GPS peta, serta hingga 4 lampiran foto bukti (`foto[]`) ke endpoint `POST /api/pjsrk/bencana`.

```dart
class PjsrkReportRepository {
  Future<String> kirim({
    required int idAkun,
    required PjsrkReportEventModel event,
    required PjsrkReportLocationModel lokasi,
  }) async {
    final FormData form = FormData();
    form.fields.addAll([
      MapEntry('id_akun', idAkun.toString()),
      MapEntry('jenis_bencana', event.jenisBencana),
      MapEntry('waktu_kejadian', _waktuKejadian(event)),
      MapEntry('tingkat_dampak', event.tingkatDampak),
      MapEntry('jiwa_terdampak', event.jiwaTerdampak.toString()),
      MapEntry('rumah_rusak', event.rumahRusak.toString()),
      MapEntry('keterangan', event.keterangan),
      for (final String kebutuhan in event.kebutuhan)
        MapEntry('kebutuhan_mendesak[]', kebutuhan),
      MapEntry('alamat', lokasi.alamat),
      MapEntry('latitude', lokasi.latitude.toString()),
      MapEntry('longitude', lokasi.longitude.toString()),
      MapEntry('kontak', lokasi.kontak),
    ]);

    for (final XFile foto in lokasi.foto) {
      final bytes = await foto.readAsBytes();
      final nama = _namaFoto(foto);
      form.files.add(
        MapEntry(
          'foto[]',
          MultipartFile.fromBytes(bytes, filename: nama, contentType: _tipeFoto(nama)),
        ),
      );
    }

    final response = await ApiClient.postMultipart(Endpoints.pjsrkBencana, form);
    return _bacaIdLaporan(response.data);
  }
}
```

---

### 3.4.7 Pelacakan Status Laporan & Riwayat Pengguna
**Sumber:** `lib/features/report/repositories/report_repository.dart`  
**Penjelasan:** Mengambil daftar riwayat laporan milik pengguna terautentikasi berdasarkan lingkup layanan (`scope`: `pppa` atau `pjsrk`) serta melakukan pelacakan status tiket laporan melalui endpoint `POST /api/track-report` yang mengembalikan ringkasan status (`dikirim`, `diterima`, `diproses`, `selesai`, `ditolak`, `dirujuk`).

```dart
class LaporanRepository {
  Future<List<LaporanModel>> getUserReports(int userId, {String? scope}) async {
    final response = await ApiClient.getRequest(
      '${Endpoints.userReports}/$userId',
      params: scope != null && scope.isNotEmpty ? {'scope': scope} : null,
    );
    final List<dynamic> data = (response.data['laporan'] as List?) ?? const [];
    return data
        .map((e) => LaporanModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<TrackingReportResult> trackingReport(
    String trackingCode, {
    String? scope,
  }) async {
    final normalizedCode = trackingCode.trim().toUpperCase();
    final response = await ApiClient.postRequest(Endpoints.trackReport, {
      'id_laporan': normalizedCode,
      if (scope != null && scope.isNotEmpty) 'scope': scope,
    });
    return TrackingReportResult.fromResponse(
      Map<String, dynamic>.from(response.data as Map),
      fallbackId: normalizedCode,
    );
  }
}
```

---

### 3.4.8 Komunikasi Chat WebSocket & Koreksi Zona Waktu Notifikasi
**Sumber:** `lib/features/chat/controllers/chat_controller.dart` dan `lib/features/notification/views/notification_screen.dart`  
**Penjelasan:** Mengelola koneksi WebSocket dua arah dengan *exponential backoff reconnect* dan indikator mengetik (`typing`) untuk fitur konsultasi Admin PPPA, serta mengonversi stempel waktu notifikasi server (UTC maupun lokal) menjadi waktu relatif berbahasa Indonesia yang akurat pada perangkat pengguna.

```dart
class NotificationPage extends StatefulWidget {
  static DateTime? parseNotificationDate(String dateString, {DateTime? now}) {
    final trimmed = dateString.trim();
    if (trimmed.isEmpty) return null;

    final normalized = trimmed.replaceFirst(' ', 'T');
    final hasZone = RegExp(r'(Z|z|[+-]\d{2}:?\d{2})$').hasMatch(normalized);
    try {
      if (hasZone) return DateTime.parse(normalized).toLocal();
      final referenceNow = now ?? DateTime.now();
      final asUtc = DateTime.parse('${normalized}Z').toLocal();
      if (asUtc.isAfter(referenceNow.add(const Duration(minutes: 5)))) {
        return DateTime.parse(normalized);
      }
      return asUtc;
    } catch (_) {
      return null;
    }
  }

  static String formatRelativeDate(String dateString, {DateTime? now}) {
    final referenceNow = now ?? DateTime.now();
    final dateTime = parseNotificationDate(dateString, now: referenceNow);
    if (dateTime == null) return dateString;

    final difference = referenceNow.difference(dateTime);
    if (difference.isNegative || difference.inMinutes < 1) return 'Baru saja';
    if (difference.inHours < 1) return '${difference.inMinutes} menit lalu';
    if (difference.inDays < 1) return '${difference.inHours} jam lalu';
    if (difference.inDays < 7) return '${difference.inDays} hari lalu';
    return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
  }
}
```

---

## 3.6 Hasil Pengujian Mobile

Pengujian aplikasi mobile SENTRA (Flutter Android) dilakukan menggunakan metode **Black-Box Testing** secara langsung pada perangkat Android dengan build rilis `app-release.apk` yang terhubung ke server produksi (`https://sentra.pbltifnganjuk.com`). Pengujian berfokus pada kesesuaian alur antarmuka, validasi masukan pengguna, proses navigasi, serta keluaran sistem pada setiap fitur tanpa meninjau struktur kode internal.

### Tabel 3.1 Ringkasan Hasil Pengujian Black-Box Aplikasi Mobile SENTRA

| No | Modul yang Diuji | Kode Uji | Jumlah Skenario | Lulus | Gagal | Status |
| :-: | :--- | :---: | :-: | :-: | :-: | :-: |
| 1 | Splash Screen & Pelaporan Cepat Anonim (PPPA & PJSRK Tanpa Login) | `MOB-01` s/d `MOB-03` | 3 | 3 | 0 | **LULUS** |
| 2 | Autentikasi Manual, Google Sign-In, OTP Gmail & Reset Sandi | `MOB-04` s/d `MOB-09` | 6 | 6 | 0 | **LULUS** |
| 3 | Beranda, Pencarian Layanan, Profil & Keamanan Akun | `MOB-10` s/d `MOB-12` | 3 | 3 | 0 | **LULUS** |
| 4 | Layanan PPPA (Pengaduan 3 Tahap, Tracking, Riwayat, Statistik, Informasi, Chat) | `MOB-13` s/d `MOB-17` | 5 | 5 | 0 | **LULUS** |
| 5 | Layanan PJSRK (Rehabilitasi Sosial, Bencana Alam, Permasalahan Sosial, Riwayat, Tracking) | `MOB-18` s/d `MOB-21` | 4 | 4 | 0 | **LULUS** |
| 6 | Notifikasi Real-time (WIB), Ketahanan Jaringan, Validasi Negatif & Keamanan Sesi | `MOB-22` s/d `MOB-28` | 7 | 7 | 0 | **LULUS** |
| **Total** | **Seluruh Modul Mobile SENTRA** | **`MOB-01` s/d `MOB-28`** | **28** | **28** | **0** | **100% LULUS** |

Berdasarkan hasil pengujian pada Tabel 3.1, seluruh **28 skenario pengujian Black-Box** pada aplikasi mobile SENTRA memperoleh status **100% LULUS** dan seluruh fitur telah berjalan sesuai rancangan. Rincian lengkap langkah uji, hasil yang diharapkan, dan hasil aktual disajikan pada **Lampiran 2: Dokumen Pengujian Mobile SENTRA**.
