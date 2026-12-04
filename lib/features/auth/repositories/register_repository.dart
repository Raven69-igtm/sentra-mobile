import 'package:sentra/core/network/api_client.dart';
import 'package:sentra/core/network/api_exception.dart';
import 'package:sentra/core/network/endpoints.dart';
import 'package:sentra/features/auth/models/user_model.dart';
import 'package:sentra/features/auth/preferences/account_prefs.dart';

class RegisterResult {
  final bool success;
  final String message;
  final bool requiresEmailVerification;
  final String? email;
  final int expiresInSeconds;
  final UserModel? user;

  const RegisterResult({
    required this.success,
    required this.message,
    this.requiresEmailVerification = false,
    this.email,
    this.expiresInSeconds = 300,
    this.user,
  });
}

class ResendOtpResult {
  final String message;
  final int expiresInSeconds;

  const ResendOtpResult({
    required this.message,
    required this.expiresInSeconds,
  });
}

class RegisterRepository {
  Future<RegisterResult> register({
    required String notelp,
    required String nama,
    String? password,
    required String emergencyQuestion,
    required String answer,
    required String gender,
    required String alamat,
    String? email,
    String? googleRegisterToken,
  }) async {
    final response = await ApiClient.postRequest(Endpoints.register, {
      'notelp': notelp.trim(),
      'nama': nama.trim(),
      if (email != null && email.trim().isNotEmpty)
        'email': email.trim().toLowerCase(),
      if (googleRegisterToken != null && googleRegisterToken.isNotEmpty)
        'google_register_token': googleRegisterToken,
      if (password != null && password.isNotEmpty) 'password': password,
      'role': 'user',
      'emerquest': emergencyQuestion,
      'answquest': answer.trim(),
      'gender': gender,
      'alamat': alamat.trim(),
    });

    final data = response.data;
    if (data is Map && data['success'] == true) {
      UserModel? user;
      if (data['user'] is Map) {
        final token = data['token'];
        if (token is String && token.isNotEmpty) {
          await AkunPrefs.simpanToken(token);
          ApiClient.setAuthToken(token);
        }
        user = UserModel.fromJson(
          Map<String, dynamic>.from(data['user'] as Map),
        );
      }

      return RegisterResult(
        success: true,
        message: data['message']?.toString() ?? 'Akun berhasil dibuat.',
        requiresEmailVerification: data['requires_email_verification'] == true,
        email: data['email']?.toString(),
        expiresInSeconds:
            int.tryParse(data['expires_in_seconds']?.toString() ?? '') ?? 300,
        user: user,
      );
    }

    throw ApiException(
      message:
          data is Map && data['message'] is String
              ? data['message'] as String
              : 'Pendaftaran gagal.',
      statusCode: response.statusCode,
    );
  }

  /// Verifikasi OTP 6 digit pendaftaran manual & simpan token Sanctum.
  Future<UserModel> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    final response = await ApiClient.postRequest(Endpoints.registerVerifyEmail, {
      'email': email.trim().toLowerCase(),
      'otp': otp.trim(),
    });

    final data = response.data;
    if (data is Map && data['success'] == true && data['user'] is Map) {
      final token = data['token'];
      if (token is String && token.isNotEmpty) {
        await AkunPrefs.simpanToken(token);
        ApiClient.setAuthToken(token);
      }
      return UserModel.fromJson(
        Map<String, dynamic>.from(data['user'] as Map),
      );
    }

    throw ApiException(
      message:
          (data is Map ? data['message']?.toString() : null) ??
          'Kode OTP tidak valid atau sudah kedaluwarsa.',
      statusCode: response.statusCode,
    );
  }

  /// Kirim ulang kode OTP verifikasi email pendaftaran.
  Future<ResendOtpResult> resendEmailOtp(String email) async {
    final response = await ApiClient.postRequest(Endpoints.registerResendOtp, {
      'email': email.trim().toLowerCase(),
    });

    final data = response.data;
    if (data is Map && data['success'] == true) {
      return ResendOtpResult(
        message:
            data['message']?.toString() ??
            'Kode OTP verifikasi baru telah dikirim ke email Anda.',
        expiresInSeconds:
            int.tryParse(data['expires_in_seconds']?.toString() ?? '') ?? 300,
      );
    }

    throw ApiException(
      message:
          (data is Map ? data['message']?.toString() : null) ??
          'Gagal mengirim ulang kode OTP.',
      statusCode: response.statusCode,
    );
  }
}
