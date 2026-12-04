import 'package:flutter/material.dart';
import 'package:sentra/core/theme/app_spacing.dart';
import 'package:sentra/core/theme/app_typography.dart';

/// Logo resmi Google "G" 4 warna (vektor 24x24 sesuai Google Identity Branding Guidelines).
class GoogleLogoIcon extends StatelessWidget {
  final double size;

  const GoogleLogoIcon({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double scaleX = size.width / 24.0;
    final double scaleY = size.height / 24.0;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    // Biru (#4285F4)
    final bluePath =
        Path()
          ..moveTo(22.56, 12.25)
          ..cubicTo(22.56, 11.47, 22.49, 10.72, 22.36, 10.0)
          ..lineTo(12.0, 10.0)
          ..lineTo(12.0, 14.26)
          ..lineTo(17.92, 14.26)
          ..cubicTo(17.66, 15.63, 16.88, 16.79, 15.71, 17.57)
          ..lineTo(15.71, 20.34)
          ..lineTo(19.28, 20.34)
          ..cubicTo(21.36, 18.42, 22.56, 15.6, 22.56, 12.25)
          ..close();

    // Hijau (#34A853)
    final greenPath =
        Path()
          ..moveTo(12.0, 23.0)
          ..cubicTo(14.97, 23.0, 17.46, 22.02, 19.28, 20.34)
          ..lineTo(15.71, 17.57)
          ..cubicTo(14.73, 18.23, 13.48, 18.63, 12.0, 18.63)
          ..cubicTo(9.14, 18.63, 6.71, 16.7, 5.84, 14.1)
          ..lineTo(2.18, 14.1)
          ..lineTo(2.18, 16.94)
          ..cubicTo(3.99, 20.53, 7.7, 23.0, 12.0, 23.0)
          ..close();

    // Kuning (#FBBC05)
    final yellowPath =
        Path()
          ..moveTo(5.84, 14.09)
          ..cubicTo(5.62, 13.43, 5.49, 12.73, 5.49, 12.0)
          ..cubicTo(5.49, 11.27, 5.62, 10.57, 5.84, 9.91)
          ..lineTo(5.84, 7.07)
          ..lineTo(2.18, 7.07)
          ..cubicTo(1.43, 8.55, 1.0, 10.22, 1.0, 12.0)
          ..cubicTo(1.0, 13.78, 1.43, 15.45, 2.18, 16.93)
          ..lineTo(5.84, 14.09)
          ..close();

    // Merah (#EA4335)
    final redPath =
        Path()
          ..moveTo(12.0, 5.38)
          ..cubicTo(13.62, 5.38, 15.06, 5.94, 16.21, 7.02)
          ..lineTo(19.36, 3.87)
          ..cubicTo(17.45, 2.09, 14.97, 1.0, 12.0, 1.0)
          ..cubicTo(7.7, 1.0, 3.99, 3.47, 2.18, 7.07)
          ..lineTo(5.84, 9.91)
          ..cubicTo(6.71, 7.31, 9.14, 5.38, 12.0, 5.38)
          ..close();

    canvas.drawPath(
      bluePath,
      Paint()
        ..color = const Color(0xFF4285F4)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
    canvas.drawPath(
      greenPath,
      Paint()
        ..color = const Color(0xFF34A853)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
    canvas.drawPath(
      yellowPath,
      Paint()
        ..color = const Color(0xFFFBBC05)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
    canvas.drawPath(
      redPath,
      Paint()
        ..color = const Color(0xFFEA4335)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Tombol autentikasi Google bergaya resmi Google Identity (putih bersih, border halus, logo G 4 warna).
class GoogleAuthButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  const GoogleAuthButton({
    super.key,
    required this.label,
    this.isLoading = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.buttonHeight,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1F1F1F),
          overlayColor: const Color(0xFF4285F4).withValues(alpha: 0.08),
          side: const BorderSide(color: Color(0xFFDADCE0), width: 1.2),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child:
            isLoading
                ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF4285F4),
                    ),
                  ),
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GoogleLogoIcon(size: 20),
                    const SizedBox(width: 12),
                    Text(
                      label,
                      style: AppTypography.bodyStrong.copyWith(
                        fontSize: 14.5,
                        color: const Color(0xFF1F1F1F),
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                ),
      ),
    );
  }
}
