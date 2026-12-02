import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthTokens {
  final String? accessToken;
  final String? idToken;

  const GoogleAuthTokens({this.accessToken, this.idToken});

  bool get isValid =>
      (accessToken != null && accessToken!.isNotEmpty) ||
      (idToken != null && idToken!.isNotEmpty);
}

class GoogleAuthConfigException implements Exception {
  final String message;
  const GoogleAuthConfigException(this.message);

  @override
  String toString() => message;
}

/// Pembungkus [GoogleSignIn] lintas platform (Android, iOS, & Flutter Web).
class GoogleAuthService {
  static const String _webClientIdOverride = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );

  /// Prioritas Web Client ID:
  /// 1. `--dart-define=GOOGLE_WEB_CLIENT_ID=...` (build release/CI)
  /// 2. `GOOGLE_WEB_CLIENT_ID` di file `.env`
  @visibleForTesting
  static String resolveWebClientId() {
    final override = _webClientIdOverride.trim();
    if (override.isNotEmpty) return override;
    if (!dotenv.isInitialized) return '';
    return (dotenv.env['GOOGLE_WEB_CLIENT_ID'] ?? '').trim();
  }

  GoogleSignIn _createClient() {
    final webClientId = resolveWebClientId();

    if (webClientId.isEmpty) {
      throw const GoogleAuthConfigException(
        'GOOGLE_WEB_CLIENT_ID belum diisi di file .env aplikasi mobile.',
      );
    }

    return GoogleSignIn(
      scopes: const ['email', 'profile'],
      clientId: kIsWeb ? webClientId : null,
      serverClientId: !kIsWeb ? webClientId : null,
    );
  }

  /// Membuka pemilih akun Google dan mengembalikan token untuk diverifikasi backend.
  /// Mengembalikan `null` apabila pengguna membatalkan dialog.
  Future<GoogleAuthTokens?> signIn() async {
    final googleSignIn = _createClient();
    final GoogleSignInAccount? account = await googleSignIn.signIn();
    if (account == null) return null;

    final GoogleSignInAuthentication auth = await account.authentication;
    return GoogleAuthTokens(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
  }

  Future<void> signOut() async {
    try {
      await _createClient().signOut();
    } catch (_) {
      // Non-fatal saat logout lokal
    }
  }
}
