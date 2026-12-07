import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sentra/core/theme/app_colors.dart';
import 'package:sentra/core/theme/app_theme.dart';
import 'package:sentra/core/widgets/sentra_bottom_nav.dart';
import 'package:sentra/core/widgets/sentra_button.dart';
import 'package:sentra/core/widgets/sentra_card.dart';
import 'package:sentra/core/widgets/sentra_empty_state.dart';
import 'package:sentra/core/widgets/sentra_status_badge.dart';
import 'package:sentra/core/widgets/sentra_text_field.dart';
import 'package:sentra/features/auth/controllers/login_controller.dart';
import 'package:sentra/features/auth/controllers/user_provider.dart';
import 'package:sentra/features/auth/models/user_model.dart';
import 'package:sentra/features/auth/repositories/otp_password_repository.dart';
import 'package:sentra/features/auth/repositories/register_repository.dart';
import 'package:sentra/features/auth/views/forgot_password_email_screen.dart';
import 'package:sentra/features/auth/views/login_screen.dart';
import 'package:sentra/features/auth/views/verify_email_otp_screen.dart';
import 'package:sentra/features/auth/views/widgets/password_strength_indicator.dart';
import 'package:sentra/features/dashboard/views/beranda_screen.dart';
import 'package:sentra/features/dashboard/views/widgets/stepper_tracking_widget.dart';
import 'package:sentra/features/notification/controllers/notif_badge_provider.dart';
import 'package:sentra/features/notification/views/notification_screen.dart';
import 'package:sentra/features/pjsrk/views/laporan_sukses_screen.dart';
import 'package:sentra/features/pjsrk/views/widgets/pjsrk_tracking_card.dart';
import 'package:sentra/features/report/models/report_model.dart';
import 'package:sentra/features/report/repositories/report_repository.dart';
import 'package:sentra/features/report/views/pjsrk/widgets/pjsrk_quick_success_dialog.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: buildSentraTheme(),
    home: Scaffold(body: child),
  );
}

void main() {
  group('SentraButton', () {
    testWidgets('merender label dan memanggil onPressed saat aktif', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          SentraButton.primary(
            label: 'Kirim Laporan',
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Kirim Laporan'), findsOneWidget);
      await tester.tap(find.byType(ElevatedButton));
      expect(tapped, isTrue);
    });

    testWidgets('menonaktifkan ketukan dan menampilkan spinner saat isLoading', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          SentraButton.primary(
            label: 'Mengirim...',
            isLoading: true,
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(ElevatedButton));
      expect(tapped, isFalse);
    });

    testWidgets('menonaktifkan tombol saat onPressed null', (tester) async {
      await tester.pumpWidget(
        _wrap(const SentraButton.outlined(label: 'Nonaktif', onPressed: null)),
      );

      final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
      expect(button.onPressed, isNull);
    });
  });

  group('SentraBottomNav', () {
    testWidgets('merender 2 item default (Floating) dan memicu onTap', (
      tester,
    ) async {
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildSentraTheme(),
          home: Scaffold(
            extendBody: true,
            bottomNavigationBar: SentraBottomNav(
              currentIndex: selected,
              onTap: (i) => selected = i,
              floating: true,
            ),
          ),
        ),
      );

      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      expect(selected, 1);
    });
  });

  group('SentraStatusBadge', () {
    testWidgets('memetakan semua status utama dengan ikon dan teks', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              SentraStatusBadge(status: 'Terkirim'),
              SentraStatusBadge(status: 'Diterima'),
              SentraStatusBadge(status: 'Diproses'),
              SentraStatusBadge(status: 'Selesai'),
              SentraStatusBadge(status: 'Ditolak'),
            ],
          ),
        ),
      );

      expect(find.text('Terkirim'), findsOneWidget);
      expect(find.text('Diterima'), findsOneWidget);
      expect(find.text('Diproses'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
      expect(find.text('Ditolak'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });
  });

  group('SentraTextField, SentraCard & SentraEmptyState', () {
    testWidgets('SentraTextField menampilkan label, hint, dan toggle obscure', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Padding(
            padding: EdgeInsets.all(16),
            child: SentraTextField(
              label: 'Kata Sandi',
              hintText: 'Masukkan kata sandi',
              obscureText: true,
            ),
          ),
        ),
      );

      expect(find.text('Kata Sandi'), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump();
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    });

    testWidgets('SentraCard mendukung onTap dan SentraEmptyState merender aksi', (
      tester,
    ) async {
      var cardTapped = false;
      var retryTapped = false;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              SentraCard(
                onTap: () => cardTapped = true,
                child: const Text('Isi Kartu'),
              ),
              SentraEmptyState.error(onAction: () => retryTapped = true),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Isi Kartu'));
      expect(cardTapped, isTrue);

      await tester.tap(find.text('Coba Lagi'));
      expect(retryTapped, isTrue);
      expect(AppColors.primary, const Color(0xFF1F5C42));
    });
  });

  group('MiniStepperTracking', () {
    testWidgets('menampilkan tahap Dirujuk sebelum Selesai saat status dirujuk', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Padding(
            padding: EdgeInsets.all(16),
            child: MiniStepperTracking(status: 'dirujuk'),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Dikirim'), findsOneWidget);
      expect(find.text('Diterima'), findsOneWidget);
      expect(find.text('Diproses'), findsOneWidget);
      expect(find.text('Dirujuk'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
      // 3 langkah awal sudah selesai (check icon), Dirujuk aktif, Selesai belum selesai
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(3));
    });

    testWidgets('menampilkan tahap Selesai saat status selesai', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Padding(
            padding: EdgeInsets.all(16),
            child: MiniStepperTracking(status: 'selesai'),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Selesai'), findsOneWidget);
      expect(find.text('Dirujuk'), findsNothing);
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(3));
    });
  });

  group('LaporanSuksesScreen', () {
    testWidgets('merender tiket, badge layanan PJSRK, dan kedua tombol aksi', (
      tester,
    ) async {
      var lacakTapped = false;
      var berandaTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: buildSentraTheme(),
          home: LaporanSuksesScreen(
            nomorTiket: 'RKN20261123001',
            tanggalWaktu: DateTime(2026, 11, 23, 17, 30),
            judulLayanan: 'Rehabilitasi Sosial',
            pesanKonfirmasi: 'Petugas Dinsos akan memverifikasi laporan Anda.',
            onLacakLaporan: () => lacakTapped = true,
            onKembaliKeBeranda: () => berandaTapped = true,
          ),
        ),
      );

      expect(find.text('Laporan Terkirim'), findsOneWidget);
      expect(find.text('Rehabilitasi Sosial'), findsOneWidget);
      expect(find.text('RKN20261123001'), findsOneWidget);
      expect(find.text('23 Nov 2026 · 17:30 WIB'), findsOneWidget);
      expect(find.text('Lacak Laporan'), findsOneWidget);
      expect(find.text('Kembali ke Beranda'), findsOneWidget);

      await tester.ensureVisible(find.text('Lacak Laporan'));
      await tester.tap(find.text('Lacak Laporan'));
      expect(lacakTapped, isTrue);

      await tester.ensureVisible(find.text('Kembali ke Beranda'));
      await tester.tap(find.text('Kembali ke Beranda'));
      expect(berandaTapped, isTrue);
    });

    testWidgets('menyembunyikan tombol Lacak Laporan saat showLacakButton false', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildSentraTheme(),
          home: const LaporanSuksesScreen(
            nomorTiket: 'RKN20261123002',
            showLacakButton: false,
          ),
        ),
      );

      expect(find.text('Lacak Laporan'), findsNothing);
      expect(find.text('Kembali ke Beranda'), findsOneWidget);
    });
  });

  group('BerandaScreen notification badge', () {
    testWidgets('menampilkan badge angka merah saat unread > 0 dan sembunyi saat 0', (
      tester,
    ) async {
      final badgeProvider = NotificationBadgeProvider();
      addTearDown(badgeProvider.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => UserProvider()),
            ChangeNotifierProvider.value(value: badgeProvider),
          ],
          child: MaterialApp(
            theme: buildSentraTheme(),
            home: const BerandaScreen(),
          ),
        ),
      );

      expect(find.byKey(const Key('beranda_notif_badge')), findsNothing);

      badgeProvider.syncUnreadCount(5);
      await tester.pump();
      expect(find.byKey(const Key('beranda_notif_badge')), findsOneWidget);
      expect(find.text('5'), findsOneWidget);

      badgeProvider.syncUnreadCount(120);
      await tester.pump();
      expect(find.text('99+'), findsOneWidget);

      badgeProvider.syncUnreadCount(0);
      await tester.pump();
      expect(find.byKey(const Key('beranda_notif_badge')), findsNothing);
    });
  });

  group('LoginPage Google Sign-In & OTP Gmail', () {
    testWidgets(
      'merender tombol Masuk dengan Google, Lupa Kata Sandi, dan field Email pada tab Daftar',
      (tester) async {
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => UserProvider()),
              ChangeNotifierProvider(create: (_) => LoginController()),
            ],
            child: MaterialApp(
              theme: buildSentraTheme(),
              home: const LoginPage(),
            ),
          ),
        );
        await tester.pump();

        expect(find.byKey(const Key('login_identifier_field')), findsOneWidget);
        expect(find.text('Nomor Telepon atau Email'), findsOneWidget);
        expect(find.byKey(const Key('login_google_button')), findsOneWidget);
        expect(find.text('Masuk dengan Google'), findsOneWidget);
        expect(
          find.byKey(const Key('login_forgot_password_button')),
          findsOneWidget,
        );
        expect(find.text('Lupa Kata Sandi?'), findsOneWidget);

        await tester.tap(find.text('Daftar'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('register_google_prefill_button')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('register_email_field')), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          'SandiKuat123!',
        );
        await tester.pump();
        expect(find.byKey(const Key('password_strength_label')), findsOneWidget);
        expect(find.text('Syarat terpenuhi'), findsOneWidget);
      },
    );
  });

  group('VerifyEmailOtpScreen & PasswordStrengthIndicator', () {
    testWidgets('memverifikasi OTP pendaftaran 6 digit dan mengembalikan UserModel', (
      tester,
    ) async {
      final fakeRegisterRepo = _FakeRegisterRepository();
      UserModel? verifiedUser;

      await tester.pumpWidget(
        MaterialApp(
          theme: buildSentraTheme(),
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      verifiedUser = await Navigator.of(context).push<UserModel>(
                        MaterialPageRoute(
                          builder:
                              (_) => VerifyEmailOtpScreen(
                                email: 'warga@gmail.com',
                                repository: fakeRegisterRepo,
                              ),
                        ),
                      );
                    },
                    child: const Text('Buka Verifikasi Email'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Buka Verifikasi Email'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      const digits = ['6', '5', '4', '3', '2', '1'];
      for (var i = 0; i < 6; i++) {
        await tester.enterText(
          find.byKey(Key('verify_otp_digit_$i')),
          digits[i],
        );
      }

      await tester.ensureVisible(find.text('Verifikasi & Aktifkan Akun'));
      await tester.tap(find.text('Verifikasi & Aktifkan Akun'));
      await tester.pumpAndSettle();

      expect(fakeRegisterRepo.verifiedEmail, 'warga@gmail.com');
      expect(fakeRegisterRepo.verifiedOtp, '654321');
      expect(verifiedUser?.email, 'warga@gmail.com');
      expect(
        PasswordStrengthIndicator.meetsMinimumPolicy('Sandi123'),
        isTrue,
      );
      expect(
        PasswordStrengthIndicator.meetsMinimumPolicy('hanyaabc'),
        isFalse,
      );
    });
  });

  group('ForgotPasswordEmailScreen', () {
    testWidgets('menjalankan alur 3 langkah Email -> OTP -> Kata Sandi Baru', (
      tester,
    ) async {
      final fakeRepo = _FakeOtpPasswordRepository();
      bool? poppedResult;

      await tester.pumpWidget(
        MaterialApp(
          theme: buildSentraTheme(),
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      poppedResult = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder:
                              (_) => ForgotPasswordEmailScreen(
                                repository: fakeRepo,
                              ),
                        ),
                      );
                    },
                    child: const Text('Buka Lupa Sandi'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Buka Lupa Sandi'));
      await tester.pumpAndSettle();

      // Langkah 1: Input email & kirim OTP
      await tester.enterText(
        find.byKey(const Key('forgot_email_field')),
        'pelapor@gmail.com',
      );
      await tester.ensureVisible(find.text('Kirim Kode OTP'));
      await tester.tap(find.text('Kirim Kode OTP'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakeRepo.sentEmail, 'pelapor@gmail.com');
      expect(find.text('Masukkan Kode OTP'), findsOneWidget);

      // Langkah 2: Input 6 digit OTP & verifikasi
      const digits = ['1', '2', '3', '4', '5', '6'];
      for (var i = 0; i < 6; i++) {
        await tester.enterText(find.byKey(Key('otp_digit_$i')), digits[i]);
      }
      await tester.ensureVisible(find.text('Verifikasi OTP'));
      await tester.tap(find.text('Verifikasi OTP'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakeRepo.verifiedOtp, '123456');
      expect(find.text('Buat Kata Sandi Baru'), findsOneWidget);

      // Langkah 3: Input kata sandi baru & simpan
      await tester.enterText(
        find.byKey(const Key('new_password_field')),
        'SandiBaru123!',
      );
      await tester.enterText(
        find.byKey(const Key('confirm_password_field')),
        'SandiBaru123!',
      );
      await tester.ensureVisible(find.text('Simpan Kata Sandi Baru'));
      await tester.tap(find.text('Simpan Kata Sandi Baru'));
      await tester.pumpAndSettle();

      expect(fakeRepo.resetTokenUsed, 'token-reset-123');
      expect(fakeRepo.newPassword, 'SandiBaru123!');
      expect(poppedResult, isTrue);
    });
  });

  group('PjsrkTrackingCard', () {
    testWidgets(
      'menampilkan status, jenis layanan, judul, dan tombol Lihat Detail bagi pemilik tiket',
      (tester) async {
        String? capturedCode;

        await tester.pumpWidget(
          _wrap(
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: PjsrkTrackingCard(
                onTrack: (kode) async {
                  capturedCode = kode;
                  return TrackingReportResult(
                    idLaporan: kode,
                    status: 'diproses',
                    judul: 'Banjir - Kecamatan Kertosono',
                    layananPjsrk: 'pengaduan_bencana',
                    layananLabel: 'Pengaduan Bencana',
                    updatedAt: '2026-11-27T07:00:00Z',
                    isOwner: true,
                    laporan: LaporanModel(
                      id: kode,
                      kategori: 'unset',
                      deskripsi: 'Banjir - Kecamatan Kertosono',
                      status: 'diproses',
                      createdAt: DateTime(2026, 11, 27, 7, 0),
                      layanan: 'pengaduan_bencana',
                      lokasi: 'Kecamatan Kertosono',
                    ),
                  );
                },
              ),
            ),
          ),
        );

        await tester.enterText(
          find.byKey(const Key('pjsrk_tracking_input')),
          'rkn20261127001',
        );
        await tester.tap(find.byKey(const Key('pjsrk_tracking_submit_button')));
        await tester.pumpAndSettle();

        expect(capturedCode, 'RKN20261127001');
        expect(find.byKey(const Key('pjsrk_tracking_result_card')), findsOneWidget);
        expect(find.text('Pengaduan Bencana'), findsOneWidget);
        expect(find.text('Banjir - Kecamatan Kertosono'), findsOneWidget);
        expect(find.byKey(const Key('pjsrk_tracking_detail_button')), findsOneWidget);
      },
    );
  });

  _registerNotificationDateTests();
}

class _FakeOtpPasswordRepository extends OtpPasswordRepository {
  String? sentEmail;
  String? verifiedOtp;
  String? resetTokenUsed;
  String? newPassword;

  @override
  Future<OtpSendResult> sendOtp(String email) async {
    sentEmail = email;
    return const OtpSendResult(
      message: 'Kode OTP dikirim.',
      expiresInSeconds: 300,
    );
  }

  @override
  Future<String> verifyOtp({
    required String email,
    required String otp,
  }) async {
    verifiedOtp = otp;
    return 'token-reset-123';
  }

  @override
  Future<String> resetPassword({
    required String email,
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    resetTokenUsed = resetToken;
    newPassword = password;
    return 'Kata sandi berhasil diperbarui.';
  }
}

class _FakeRegisterRepository extends RegisterRepository {
  String? verifiedEmail;
  String? verifiedOtp;

  @override
  Future<UserModel> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    verifiedEmail = email;
    verifiedOtp = otp;
    return UserModel(
      id: 99,
      notelp: '081234567890',
      nama: 'Warga Terverifikasi',
      email: email,
      role: 'user',
      alamat: 'Nganjuk',
      jeniskelamin: 'Pria',
    );
  }
}

void _registerNotificationDateTests() {
  group('NotificationPage.formatRelativeDate', () {
    test('mengonversi timestamp UTC tanpa Z dari server ke waktu lokal', () {
      final now = DateTime(2026, 12, 5, 19, 39, 10);
      final utcNow = now.toUtc();
      String two(int n) => n.toString().padLeft(2, '0');
      final serverMysqlUtc =
          '${utcNow.year}-${two(utcNow.month)}-${two(utcNow.day)} '
          '${two(utcNow.hour)}:${two(utcNow.minute)}:${two(utcNow.second)}';

      expect(
        NotificationPage.formatRelativeDate(serverMysqlUtc, now: now),
        'Baru saja',
      );
    });

    test('menghitung selisih jam dengan benar untuk ISO-8601 UTC berakhiran Z', () {
      final now = DateTime(2026, 12, 5, 19, 39, 10);
      final twoHoursAgoUtc = now.subtract(const Duration(hours: 2)).toUtc();

      expect(
        NotificationPage.formatRelativeDate(
          twoHoursAgoUtc.toIso8601String(),
          now: now,
        ),
        '2 jam lalu',
      );
    });

    test('safeguard fallback ketika server mengirim timestamp lokal tanpa offset', () {
      final now = DateTime(2026, 12, 5, 19, 39, 10);
      String two(int n) => n.toString().padLeft(2, '0');
      final localNaive =
          '${now.year}-${two(now.month)}-${two(now.day)} '
          '${two(now.hour)}:${two(now.minute)}:${two(now.second)}';

      expect(
        NotificationPage.formatRelativeDate(localNaive, now: now),
        'Baru saja',
      );
    });
  });

  group('PjsrkQuickSuccessDialog', () {
    testWidgets('merender judul, badge ID Laporan, dan tombol Salin ID & Selesai', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildSentraTheme(),
          home: Scaffold(
            body: PjsrkQuickSuccessDialog(
              reportId: 'RKN999',
              onFinish: () {},
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Laporan Terkirim'), findsOneWidget);
      expect(find.text('ID Laporan: RKN999'), findsOneWidget);
      expect(find.text('Salin ID & Selesai'), findsOneWidget);
    });
  });
}
