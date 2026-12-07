import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sentra/core/network/api_exception.dart';
import 'package:sentra/core/theme/app_colors.dart';
import 'package:sentra/core/theme/app_spacing.dart';
import 'package:sentra/core/theme/app_typography.dart';
import 'package:sentra/core/widgets/sentra_button.dart';
import 'package:sentra/core/widgets/sentra_card.dart';
import 'package:sentra/core/widgets/sentra_curved_header.dart';
import 'package:sentra/core/widgets/sentra_snackbar.dart';
import 'package:sentra/core/widgets/sentra_text_field.dart';
import 'package:sentra/features/auth/repositories/otp_password_repository.dart';
import 'package:sentra/features/auth/views/widgets/password_strength_indicator.dart';

/// Halaman Lupa Kata Sandi 3 langkah menggunakan kode OTP 6 digit ke email Gmail.
class ForgotPasswordEmailScreen extends StatefulWidget {
  final OtpPasswordRepository? repository;
  final String? initialEmail;

  const ForgotPasswordEmailScreen({
    super.key,
    this.repository,
    this.initialEmail,
  });

  @override
  State<ForgotPasswordEmailScreen> createState() =>
      _ForgotPasswordEmailScreenState();
}

class _ForgotPasswordEmailScreenState extends State<ForgotPasswordEmailScreen> {
  late final OtpPasswordRepository _repo =
      widget.repository ?? OtpPasswordRepository();

  int _step = 0; // 0 = Email, 1 = Verifikasi OTP, 2 = Kata Sandi Baru
  bool _isLoading = false;

  final GlobalKey<FormState> _emailFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _passwordFormKey = GlobalKey<FormState>();

  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail ?? '',
  );
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  String _verifiedEmail = '';
  String _resetToken = '';
  Timer? _countdownTimer;
  int _totalSeconds = 300;
  int _secondsRemaining = 0;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _emailController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final n in _otpFocusNodes) {
      n.dispose();
    }
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startCountdown(int seconds) {
    _countdownTimer?.cancel();
    _totalSeconds = seconds > 0 ? seconds : 300;
    _secondsRemaining = _totalSeconds;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  String get _otpValue => _otpControllers.map((c) => c.text.trim()).join();

  void _handleOtpChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 1) {
      for (var offset = 0; offset < digits.length && (index + offset) < 6; offset++) {
        final target = _otpControllers[index + offset];
        target.text = digits[offset];
        target.selection = const TextSelection.collapsed(offset: 1);
      }
      final nextIndex = index + digits.length;
      if (nextIndex < 6) {
        _otpFocusNodes[nextIndex].requestFocus();
      } else {
        _otpFocusNodes[5].unfocus();
      }
      return;
    }
    if (digits.length == 1 && index < 5) {
      _otpFocusNodes[index + 1].requestFocus();
    } else if (digits.isEmpty && index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _handleSendOtp({bool isResend = false}) async {
    if (!isResend && !(_emailFormKey.currentState?.validate() ?? false)) return;
    if (_isLoading) return;

    final email =
        isResend ? _verifiedEmail : _emailController.text.trim().toLowerCase();

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final result = await _repo.sendOtp(email);
      if (!mounted) return;
      for (final c in _otpControllers) {
        c.clear();
      }
      setState(() {
        _verifiedEmail = email;
        _step = 1;
      });
      _startCountdown(result.expiresInSeconds);
      SentraSnackbar.show(
        result.message,
        context: context,
        type: SentraSnackbarType.success,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      SentraSnackbar.show(
        e.message,
        context: context,
        type: SentraSnackbarType.error,
      );
    } catch (_) {
      if (!mounted) return;
      SentraSnackbar.show(
        'Gagal mengirim kode OTP. Periksa koneksi internet Anda.',
        context: context,
        type: SentraSnackbarType.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleVerifyOtp() async {
    final otp = _otpValue;
    if (otp.length != 6 || !RegExp(r'^[0-9]{6}$').hasMatch(otp)) {
      SentraSnackbar.show(
        'Masukkan 6 digit kode OTP dengan lengkap.',
        context: context,
        type: SentraSnackbarType.warning,
      );
      return;
    }
    if (_isLoading) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final resetToken = await _repo.verifyOtp(email: _verifiedEmail, otp: otp);
      if (!mounted) return;
      _countdownTimer?.cancel();
      setState(() {
        _resetToken = resetToken;
        _step = 2;
      });
      SentraSnackbar.show(
        'OTP terverifikasi. Silakan buat kata sandi baru.',
        context: context,
        type: SentraSnackbarType.success,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      SentraSnackbar.show(
        e.message,
        context: context,
        type: SentraSnackbarType.error,
      );
    } catch (_) {
      if (!mounted) return;
      SentraSnackbar.show(
        'Gagal memverifikasi kode OTP. Silakan coba lagi.',
        context: context,
        type: SentraSnackbarType.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleResetPassword() async {
    if (!(_passwordFormKey.currentState?.validate() ?? false)) {
      SentraSnackbar.show(
        'Kata sandi baru minimal 8 karakter dengan kombinasi huruf dan angka.',
        context: context,
        type: SentraSnackbarType.warning,
      );
      return;
    }
    if (_isLoading) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final message = await _repo.resetPassword(
        email: _verifiedEmail,
        resetToken: _resetToken,
        password: _passwordController.text,
        passwordConfirmation: _confirmPasswordController.text,
      );
      if (!mounted) return;
      SentraSnackbar.show(
        message,
        context: context,
        type: SentraSnackbarType.success,
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      SentraSnackbar.show(
        e.message,
        context: context,
        type: SentraSnackbarType.error,
      );
    } catch (_) {
      if (!mounted) return;
      SentraSnackbar.show(
        'Gagal memperbarui kata sandi. Silakan coba lagi.',
        context: context,
        type: SentraSnackbarType.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            SentraCurvedHeader(
              curveHeight: 28,
              padding: EdgeInsets.fromLTRB(8, topInset + 8, 16, 36),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Kembali',
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      if (_step > 0 && !_isLoading) {
                        setState(() => _step--);
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lupa Kata Sandi',
                          style: AppTypography.title.copyWith(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Verifikasi keamanan melalui OTP Gmail',
                          style: AppTypography.caption.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.authHorizontal,
                      AppSpacing.lg,
                      AppSpacing.authHorizontal,
                      AppSpacing.xxl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildStepIndicator(),
                        const SizedBox(height: AppSpacing.xl),
                        if (_step == 0) _buildEmailStep(),
                        if (_step == 1) _buildOtpStep(),
                        if (_step == 2) _buildNewPasswordStep(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    const labels = ['Email', 'OTP', 'Sandi Baru'];
    return Row(
      children: List.generate(labels.length, (idx) {
        final bool isDone = idx < _step;
        final bool isActive = idx == _step;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            isDone || isActive
                                ? AppColors.primary
                                : AppColors.surfaceVariant,
                        border: Border.all(
                          color:
                              isDone || isActive
                                  ? AppColors.primary
                                  : AppColors.border,
                        ),
                      ),
                      child:
                          isDone
                              ? const Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: Colors.white,
                              )
                              : Text(
                                '${idx + 1}',
                                style: AppTypography.label.copyWith(
                                  color:
                                      isActive
                                          ? Colors.white
                                          : AppColors.textSecondary,
                                ),
                              ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[idx],
                      style: AppTypography.caption.copyWith(
                        fontWeight:
                            isActive || isDone
                                ? FontWeight.w700
                                : FontWeight.w500,
                        color:
                            isActive || isDone
                                ? AppColors.primary
                                : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (idx < labels.length - 1)
                Container(
                  width: 24,
                  height: 2,
                  margin: const EdgeInsets.only(bottom: 18),
                  color: idx < _step ? AppColors.primary : AppColors.border,
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildEmailStep() {
    return Form(
      key: _emailFormKey,
      child: SentraCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Masukkan Email Terdaftar',
              style: AppTypography.subtitle,
            ),
            const SizedBox(height: 6),
            Text(
              'Kami akan mengirimkan kode OTP 6 digit ke alamat email Gmail yang terhubung dengan akun SENTRA Anda.',
              style: AppTypography.caption.copyWith(height: 1.45),
            ),
            const SizedBox(height: AppSpacing.xl),
            SentraTextField(
              key: const Key('forgot_email_field'),
              label: 'Alamat Email (Gmail)',
              hintText: 'nama@gmail.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
              useGradientIcon: true,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) {
                  return 'Alamat email tidak boleh kosong';
                }
                if (!RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,6}$')
                    .hasMatch(email)) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            SentraButton.primary(
              label: 'Kirim Kode OTP',
              isLoading: _isLoading,
              gradient: AppColors.headerCurvedGradient,
              onPressed: () => _handleSendOtp(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpStep() {
    final String mm = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final String ss = (_secondsRemaining % 60).toString().padLeft(2, '0');
    final double progress =
        _totalSeconds > 0
            ? (_secondsRemaining.clamp(0, _totalSeconds) / _totalSeconds)
            : 0;

    return SentraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Masukkan Kode OTP', style: AppTypography.subtitle),
          const SizedBox(height: 6),
          Text(
            'Kode 6 digit telah dikirim ke $_verifiedEmail. Periksa kotak masuk atau folder Spam Gmail Anda.',
            style: AppTypography.caption.copyWith(height: 1.45),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (index) {
              return SizedBox(
                width: 44,
                child: TextField(
                  key: Key('otp_digit_$index'),
                  controller: _otpControllers[index],
                  focusNode: _otpFocusNodes[index],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  style: AppTypography.title.copyWith(fontSize: 20),
                  decoration: InputDecoration(
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) => _handleOtpChanged(index, value),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.lg),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              minHeight: 6,
              value: progress,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _secondsRemaining > 0
                    ? 'Berlaku $mm:$ss'
                    : 'Kode OTP kedaluwarsa',
                style: AppTypography.caption,
              ),
              TextButton(
                onPressed:
                    _secondsRemaining == 0 && !_isLoading
                        ? () => _handleSendOtp(isResend: true)
                        : null,
                child: const Text('Kirim Ulang OTP'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SentraButton.primary(
            label: 'Verifikasi OTP',
            isLoading: _isLoading,
            gradient: AppColors.headerCurvedGradient,
            onPressed: _handleVerifyOtp,
          ),
        ],
      ),
    );
  }

  Widget _buildNewPasswordStep() {
    return Form(
      key: _passwordFormKey,
      child: SentraCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Buat Kata Sandi Baru', style: AppTypography.subtitle),
            const SizedBox(height: 6),
            Text(
              'Gunakan minimal 8 karakter. Setelah disimpan, sesi login di perangkat lain akan keluar otomatis.',
              style: AppTypography.caption.copyWith(height: 1.45),
            ),
            const SizedBox(height: AppSpacing.xl),
            SentraTextField(
              key: const Key('new_password_field'),
              label: 'Kata Sandi Baru',
              hintText: 'Min. 8 karakter (huruf & angka)',
              controller: _passwordController,
              obscureText: true,
              prefixIcon: Icons.lock_outline_rounded,
              useGradientIcon: true,
              onChanged: (_) => setState(() {}),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Kata sandi baru wajib diisi';
                }
                if (!PasswordStrengthIndicator.meetsMinimumPolicy(value)) {
                  return 'Kata sandi minimal 8 karakter dengan kombinasi huruf dan angka';
                }
                return null;
              },
            ),
            PasswordStrengthIndicator(password: _passwordController.text),
            const SizedBox(height: AppSpacing.lg),
            SentraTextField(
              key: const Key('confirm_password_field'),
              label: 'Konfirmasi Kata Sandi Baru',
              hintText: 'Ulangi kata sandi baru',
              controller: _confirmPasswordController,
              obscureText: true,
              prefixIcon: Icons.lock_reset_rounded,
              useGradientIcon: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Konfirmasi kata sandi wajib diisi';
                }
                if (value != _passwordController.text) {
                  return 'Konfirmasi kata sandi tidak cocok';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            SentraButton.primary(
              label: 'Simpan Kata Sandi Baru',
              isLoading: _isLoading,
              gradient: AppColors.headerCurvedGradient,
              onPressed: _handleResetPassword,
            ),
          ],
        ),
      ),
    );
  }
}
