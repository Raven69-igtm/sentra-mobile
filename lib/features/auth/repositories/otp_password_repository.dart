import 'package:sentra/core/network/api_client.dart';
import 'package:sentra/core/network/api_exception.dart';
import 'package:sentra/core/network/endpoints.dart';

class OtpSendResult {
  final String message;
  final int expiresInSeconds;

  const OtpSendResult({
    required this.message,
    required this.expiresInSeconds,
  });
}

/// Repository untuk alur Lupa Kata Sandi 3 langkah via OTP Gmail.
class OtpPasswordRepository {
  Future<OtpSendResult> sendOtp(String email) async {
    final response = await ApiClient.postRequest(
      Endpoints.forgotPasswordEmail,
      {'email': email.trim().toLowerCase()},
    );

    final data = response.data;
    if (data is Map && data['success'] == true) {
      return OtpSendResult(
        message:
            data['message']?.toString() ?? 'Kode OTP telah dikirim ke email Anda.',
        expiresInSeconds:
            int.tryParse(data['expires_in_seconds']?.toString() ?? '') ?? 300,
      );
    }

    throw ApiException(
      message:
          (data is Map ? data['message']?.toString() : null) ??
          'Gagal mengirim kode OTP.',
      statusCode: response.statusCode,
    );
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
    if (data is Map &&
        data['success'] == true &&
        data['reset_token'] is String &&
        (data['reset_token'] as String).isNotEmpty) {
      return data['reset_token'] as String;
    }

    throw ApiException(
      message:
          (data is Map ? data['message']?.toString() : null) ??
          'Kode OTP tidak valid atau sudah kedaluwarsa.',
      statusCode: response.statusCode,
    );
  }

  Future<String> resetPassword({
    required String email,
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await ApiClient.postRequest(
      Endpoints.resetPasswordEmail,
      {
        'email': email.trim().toLowerCase(),
        'reset_token': resetToken,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );

    final data = response.data;
    if (data is Map && data['success'] == true) {
      return data['message']?.toString() ??
          'Kata sandi berhasil diperbarui. Silakan masuk kembali.';
    }

    throw ApiException(
      message:
          (data is Map ? data['message']?.toString() : null) ??
          'Gagal memperbarui kata sandi.',
      statusCode: response.statusCode,
    );
  }
}
