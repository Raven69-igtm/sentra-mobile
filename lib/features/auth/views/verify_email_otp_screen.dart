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
import 'package:sentra/features/auth/models/user_model.dart';
import 'package:sentra/features/auth/repositories/register_repository.dart';

/// Halaman verifikasi OTP 6 digit untuk aktivasi email pendaftaran baru.
/// Mengembalikan [UserModel] (sudah aktif beserta token Sanctum) saat sukses.
class VerifyEmailOtpScreen extends StatefulWidget {
  final String email;
  final int initialExpiresInSeconds;
  final bool autoSendOnOpen;
  final RegisterRepository? repository;

  const VerifyEmailOtpScreen({
    super.key,
    required this.email,
    this.initialExpiresInSeconds = 300,
    this.autoSendOnOpen = false,
    this.repository,
  });

  @override
  State<VerifyEmailOtpScreen> createState() => _VerifyEmailOtpScreenState();
}

class _VerifyEmailOtpScreenState extends State<VerifyEmailOtpScreen> {
  late final RegisterRepository _repo =
      widget.repository ?? RegisterRepository();

  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  Timer? _countdownTimer;
  late int _totalSeconds =
      widget.initialExpiresInSeconds > 0 ? widget.initialExpiresInSeconds : 300;
  late int _secondsRemaining = _totalSeconds;

  @override
  void initState() {
    super.initState();
    _startCountdown(_totalSeconds);
    if (widget.autoSendOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleResendOtp();
      });
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final n in _otpFocusNodes) {
      n.dispose();
    }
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

  Future<void> _handleVerify() async {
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
      final UserModel verifiedUser = await _repo.verifyEmailOtp(
        email: widget.email,
        otp: otp,
      );
      if (!mounted) return;
      _countdownTimer?.cancel();
      SentraSnackbar.show(
        'Email terverifikasi. Selamat datang, ${verifiedUser.nama ?? 'Pengguna'}!',
        context: context,
        type: SentraSnackbarType.success,
      );
      Navigator.of(context).pop<UserModel>(verifiedUser);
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

  Future<void> _handleResendOtp() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      final result = await _repo.resendEmailOtp(widget.email);
      if (!mounted) return;
      for (final c in _otpControllers) {
        c.clear();
      }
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
        'Gagal mengirim ulang kode OTP. Periksa koneksi internet Anda.',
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
    final String mm = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final String ss = (_secondsRemaining % 60).toString().padLeft(2, '0');
    final double progress =
        _totalSeconds > 0
            ? (_secondsRemaining.clamp(0, _totalSeconds) / _totalSeconds)
            : 0;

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
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verifikasi Email',
                          style: AppTypography.title.copyWith(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Aktivasi akun SENTRA melalui OTP Gmail',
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
                    child: SentraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Masukkan Kode Aktivasi',
                            style: AppTypography.subtitle,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Kode OTP 6 digit telah dikirim ke ${widget.email}. Periksa kotak masuk atau folder Spam Gmail Anda.',
                            style: AppTypography.caption.copyWith(height: 1.45),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(6, (index) {
                              return SizedBox(
                                width: 44,
                                child: TextField(
                                  key: Key('verify_otp_digit_$index'),
                                  controller: _otpControllers[index],
                                  focusNode: _otpFocusNodes[index],
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(6),
                                  ],
                                  style: AppTypography.title.copyWith(
                                    fontSize: 20,
                                  ),
                                  decoration: InputDecoration(
                                    counterText: '',
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    filled: true,
                                    fillColor: AppColors.surfaceVariant,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onChanged:
                                      (value) =>
                                          _handleOtpChanged(index, value),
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
                                key: const Key('verify_resend_otp_button'),
                                onPressed:
                                    _secondsRemaining == 0 && !_isLoading
                                        ? _handleResendOtp
                                        : null,
                                child: const Text('Kirim Ulang OTP'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SentraButton.primary(
                            label: 'Verifikasi & Aktifkan Akun',
                            isLoading: _isLoading,
                            gradient: AppColors.headerCurvedGradient,
                            onPressed: _handleVerify,
                          ),
                        ],
                      ),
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
}
