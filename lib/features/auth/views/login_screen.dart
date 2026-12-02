import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sentra/core/network/api_client.dart';
import 'package:sentra/core/theme/app_colors.dart';
import 'package:sentra/core/theme/app_spacing.dart';
import 'package:sentra/core/theme/app_typography.dart';
import 'package:sentra/core/utils/address_field.dart';
import 'package:sentra/core/widgets/sentra_button.dart';
import 'package:sentra/core/widgets/sentra_curved_header.dart';
import 'package:sentra/core/widgets/sentra_gradient_icon.dart';
import 'package:sentra/core/widgets/sentra_snackbar.dart';
import 'package:sentra/core/widgets/sentra_text_field.dart';
import 'package:sentra/features/auth/controllers/login_controller.dart';
import 'package:sentra/features/auth/controllers/register_controller.dart';
import 'package:sentra/features/auth/controllers/user_provider.dart';
import 'package:sentra/features/auth/models/user_model.dart';
import 'package:sentra/features/auth/repositories/login_repository.dart';
import 'package:sentra/features/auth/services/auth_session.dart';
import 'package:sentra/features/auth/services/google_auth_service.dart';
import 'package:sentra/features/auth/views/forgot_password_email_screen.dart';
import 'package:sentra/features/auth/views/ganti_nomor_screen.dart';
import 'package:sentra/features/auth/views/verify_email_otp_screen.dart';
import 'package:sentra/features/auth/views/widgets/google_logo_icon.dart';
import 'package:sentra/features/auth/views/widgets/password_strength_indicator.dart';
import 'package:sentra/features/dashboard/views/home_screen.dart';
import 'package:sentra/features/notification/repositories/notif_repository.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final RegisterController repository = RegisterController();
  final GoogleAuthService _googleAuthService = GoogleAuthService();
  int selectedIndex = 0;
  bool isLoading = false;
  bool isGoogleLoading = false;
  bool isRegistering = false;
  String? selectedValue;
  String? selectedGender;
  bool _genderSubmittedError = false;
  GooglePrefillData? _googlePrefill;

  // Masuk controllers
  final TextEditingController nomorController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Daftar controllers
  final TextEditingController regisnomor = TextEditingController();
  final TextEditingController regisemail = TextEditingController();
  final TextEditingController regispassword = TextEditingController();
  final TextEditingController regispasswordkonfirm = TextEditingController();
  final TextEditingController regisnama = TextEditingController();
  final TextEditingController regisanswer = TextEditingController();
  final TextEditingController regisalamat = TextEditingController();

  final GlobalKey<FormState> _signInFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _signUpFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    nomorController.dispose();
    passwordController.dispose();
    regisnomor.dispose();
    regisemail.dispose();
    regispassword.dispose();
    regispasswordkonfirm.dispose();
    regisnama.dispose();
    regisanswer.dispose();
    regisalamat.dispose();
    super.dispose();
  }

  Future<void> _completeAuthenticatedSession(
    UserModel activeUser, {
    String? customWelcomeMessage,
  }) async {
    Provider.of<UserProvider>(context, listen: false).setUser(activeUser);

    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await NotificationRepository().updateFCMToken(activeUser.id, fcmToken);
      }
    } catch (_) {}

    await AuthSession.persist(activeUser);
    if (!mounted) return;

    SentraSnackbar.show(
      customWelcomeMessage ??
          'Berhasil masuk. Selamat datang, ${activeUser.nama}.',
      context: context,
      type: SentraSnackbarType.success,
    );
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen(initialIndex: 0)),
      (route) => false,
    );
  }

  Future<void> _handleSignIn() async {
    if (!(_signInFormKey.currentState?.validate() ?? false)) return;

    setState(() => isLoading = true);

    final loginController = Provider.of<LoginController>(
      context,
      listen: false,
    );
    final bool success = await loginController.login(
      LoginRepository.normalizeIdentifier(nomorController.text),
      passwordController.text,
    );

    if (!mounted) return;
    setState(() => isLoading = false);

    if (!success) {
      if (loginController.errorCode == 'EMAIL_NOT_VERIFIED' &&
          loginController.unverifiedEmail != null &&
          loginController.unverifiedEmail!.isNotEmpty) {
        SentraSnackbar.show(
          loginController.errorMessage ??
              'Email Anda belum diverifikasi. Silakan masukkan kode OTP.',
          context: context,
          type: SentraSnackbarType.warning,
        );
        final verifiedUser = await Navigator.push<UserModel>(
          context,
          MaterialPageRoute(
            builder:
                (_) => VerifyEmailOtpScreen(
                  email: loginController.unverifiedEmail!,
                  autoSendOnOpen: false,
                ),
          ),
        );
        if (!mounted || verifiedUser == null) return;
        await _completeAuthenticatedSession(verifiedUser);
        return;
      }

      SentraSnackbar.show(
        loginController.errorMessage ??
            'Gagal masuk. Periksa nomor telepon/email dan kata sandi Anda.',
        context: context,
        type: SentraSnackbarType.error,
      );
      return;
    }

    await _completeAuthenticatedSession(loginController.user!);
  }

  Future<void> _showUnregisteredGoogleDialog(GooglePrefillData prefill) async {
    final bool? proceedRegister = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_add_alt_1_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Akun Google Belum Terdaftar',
                  style: AppTypography.title,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Email ${prefill.email} belum terdaftar di SENTRA. Silakan lengkapi pendaftaran terlebih dahulu agar akun Anda aktif.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                SentraButton.primary(
                  label: 'Lanjut Daftar Sekarang',
                  gradient: AppColors.headerCurvedGradient,
                  onPressed: () => Navigator.pop(ctx, true),
                ),
                const SizedBox(height: AppSpacing.sm),
                SentraButton.outlined(
                  label: 'Batal',
                  onPressed: () => Navigator.pop(ctx, false),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (proceedRegister == true && mounted) {
      _applyGooglePrefillToRegister(prefill);
    }
  }

  void _applyGooglePrefillToRegister(GooglePrefillData prefill) {
    setState(() {
      _googlePrefill = prefill;
      regisnama.text = prefill.nama;
      regisemail.text = prefill.email;
      selectedIndex = 1;
    });
    SentraSnackbar.show(
      'Data Google terverifikasi. Lengkapi data lainnya lalu tekan Daftar.',
      context: context,
      type: SentraSnackbarType.success,
    );
  }

  Future<void> _handleGoogleSignIn({bool fromRegisterTab = false}) async {
    if (isGoogleLoading || isLoading || isRegistering) return;
    setState(() => isGoogleLoading = true);

    try {
      final tokens = await _googleAuthService.signIn();
      if (!mounted) return;
      if (tokens == null) {
        setState(() => isGoogleLoading = false);
        return;
      }
      if (!tokens.isValid) {
        setState(() => isGoogleLoading = false);
        SentraSnackbar.show(
          'Token Google tidak diterima. Silakan coba lagi.',
          context: context,
          type: SentraSnackbarType.error,
        );
        return;
      }

      final loginController = Provider.of<LoginController>(
        context,
        listen: false,
      );
      final bool success = await loginController.loginWithGoogle(
        accessToken: tokens.accessToken,
        idToken: tokens.idToken,
      );

      if (!mounted) return;
      setState(() => isGoogleLoading = false);

      if (!success || loginController.user == null) {
        if (loginController.errorCode == 'ACCOUNT_NOT_REGISTERED' &&
            loginController.googlePrefill != null) {
          await _googleAuthService.signOut();
          if (!mounted) return;
          final prefill = loginController.googlePrefill!;
          if (fromRegisterTab) {
            _applyGooglePrefillToRegister(prefill);
          } else {
            await _showUnregisteredGoogleDialog(prefill);
          }
          return;
        }

        SentraSnackbar.show(
          loginController.errorMessage ?? 'Login Google gagal. Silakan coba lagi.',
          context: context,
          type: SentraSnackbarType.error,
        );
        return;
      }

      final UserModel activeUser = loginController.user!;
      final String welcomeMsg =
          (activeUser.notelp == null || activeUser.notelp!.isEmpty)
              ? 'Berhasil masuk sebagai ${activeUser.nama}. Anda dapat melengkapi nomor telepon di menu Profil.'
              : 'Berhasil masuk. Selamat datang, ${activeUser.nama}.';
      await _completeAuthenticatedSession(
        activeUser,
        customWelcomeMessage: welcomeMsg,
      );
    } on GoogleAuthConfigException catch (e) {
      if (!mounted) return;
      setState(() => isGoogleLoading = false);
      SentraSnackbar.show(
        e.message,
        context: context,
        type: SentraSnackbarType.warning,
      );
    } catch (e) {
      debugPrint('Google Sign-In error: $e');
      if (!mounted) return;
      setState(() => isGoogleLoading = false);

      final err = e.toString();
      if (err.contains('popup_closed') ||
          err.contains('sign_in_canceled') ||
          err.contains('ApiException: 12501')) {
        return;
      }

      String message =
          'Gagal terhubung ke layanan Google. Periksa koneksi dan konfigurasi OAuth.';
      final apiCodeMatch = RegExp(r'ApiException:\s*(\d+)').firstMatch(err);
      final apiCode = apiCodeMatch?.group(1);

      if (err.contains('people.googleapis.com') ||
          err.contains('People API')) {
        message =
            'Google People API belum diaktifkan di Google Cloud Console project SENTRA.';
      } else if (err.contains('access_denied')) {
        message =
            'Akses ditolak. Pastikan email Gmail Anda sudah ditambahkan di Test users Google Cloud.';
      } else if (apiCode == '10') {
        message =
            'Konfigurasi OAuth Android tidak cocok (Error 10). Pastikan Package Name & SHA-1 APK sudah terdaftar di Google Cloud Console.';
      } else if (apiCode == '12500') {
        message =
            'Login Google ditolak oleh konfigurasi OAuth (Error 12500). Periksa OAuth Consent Screen & SHA-1 project Google Cloud.';
      } else if (apiCode == '7' || err.contains('network_error')) {
        message =
            'Koneksi ke Google Play Services gagal (Error 7). Periksa koneksi internet perangkat Anda.';
      } else if (apiCode != null) {
        message =
            'Login Google gagal (Error $apiCode). Periksa konfigurasi OAuth Android & koneksi internet.';
      } else if (kDebugMode) {
        final shortErr = err.length > 140 ? '${err.substring(0, 140)}...' : err;
        message = 'Gagal login Google: $shortErr';
      }

      SentraSnackbar.show(
        message,
        context: context,
        type: SentraSnackbarType.error,
      );
    }
  }

  Future<void> _handleSignUp() async {
    final formValid = _signUpFormKey.currentState?.validate() ?? false;
    if (selectedGender == null) {
      setState(() => _genderSubmittedError = true);
    }
    if (!formValid || selectedGender == null) return;

    final bool isGoogleRegister = _googlePrefill != null;
    if (!isGoogleRegister && regispassword.text != regispasswordkonfirm.text) {
      SentraSnackbar.show(
        'Konfirmasi kata sandi tidak cocok.',
        context: context,
        type: SentraSnackbarType.error,
      );
      return;
    }

    final phone = regisnomor.text.trim();
    if (isRegistering) return;
    setState(() => isRegistering = true);

    final result = await repository.register(
      phone,
      regisnama.text.trim(),
      isGoogleRegister ? null : regispassword.text,
      selectedValue ?? '',
      regisanswer.text.trim(),
      selectedGender ?? 'Pria',
      regisalamat.text.trim(),
      email: regisemail.text.trim(),
      googleRegisterToken: _googlePrefill?.googleRegisterToken,
    );

    if (!mounted) return;
    setState(() => isRegistering = false);

    if (!result.success) {
      SentraSnackbar.show(
        result.message,
        context: context,
        type: SentraSnackbarType.error,
      );
      return;
    }

    // Pendaftaran via pra-isi Google langsung terverifikasi & menerbitkan token Sanctum.
    if (result.user != null) {
      setState(() => _googlePrefill = null);
      await _completeAuthenticatedSession(
        result.user!,
        customWelcomeMessage: result.message,
      );
      return;
    }

    // Pendaftaran manual dengan Gmail: arahkan ke layar verifikasi OTP 6 digit.
    if (result.requiresEmailVerification &&
        result.email != null &&
        result.email!.isNotEmpty) {
      SentraSnackbar.show(
        result.message,
        context: context,
        type: SentraSnackbarType.success,
      );
      final verifiedUser = await Navigator.push<UserModel>(
        context,
        MaterialPageRoute(
          builder:
              (_) => VerifyEmailOtpScreen(
                email: result.email!,
                initialExpiresInSeconds: result.expiresInSeconds,
              ),
        ),
      );
      if (!mounted) return;
      if (verifiedUser != null) {
        await _completeAuthenticatedSession(verifiedUser);
        return;
      }
      nomorController.text = result.email!;
      setState(() => selectedIndex = 0);
      return;
    }

    SentraSnackbar.show(
      result.message,
      context: context,
      type: SentraSnackbarType.success,
    );
    nomorController.text = phone;
    setState(() => selectedIndex = 0);
  }

  Future<void> _showServerUrlDialog() async {
    final controller = TextEditingController(text: ApiClient.apiOrigin);
    String? errorText;

    final result = await showDialog<String?>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              title: const Text(
                'Pengaturan URL Server',
                style: AppTypography.title,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ubah alamat server API SENTRA tanpa perlu build ulang APK (contoh: https://sentra.abiyyuza.my.id atau link trycloudflare.com).',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: 'URL Server',
                      hintText: 'https://sentra.abiyyuza.my.id',
                      errorText: errorText,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Bawaan build: ${ApiClient.defaultApiOrigin}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              actions: [
                if (ApiClient.hasRuntimeOrigin)
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, '__RESET__'),
                    child: const Text('Reset Bawaan'),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, null),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final normalized = ApiClient.normalizeOriginInput(
                      controller.text,
                    );
                    if (normalized == null) {
                      setDialogState(() {
                        errorText = 'Masukkan URL http:// atau https:// yang valid';
                      });
                      return;
                    }
                    Navigator.pop(ctx, normalized);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
    if (result == null || !mounted) return;

    if (result == '__RESET__') {
      await ApiClient.setRuntimeOrigin(null);
      if (!mounted) return;
      SentraSnackbar.show(
        'URL server dikembalikan ke bawaan: ${ApiClient.apiOrigin}',
        context: context,
        type: SentraSnackbarType.success,
      );
      return;
    }

    await ApiClient.setRuntimeOrigin(result);
    if (!mounted) return;
    SentraSnackbar.show(
      'URL server diperbarui ke: ${ApiClient.apiOrigin}',
      context: context,
      type: SentraSnackbarType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        // Curved Header Gradient Splash Screen (#52AE77 -> #5270AD) melengkung ke bawah
                        SentraCurvedHeader(
                          curveHeight: 34,
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.authHorizontal,
                            topInset + 20,
                            AppSpacing.authHorizontal,
                            54,
                          ),
                          child: Column(
                            children: [
                              GestureDetector(
                                onLongPress: () {
                                  HapticFeedback.mediumImpact();
                                  _showServerUrlDialog();
                                },
                                child: Image.asset(
                                  'assets/logo/Image.png',
                                  width: 82,
                                  height: 62,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                selectedIndex == 0
                                    ? 'Masuk ke SENTRA'
                                    : 'Buat Akun Baru',
                                textAlign: TextAlign.center,
                                style: AppTypography.title.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                selectedIndex == 0
                                    ? 'Gunakan nomor telepon, email, atau akun Google Anda'
                                    : 'Lengkapi data diri untuk mulai melapor dan berkonsultasi',
                                textAlign: TextAlign.center,
                                style: AppTypography.caption.copyWith(
                                  color: Colors.white.withValues(alpha: 0.92),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Bagian bawah putih bersih
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppSpacing.maxContentWidth,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.authHorizontal,
                                AppSpacing.lg,
                                AppSpacing.authHorizontal,
                                AppSpacing.xl,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildSegmentedTabs(),
                                  const SizedBox(height: AppSpacing.xxl),
                                  selectedIndex == 0
                                      ? _buildSignInForm()
                                      : _buildSignUpForm(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Footer identitas di bagian paling bawah layar
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.authHorizontal,
                          AppSpacing.lg,
                          AppSpacing.authHorizontal,
                          AppSpacing.xl,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/image/beranda/logo_nganjuk.png',
                              height: 26,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                'Layanan Dinsos & PPA Kabupaten Nganjuk',
                                textAlign: TextAlign.center,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSegmentedTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _buildSegmentItem(index: 0, label: 'Masuk'),
          _buildSegmentItem(index: 1, label: 'Daftar'),
        ],
      ),
    );
  }

  Widget _buildSegmentItem({required int index, required String label}) {
    final isSelected = selectedIndex == index;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm + 2),
          hoverColor: AppColors.splashGradientStart.withValues(alpha: 0.10),
          splashColor: AppColors.splashGradientEnd.withValues(alpha: 0.16),
          onTap: () {
            if (!isSelected) {
              HapticFeedback.lightImpact();
              setState(() => selectedIndex = index);
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm + 2),
              border:
                  isSelected
                      ? Border.all(color: AppColors.border)
                      : Border.all(color: Colors.transparent),
            ),
            child:
                isSelected
                    ? SentraGradientText(label, style: AppTypography.bodyStrong)
                    : Text(
                      label,
                      style: AppTypography.bodyStrong.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignInForm() {
    return Form(
      key: _signInFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SentraTextField(
            key: const Key('login_identifier_field'),
            label: 'Nomor Telepon atau Email',
            hintText: 'Contoh: 081234567890 atau nama@gmail.com',
            controller: nomorController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.person_outline_rounded,
            useGradientIcon: true,
            validator: (value) {
              final raw = value?.trim() ?? '';
              if (raw.isEmpty) {
                return 'Nomor telepon atau email tidak boleh kosong';
              }
              final normalized = LoginRepository.normalizeIdentifier(raw);
              final isPhone = RegExp(r'^0[0-9]{9,12}$').hasMatch(normalized);
              final isEmail = RegExp(
                r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,6}$',
              ).hasMatch(normalized);
              if (!isPhone && !isEmail) {
                return 'Masukkan nomor HP (08... / +628..., 10–13 digit) atau format email yang valid';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          SentraTextField(
            label: 'Kata Sandi',
            hintText: 'Masukkan kata sandi Anda',
            obscureText: true,
            controller: passwordController,
            prefixIcon: Icons.lock_outline_rounded,
            useGradientIcon: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Kata sandi tidak boleh kosong';
              }
              if (value.length < 8) {
                return 'Kata sandi minimal 8 karakter';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const GantiNomorScreen(),
                    ),
                  );
                },
                child: Text(
                  'Ganti Nomor?',
                  style: AppTypography.bodyStrong.copyWith(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              TextButton(
                key: const Key('login_forgot_password_button'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ForgotPasswordEmailScreen(),
                    ),
                  );
                },
                child: Text(
                  'Lupa Kata Sandi?',
                  style: AppTypography.bodyStrong.copyWith(
                    fontSize: 13,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SentraButton.primary(
            label: 'Masuk',
            isLoading: isLoading,
            gradient: AppColors.headerCurvedGradient,
            onPressed: _handleSignIn,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              const Expanded(child: Divider(color: AppColors.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  'atau',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const Expanded(child: Divider(color: AppColors.border)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          GoogleAuthButton(
            key: const Key('login_google_button'),
            label: 'Masuk dengan Google',
            isLoading: isGoogleLoading,
            onPressed: isLoading ? null : _handleGoogleSignIn,
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpForm() {
    final bool hasGooglePrefill = _googlePrefill != null;

    return Form(
      key: _signUpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasGooglePrefill)
            Container(
              key: const Key('register_google_prefill_banner'),
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Email Google Terverifikasi',
                          style: AppTypography.label.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _googlePrefill!.email,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tanpa perlu kata sandi sekarang — dapat diatur kapan saja di Profil.',
                          style: AppTypography.caption.copyWith(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _googlePrefill = null;
                        regisemail.clear();
                      });
                    },
                    child: const Text('Ganti'),
                  ),
                ],
              ),
            )
          else ...[
            GoogleAuthButton(
              key: const Key('register_google_prefill_button'),
              label: 'Daftar dengan Google',
              isLoading: isGoogleLoading,
              onPressed:
                  isRegistering
                      ? null
                      : () => _handleGoogleSignIn(fromRegisterTab: true),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const Expanded(child: Divider(color: AppColors.border)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Text(
                    'atau lengkapi manual',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const Expanded(child: Divider(color: AppColors.border)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          SentraTextField(
            label: 'Nama Lengkap',
            hintText: 'Masukkan nama lengkap Anda',
            controller: regisnama,
            keyboardType: TextInputType.name,
            prefixIcon: Icons.person_outline_rounded,
            useGradientIcon: true,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Nama lengkap tidak boleh kosong';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          SentraTextField(
            key: const Key('register_email_field'),
            label: 'Email (Gmail)',
            hintText: 'Contoh: nama@gmail.com',
            controller: regisemail,
            readOnly: hasGooglePrefill,
            helperText:
                hasGooglePrefill
                    ? 'Email sudah diverifikasi oleh Google.'
                    : 'Kode OTP aktivasi akan dikirim ke email ini.',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
            useGradientIcon: true,
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty) {
                return 'Email tidak boleh kosong';
              }
              if (!RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,6}$')
                  .hasMatch(email)) {
                return 'Format email tidak valid';
              }
              return null;
            },
          ),
          if (!hasGooglePrefill) ...[
            const SizedBox(height: AppSpacing.lg),
            SentraTextField(
              key: const Key('register_password_field'),
              label: 'Kata Sandi',
              hintText: 'Min. 8 karakter (huruf & angka)',
              controller: regispassword,
              obscureText: true,
              prefixIcon: Icons.lock_outline_rounded,
              useGradientIcon: true,
              onChanged: (_) => setState(() {}),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Kata sandi tidak boleh kosong';
                }
                if (!PasswordStrengthIndicator.meetsMinimumPolicy(value)) {
                  return 'Kata sandi minimal 8 karakter dengan kombinasi huruf dan angka';
                }
                return null;
              },
            ),
            PasswordStrengthIndicator(password: regispassword.text),
            const SizedBox(height: AppSpacing.lg),
            SentraTextField(
              label: 'Konfirmasi Kata Sandi',
              hintText: 'Ulangi kata sandi Anda',
              controller: regispasswordkonfirm,
              obscureText: true,
              prefixIcon: Icons.lock_outline_rounded,
              useGradientIcon: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Konfirmasi kata sandi tidak boleh kosong';
                }
                if (value != regispassword.text) {
                  return 'Kata sandi tidak cocok';
                }
                return null;
              },
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          SentraTextField(
            label: 'Nomor Telepon',
            hintText: 'Contoh: 081234567890',
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            controller: regisnomor,
            prefixIcon: Icons.phone_outlined,
            useGradientIcon: true,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Nomor telepon tidak boleh kosong';
              }
              if (!RegExp(r'^0[0-9]{9,12}$').hasMatch(value.trim())) {
                return 'Nomor harus 10–13 digit dan diawali angka 0';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),

          // Pertanyaan Keamanan
          const Text(
            'Pertanyaan Keamanan',
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          DropdownButtonFormField<String>(
            dropdownColor: AppColors.surface,
            decoration: const InputDecoration(
              hintText: 'Pilih pertanyaan keamanan',
            ),
            initialValue: selectedValue,
            items:
                const [
                  'Apa Warna Favorit anda ?',
                  'Apa Hewan Favorit anda ?',
                  'Dimana anda Lahir ?',
                ].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value, style: AppTypography.body),
                  );
                }).toList(),
            onChanged: (String? newValue) {
              setState(() => selectedValue = newValue);
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Pertanyaan keamanan harus dipilih';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          SentraTextField(
            label: 'Jawaban Pertanyaan Keamanan',
            hintText: 'Masukkan jawaban Anda',
            keyboardType: TextInputType.text,
            controller: regisanswer,
            prefixIcon: Icons.shield_outlined,
            useGradientIcon: true,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Jawaban tidak boleh kosong';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),

          // Jenis Kelamin
          const Text(
            'Jenis Kelamin',
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              _buildGenderChip('Pria', Icons.male_rounded),
              const SizedBox(width: AppSpacing.md),
              _buildGenderChip('Wanita', Icons.female_rounded),
            ],
          ),
          if (_genderSubmittedError && selectedGender == null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Jenis kelamin harus dipilih',
              style: AppTypography.caption.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),

          AddressAutocompleteCustom(
            label: 'Alamat Lengkap',
            hintText: 'Masukkan alamat lengkap Anda',
            controller: regisalamat,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Alamat tidak boleh kosong';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.xxl),
          SentraButton.primary(
            label: isRegistering ? 'Memproses...' : 'Daftar',
            isLoading: isRegistering,
            gradient: AppColors.headerCurvedGradient,
            onPressed: _handleSignUp,
          ),
        ],
      ),
    );
  }

  Widget _buildGenderChip(String value, IconData icon) {
    final isSelected = selectedGender == value;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        hoverColor: AppColors.splashGradientStart.withValues(alpha: 0.10),
        splashColor: AppColors.splashGradientEnd.withValues(alpha: 0.16),
        onTap: () {
          HapticFeedback.lightImpact();
          setState(() {
            selectedGender = value;
            _genderSubmittedError = false;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: AppSpacing.minTouchTarget,
          decoration: BoxDecoration(
            gradient:
                isSelected
                    ? LinearGradient(
                      colors: [
                        AppColors.splashGradientStart.withValues(alpha: 0.16),
                        AppColors.splashGradientEnd.withValues(alpha: 0.16),
                      ],
                    )
                    : null,
            color: isSelected ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color:
                  isSelected
                      ? AppColors.splashGradientStart
                      : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SentraGradientIcon(icon, size: 18),
              const SizedBox(width: AppSpacing.xs),
              isSelected
                  ? SentraGradientText(value, style: AppTypography.bodyStrong)
                  : Text(
                    value,
                    style: AppTypography.bodyStrong.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
