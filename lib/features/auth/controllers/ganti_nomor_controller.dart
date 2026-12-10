import 'package:sentra/core/network/api_exception.dart';
import 'package:sentra/features/auth/repositories/ganti_nomor_repository.dart';
import 'package:flutter/material.dart';

class GantiNomorController extends ChangeNotifier {
  final GantiNomorRepository _repository = GantiNomorRepository();

  bool _isLoading = false;
  String _errorMessage = '';
  String _successMessage = '';

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String get successMessage => _successMessage;

  // Fungsi untuk mengganti nomor telepon.
  // Melempar ApiException bila server menolak, sehingga layar dapat
  // menampilkan pesan error yang benar dan tidak menampilkan sukses palsu.
  Future<void> gantiNomor(String notelpLama, String notelpBaru, String answ) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _repository.gantiNomor(notelpLama, notelpBaru, answ);

      if (result['error'] == true) {
        throw ApiException(
          message:
              result['message']?.toString() ??
              'Gagal memperbarui nomor telepon.',
        );
      }

      _errorMessage = '';
      _successMessage =
          result['message']?.toString() ?? 'Nomor telepon berhasil diganti!';
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _successMessage = '';
      rethrow;
    } catch (_) {
      _errorMessage = 'Gagal memperbarui nomor telepon. Coba lagi.';
      _successMessage = '';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fungsi untuk permintaan OTP reset password (server-side)
  Future<void> mintaOtpResetPassword(String notelp) async {
    _isLoading = true;
    notifyListeners();

    final result = await _repository.mintaOtpResetPassword(notelp);

    _isLoading = false;
    notifyListeners();

    if (result['error'] != null && result['error']) {
      _errorMessage = result['message'];
      _successMessage = '';
    } else {
      _errorMessage = '';
      _successMessage = 'Kode OTP telah dikirim ke nomor Anda.';
    }

    notifyListeners();
  }

  // Fungsi untuk update password
  Future<void> updatePassword(String notelp,String password, String password2) async {
    _isLoading = true;
    notifyListeners();

    final result = await _repository.updatePassword(notelp ,password,password2);

    _isLoading = false;
    notifyListeners();

    if (result['error'] != null && result['error']) {
      _errorMessage = result['message'];
      _successMessage = '';
    } else {
      _errorMessage = '';
      _successMessage = 'Password berhasil diubah!';
    }

    notifyListeners();
  }
}
