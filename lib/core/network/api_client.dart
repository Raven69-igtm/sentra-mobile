import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:sentra/features/auth/preferences/account_prefs.dart';
import 'api_exception.dart';

class ApiClient {
  // Prioritas URL backend:
  // 1. --dart-define=SENTRA_API_ORIGIN=... / SENTRA_WS_URL=... (build release/CI)
  // 2. File .env (SENTRA_API_ORIGIN / SENTRA_WS_URL) untuk dev & Cloudflare Tunnel
  // 3. Fallback default (lokal 127.0.0.1 atau produksi)
  static const String _apiOriginOverride = String.fromEnvironment(
    'SENTRA_API_ORIGIN',
  );
  static const String _wsUrlOverride = String.fromEnvironment(
    'SENTRA_WS_URL',
  );

  static const bool isLocal = bool.fromEnvironment(
    'SENTRA_IS_LOCAL',
    defaultValue: true,
  );
  static const String protocol = isLocal ? 'http' : 'https';
  static const String baseUrl =
      isLocal ? '127.0.0.1:8000' : 'sentra.pbltifnganjuk.com/public';

  static String _readEnv(String key) {
    if (!dotenv.isInitialized) return '';
    return (dotenv.env[key] ?? '').trim();
  }

  static String _stripTrailingSlash(String value) {
    var result = value.trim();
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  static String? _deriveWsUrlFromOrigin(String origin) {
    final parsed = Uri.tryParse(_stripTrailingSlash(origin));
    if (parsed == null || !parsed.hasAuthority) return null;
    final wsScheme = parsed.scheme == 'https' ? 'wss' : 'ws';
    return parsed.replace(scheme: wsScheme, path: '/ws', query: null).toString();
  }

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

  static String get wsUrl {
    if (_wsUrlOverride.isNotEmpty) {
      return _wsUrlOverride.trim();
    }
    final envWs = _readEnv('SENTRA_WS_URL');
    if (envWs.isNotEmpty) {
      return envWs;
    }
    final originSource =
        _apiOriginOverride.isNotEmpty
            ? _apiOriginOverride
            : _readEnv('SENTRA_API_ORIGIN');
    if (originSource.isNotEmpty) {
      final derived = _deriveWsUrlFromOrigin(originSource);
      if (derived != null) return derived;
    }
    return isLocal ? 'ws://127.0.0.1:3021' : 'wss://sentra.pbltifnganjuk.com/ws';
  }

  /// Sinkronkan baseUrl Dio setelah `dotenv.load()` selesai di `main.dart`.
  static void syncBaseUrl() {
    dio.options.baseUrl = '$apiOrigin/api';
  }

  /// Callback global ketika server merespons 401 pada request terautentikasi
  /// (token kedaluwarsa atau dicabut). Diatur dari `main.dart`.
  static VoidCallback? onUnauthorized;
  static bool _isHandlingUnauthorized = false;

  static final Dio dio = _createDio();

  /// Client Dio terpisah untuk layanan pihak ketiga (Nominatim/OSM/Mapbox)
  /// agar header `Authorization: Bearer <token>` SENTRA tidak pernah bocor keluar.
  static final Dio externalDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Accept': 'application/json'},
    ),
  );

  static Dio _createDio() {
    final client = Dio(
      BaseOptions(
        baseUrl: '$apiOrigin/api',
        connectTimeout: const Duration(seconds: 12),
        sendTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          // Laravel hanya mengembalikan JSON (422/401) bila diminta via header ini.
          'Accept': 'application/json',
        },
      ),
    );

    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) async {
          if (options.headers['Authorization'] == null) {
            String? token = _authToken;
            if (token == null || token.isEmpty) {
              try {
                token = await AkunPrefs.getToken();
              } catch (_) {
                token = null;
              }
            }
            if (token != null && token.isNotEmpty) {
              _authToken = token;
              dio.options.headers['Authorization'] = 'Bearer $token';
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (DioException error, ErrorInterceptorHandler handler) {
          final status = error.response?.statusCode;
          final hadAuthHeader =
              error.requestOptions.headers['Authorization'] != null;
          final path = error.requestOptions.path;
          final isAuthEndpoint =
              path.contains('/auth/login') ||
              path.contains('/auth/register') ||
              path.contains('/user');

          if (status == 401 &&
              hadAuthHeader &&
              !isAuthEndpoint &&
              !_isHandlingUnauthorized &&
              onUnauthorized != null) {
            _isHandlingUnauthorized = true;
            try {
              onUnauthorized!.call();
            } finally {
              Future<void>.delayed(const Duration(seconds: 2), () {
                _isHandlingUnauthorized = false;
              });
            }
          }
          handler.next(error);
        },
      ),
    );

    return client;
  }

  static String? _authToken;

  /// Menyimpan token Sanctum agar setiap request API membawa header Bearer.
  static void setAuthToken(String? token) {
    _authToken = token;
    if (token == null || token.isEmpty) {
      dio.options.headers.remove('Authorization');
    } else {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  static String? get authToken => _authToken;

  static Future<Response> getRequest(
    String url, {
    Map<String, dynamic>? params,
    Options? options,
  }) {
    return _guard(
      () => dio.get(url, queryParameters: params, options: options),
    );
  }

  static Future<Response> putRequest(
    String url, {
    Map<String, dynamic>? data,
    Options? options,
  }) {
    return _guard(() => dio.put(url, data: data, options: options));
  }

  static Future<Response> patchRequest(
    String url, {
    dynamic data,
    Options? options,
  }) {
    return _guard(() => dio.patch(url, data: data, options: options));
  }

  static Future<Response> deleteRequest(
    String url, {
    dynamic data,
    Options? options,
  }) {
    return _guard(() => dio.delete(url, data: data, options: options));
  }

  static Future<Response> postRequest(
    String url,
    dynamic data, {
    Options? options,
  }) {
    return _guard(() => dio.post(url, data: data, options: options));
  }

  /// Kirim data multipart (dipakai unggah foto laporan PJSRK).
  static Future<Response> postMultipart(String url, FormData data) {
    return _guard(
      () => dio.post(
        url,
        data: data,
        options: Options(contentType: 'multipart/form-data'),
      ),
    );
  }

  static Future<Response> _guard(Future<Response> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
