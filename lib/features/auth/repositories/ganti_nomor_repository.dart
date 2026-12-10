import 'package:sentra/core/network/api_client.dart';
import 'package:sentra/core/network/api_exception.dart';
import 'package:sentra/core/network/endpoints.dart';

class GantiNomorRepository {
  // 1. Request untuk mengganti nomor telepon.
  // Error dari server sengaja tidak ditelan agar UI bisa menampilkan
  // penyebab kegagalan yang sebenarnya dan tidak memberi pesan sukses palsu.
  Future<Map<String, dynamic>> gantiNomor(
    String notelpLama,
    String notelpBaru,
    String answ,
  ) async {
    final response = await ApiClient.postRequest(Endpoints.updatenomor, {
      'notelp_lama': notelpLama,
      'notelp_baru': notelpBaru,
      'answquest': answ,
    });

    final data = response.data;
    if (data is Map) {
      final result = Map<String, dynamic>.from(data);
      if (result['error'] == true) {
        throw ApiException(
          message:
              result['message']?.toString() ??
              'Gagal memperbarui nomor telepon.',
          statusCode: response.statusCode,
        );
      }
      return result;
    }

    return {'success': true};
  }

  // 2. Request OTP lupa password (server-side)
  Future<Map<String, dynamic>> mintaOtpResetPassword(String notelp) async {
    try {
      final response = await ApiClient.postRequest(Endpoints.forgotPassword, {
        'notelp': notelp,
      });
      return Map<String, dynamic>.from(response.data as Map);
    } catch (e) {
      return {'error': true, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // 3. Update password
  Future<Map<String, dynamic>> updatePassword(
    String notelpBaru,
    String password,
    String password2
  ) async {
    try {
      final response = await ApiClient.postRequest(Endpoints.ubahpassword, {
        'notelp': notelpBaru,
        'password': password,
        'password2': password2,
      });

      return response.data;
    } catch (e) {
      return {'error': true, 'message': 'Terjadi kesalahan: $e'};
    }
  }
}
