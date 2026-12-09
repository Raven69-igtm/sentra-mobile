import 'package:flutter/material.dart';
import 'package:sentra/core/network/api_exception.dart';
import 'package:sentra/features/auth/models/user_model.dart';
import 'package:sentra/features/auth/repositories/login_repository.dart';

class LoginController with ChangeNotifier {
  final LoginRepository _loginRepository = LoginRepository();
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;
  String? _errorCode;
  String? _unverifiedEmail;
  GooglePrefillData? _googlePrefill;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get errorCode => _errorCode;
  String? get unverifiedEmail => _unverifiedEmail;
  GooglePrefillData? get googlePrefill => _googlePrefill;

  void _resetErrorState() {
    _errorMessage = null;
    _errorCode = null;
    _unverifiedEmail = null;
    _googlePrefill = null;
  }

  Future<bool> login(String identifier, String password) async {
    //! [LOGIC] Aktifkan state loading & bersihkan error lama sebelum kirim kredensial ke server.
    _isLoading = true;
    _resetErrorState();
    notifyListeners();

    try {
      //! [LOGIC] Autentikasi lewat LoginRepository; bila sukses, simpan UserModel aktif.
      _user = await _loginRepository.login(identifier, password);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _errorCode = e.errorCode;
      //! [LOGIC] Jika akun belum verifikasi email, simpan alamat email agar UI bisa arahkan ke layar OTP.
      if (e.errorCode == 'EMAIL_NOT_VERIFIED') {
        _unverifiedEmail = e.payload?['email']?.toString();
      }
      return false;
    } catch (_) {
      _errorMessage = 'Login gagal. Silakan coba lagi.';
      return false;
    } finally {
      //! [LOGIC] Pastikan spinner loading berhenti dan UI diperbarui baik saat sukses maupun gagal.
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loginWithGoogle({
    String? accessToken,
    String? idToken,
  }) async {
    //! [LOGIC] Mulai loading dan reset state prefill/error sebelum verifikasi token Google ke backend.
    _isLoading = true;
    _resetErrorState();
    notifyListeners();

    try {
      //! [LOGIC] Kirim idToken/accessToken Google ke Laravel untuk diverifikasi & ditukar token Sanctum.
      _user = await _loginRepository.loginWithGoogle(
        accessToken: accessToken,
        idToken: idToken,
      );
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _errorCode = e.errorCode;
      //! [LOGIC] Jika email Google belum terdaftar (404), tangkap GooglePrefillData untuk pra-isi form Daftar.
      if (e.errorCode == 'ACCOUNT_NOT_REGISTERED') {
        _googlePrefill = GooglePrefillData.fromPayload(e.payload);
      }
      return false;
    } catch (_) {
      _errorMessage = 'Login Google gagal. Silakan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
