import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentra/core/network/api_client.dart';
import 'package:sentra/features/auth/repositories/login_repository.dart';
import 'package:sentra/features/auth/services/google_auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await ApiClient.setRuntimeOrigin(null);
  });

  tearDown(() async {
    await ApiClient.setRuntimeOrigin(null);
    dotenv.testLoad(fileInput: '');
    ApiClient.syncBaseUrl();
  });

  test('ApiClient membaca SENTRA_API_ORIGIN dan menurunkan wss://.../ws otomatis', () {
    dotenv.testLoad(
      fileInput: 'SENTRA_API_ORIGIN=https://demo.trycloudflare.com/\n',
    );
    ApiClient.syncBaseUrl();

    expect(ApiClient.apiOrigin, 'https://demo.trycloudflare.com');
    expect(ApiClient.dio.options.baseUrl, 'https://demo.trycloudflare.com/api');
    expect(ApiClient.wsUrl, 'wss://demo.trycloudflare.com/ws');
  });

  test('ApiClient menghormati SENTRA_WS_URL eksplisit dari .env', () {
    dotenv.testLoad(
      fileInput: '''
SENTRA_API_ORIGIN=https://sentra.example.com
SENTRA_WS_URL=wss://ws.sentra.example.com/ws
''',
    );
    ApiClient.syncBaseUrl();

    expect(ApiClient.apiOrigin, 'https://sentra.example.com');
    expect(ApiClient.wsUrl, 'wss://ws.sentra.example.com/ws');
  });

  test('ApiClient fallback ke lokal saat .env kosong', () {
    dotenv.testLoad(fileInput: '');
    ApiClient.syncBaseUrl();

    expect(ApiClient.apiOrigin, 'http://127.0.0.1:8000');
    expect(ApiClient.dio.options.baseUrl, 'http://127.0.0.1:8000/api');
    expect(ApiClient.wsUrl, 'ws://127.0.0.1:3021');
  });

  test('ApiClient runtime origin override menimpa .env dan dapat di-reset', () async {
    dotenv.testLoad(
      fileInput: 'SENTRA_API_ORIGIN=https://lama.trycloudflare.com\n',
    );
    await ApiClient.setRuntimeOrigin('https://sentra.abiyyuza.my.id/api/');

    expect(ApiClient.hasRuntimeOrigin, isTrue);
    expect(ApiClient.apiOrigin, 'https://sentra.abiyyuza.my.id');
    expect(ApiClient.dio.options.baseUrl, 'https://sentra.abiyyuza.my.id/api');
    expect(ApiClient.wsUrl, 'wss://sentra.abiyyuza.my.id/ws');

    await ApiClient.loadRuntimeOrigin();
    expect(ApiClient.apiOrigin, 'https://sentra.abiyyuza.my.id');

    await ApiClient.setRuntimeOrigin(null);
    expect(ApiClient.hasRuntimeOrigin, isFalse);
    expect(ApiClient.apiOrigin, 'https://lama.trycloudflare.com');
  });

  test('LoginRepository.normalizeIdentifier menormalisasi format nomor HP dan menjaga email', () {
    expect(LoginRepository.normalizeIdentifier('081234567890'), '081234567890');
    expect(LoginRepository.normalizeIdentifier('+62 812-3456-7890'), '081234567890');
    expect(LoginRepository.normalizeIdentifier('6281234567890'), '081234567890');
    expect(LoginRepository.normalizeIdentifier('  user@gmail.com  '), 'user@gmail.com');
  });

  test('GoogleAuthService membaca GOOGLE_WEB_CLIENT_ID dari .env', () {
    dotenv.testLoad(
      fileInput: 'GOOGLE_WEB_CLIENT_ID=935285758496-test.apps.googleusercontent.com\n',
    );
    expect(
      GoogleAuthService.resolveWebClientId(),
      '935285758496-test.apps.googleusercontent.com',
    );
  });
}
