import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:sentra/core/utils/custom_snackbar.dart';

/// Dialog konfirmasi sukses khusus Laporan Cepat PJSRK (gaya identik
/// `PppaSuccessDialog` dengan aksen oranye PJSRK).
class PjsrkQuickSuccessDialog extends StatelessWidget {
  final String reportId;
  final VoidCallback onFinish;

  static const Color _primaryOrange = Color(0xFFA84F0F);
  static const Color _softOrangeBg = Color(0xFFFCEBDC);
  static const Color _softOrangeBorder = Color(0xFFE6A774);

  const PjsrkQuickSuccessDialog({
    super.key,
    required this.reportId,
    required this.onFinish,
  });

  /// Static helper untuk menampilkan dialog sukses Laporan Cepat PJSRK.
  static Future<void> show(
    BuildContext context, {
    required String reportId,
    required VoidCallback onFinish,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PjsrkQuickSuccessDialog(
        reportId: reportId,
        onFinish: onFinish,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 140,
              height: 140,
              child: Lottie.asset(
                'assets/animations/done_pjsrk.json',
                fit: BoxFit.contain,
                repeat: false,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Laporan Terkirim',
              style: TextStyle(
                color: Colors.blueGrey[800],
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'Mulish',
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: _softOrangeBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _softOrangeBorder),
              ),
              child: Text(
                'ID Laporan: $reportId',
                style: const TextStyle(
                  color: _primaryOrange,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Mulish',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Simpan ID laporan untuk melacak status setelah login.\nPetugas akan segera menghubungi Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.blueGrey[600],
                fontSize: 13,
                height: 1.45,
                fontFamily: 'Mulish',
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: reportId));
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  onFinish();
                  CustomSnackbar.show(
                    'ID Laporan berhasil disalin',
                    tinggi: 100,
                    warna: _primaryOrange,
                  );
                },
                icon: const Icon(
                  Icons.copy_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                label: const Text(
                  'Salin ID & Selesai',
                  style: TextStyle(
                    fontFamily: 'Mulish',
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryOrange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
