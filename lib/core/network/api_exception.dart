import 'package:dio/dio.dart';

/// Error yang berasal dari API SENTRA.
///
/// Membawa status HTTP dan pesan dari server agar UI dapat menampilkan
/// penyebab kegagalan yang sebenarnya, bukan pesan generik.
class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final Map<String, dynamic>? errors;
  final String? errorCode;
  final Map<String, dynamic>? payload;

  ApiException({
    required this.message,
    this.statusCode,
    this.errors,
    this.errorCode,
    this.payload,
  });

  bool get isNetworkError => statusCode == null;

  factory ApiException.fromDio(DioException error) {
    final response = error.response;

    if (response == null) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiException(
            message: 'Koneksi ke server timeout. Silakan coba lagi.',
          );
        case DioExceptionType.connectionError:
          return ApiException(
            message:
                'Tidak dapat terhubung ke server. Periksa koneksi Anda.',
          );
        case DioExceptionType.cancel:
          return ApiException(message: 'Permintaan dibatalkan.');
        default:
          return ApiException(
            message: 'Terjadi kesalahan jaringan. Silakan coba lagi.',
          );
      }
    }

    final data = response.data;
    String? message;
    Map<String, dynamic>? errors;
    String? errorCode;
    Map<String, dynamic>? payload;

    if (data is Map) {
      payload = data.map((key, value) => MapEntry(key.toString(), value));
      final rawCode = data['error_code'];
      if (rawCode is String && rawCode.trim().isNotEmpty) {
        errorCode = rawCode.trim();
      }
      final rawMessage = data['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        message = rawMessage;
      }
      final rawErrors = data['errors'];
      if (rawErrors is Map) {
        errors = rawErrors.map(
          (key, value) => MapEntry(key.toString(), value),
        );
        if (message == null && rawErrors.isNotEmpty) {
          final first = rawErrors.values.first;
          if (first is List && first.isNotEmpty) {
            message = first.first.toString();
          } else if (first != null) {
            message = first.toString();
          }
        }
      }
    }

    final status = response.statusCode;
    message ??= switch (status) {
      400 => 'Permintaan tidak valid.',
      401 => 'Sesi tidak valid. Silakan login kembali.',
      403 => 'Anda tidak memiliki akses.',
      404 => 'Data tidak ditemukan.',
      422 => 'Data yang dikirim belum lengkap atau tidak valid.',
      429 => 'Terlalu banyak percobaan. Silakan tunggu beberapa saat.',
      _ when (status ?? 0) >= 500 =>
        'Terjadi kesalahan pada server. Silakan coba lagi.',
      _ => 'Permintaan gagal (HTTP ${status ?? '-'}).',
    };

    return ApiException(
      message: message,
      statusCode: status,
      errors: errors,
      errorCode: errorCode,
      payload: payload,
    );
  }

  @override
  String toString() => message;
}
