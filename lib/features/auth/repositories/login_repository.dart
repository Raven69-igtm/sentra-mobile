import 'package:sentra/core/network/api_client.dart';
import 'package:sentra/core/network/api_exception.dart';
import 'package:sentra/core/network/endpoints.dart';
import 'package:sentra/features/auth/models/user_model.dart';
import 'package:sentra/features/auth/preferences/account_prefs.dart';

/// Data pra-isi terverifikasi dari Google saat email belum terdaftar di SENTRA (Opsi 1A).
class GooglePrefillData {
  final String nama;
  final String email;
  final String? avatar;
  final String googleRegisterToken;

  const GooglePrefillData({
    required this.nama,
    required this.email,
    required this.googleRegisterToken,
    this.avatar,
  });

  static GooglePrefillData? fromPayload(Map<String, dynamic>? payload) {
    if (payload == null) return null;
    final token = payload['google_register_token']?.toString() ?? '';
    final prefill = payload['prefill'];
    if (token.isEmpty || prefill is! Map) return null;
    final email = prefill['email']?.toString() ?? '';
    if (email.isEmpty) return null;

    return GooglePrefillData(
      nama: prefill['nama']?.toString() ?? '',
      email: email,
      avatar: prefill['avatar']?.toString(),
      googleRegisterToken: token,
    );
  }
}

class LoginRepository {
  /// Menormalisasi input login nomor HP atau email:
  /// - Email dipertahankan (hanya trim).
  /// - Nomor HP dibersihkan dari spasi/tanda hubung dan awalan `+62`/`62`
  ///   diubah menjadi `0` (mis. `+62 812-3456-7890` -> `081234567890`).
  static String normalizeIdentifier(String raw) {
    //! [LOGIC] Email dibiarkan apa adanya (hanya trim); nomor HP dibersihkan & awalan +62/62 diubah ke 0.
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.contains('@')) {
      return trimmed;
    }

    final digits = trimmed.replaceAll(RegExp(r'[\s\-\(\)\.]'), '');
    if (digits.startsWith('+62')) {
      return '0${digits.substring(3)}';
    }
    if (digits.startsWith('62') && digits.length >= 10) {
      return '0${digits.substring(2)}';
    }
    return digits;
  }

  Future<UserModel> login(String identifier, String password) async {
    //! [LOGIC] Normalisasi nomor/email lalu kirim POST /auth/login ke Laravel.
    final normalized = normalizeIdentifier(identifier);
    final response = await ApiClient.postRequest(Endpoints.login, {
      'identifier': normalized,
      'notelp': normalized,
      'password': password,
    });

    final data = response.data;
    if (data is Map && data['user'] is Map) {
      //! [LOGIC] Simpan token Sanctum terenkripsi di AkunPrefs & pasang otomatis ke header ApiClient.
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
      message: 'Respons login dari server tidak valid.',
      statusCode: response.statusCode,
    );
  }

  /// Strict Login Google: hanya mengizinkan akun yang sudah terdaftar.
  /// Jika belum terdaftar, backend melempar ApiException (404, ACCOUNT_NOT_REGISTERED)
  /// lengkap dengan payload pra-isi pendaftaran.
  Future<UserModel> loginWithGoogle({
    String? accessToken,
    String? idToken,
  }) async {
    //! [LOGIC] Strict login Google via POST /auth/google: hanya akun terdaftar yang lolos & dapat token Sanctum.
    final response = await ApiClient.postRequest(Endpoints.googleLogin, {
      if (accessToken != null && accessToken.isNotEmpty)
        'access_token': accessToken,
      if (idToken != null && idToken.isNotEmpty) 'id_token': idToken,
    });

    final data = response.data;
    if (data is Map && data['user'] is Map) {
      //! [LOGIC] Simpan token Sanctum hasil verifikasi OAuth Google ke storage lokal & ApiClient.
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
      message: 'Respons login Google dari server tidak valid.',
      statusCode: response.statusCode,
    );
  }

  /// Menautkan akun Google ke akun mobile yang sedang login.
  Future<UserModel> linkGoogleAccount({
    String? accessToken,
    String? idToken,
  }) async {
    final response = await ApiClient.postRequest(Endpoints.googleLink, {
      if (accessToken != null && accessToken.isNotEmpty)
        'access_token': accessToken,
      if (idToken != null && idToken.isNotEmpty) 'id_token': idToken,
    });

    final data = response.data;
    if (data is Map && data['user'] is Map) {
      return UserModel.fromJson(
        Map<String, dynamic>.from(data['user'] as Map),
      );
    }

    throw ApiException(
      message:
          (data is Map ? data['message']?.toString() : null) ??
          'Gagal menautkan akun Google.',
      statusCode: response.statusCode,
    );
  }

  /// Logout server-side: mencabut token Sanctum aktif (atau seluruh perangkat).
  Future<void> logoutServer({bool allDevices = false}) async {
    //! [LOGIC] Cabut token Sanctum di backend agar sesi tidak bisa dipakai ulang; abaikan error bila offline.
    try {
      await ApiClient.postRequest(
        allDevices ? Endpoints.logoutAll : Endpoints.logout,
        const <String, dynamic>{},
      );
    } catch (_) {
      // Best-effort agar logout lokal tetap berjalan meski perangkat offline.
    }
  }

  /// Ubah atau buat kata sandi SENTRA dari menu Keamanan Akun.
  /// Mengembalikan pesan sukses dan [UserModel] terbaru bila tersedia.
  Future<({String message, UserModel? user})> changePassword({
    String? currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await ApiClient.postRequest(Endpoints.ubahpassword, {
      if (currentPassword != null && currentPassword.isNotEmpty)
        'current_password': currentPassword,
      'password': newPassword,
      'password2': confirmPassword,
      'password_confirmation': confirmPassword,
    });

    final data = response.data;
    UserModel? updatedUser;
    String message = 'Kata sandi berhasil diperbarui.';
    if (data is Map) {
      if (data['message'] is String) {
        message = data['message'] as String;
      }
      if (data['user'] is Map) {
        updatedUser = UserModel.fromJson(
          Map<String, dynamic>.from(data['user'] as Map),
        );
      }
    }
    return (message: message, user: updatedUser);
  }
}
