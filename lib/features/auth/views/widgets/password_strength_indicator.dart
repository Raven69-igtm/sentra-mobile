import 'package:flutter/material.dart';
import 'package:sentra/core/theme/app_colors.dart';
import 'package:sentra/core/theme/app_spacing.dart';
import 'package:sentra/core/theme/app_typography.dart';

/// Indikator kekuatan kata sandi real-time (Lemah / Sedang / Kuat)
/// beserta evaluasi kombinasi huruf & angka minimal 8 karakter.
class PasswordStrengthIndicator extends StatelessWidget {
  final String password;

  const PasswordStrengthIndicator({super.key, required this.password});

  static int evaluateScore(String value) {
    if (value.isEmpty) return 0;
    int score = 0;
    if (value.length >= 8) score++;
    if (RegExp(r'[A-Za-z]').hasMatch(value) && RegExp(r'[0-9]').hasMatch(value)) {
      score++;
    }
    if (value.length >= 10 &&
        RegExp(r'[A-Z]').hasMatch(value) &&
        RegExp(r'[^A-Za-z0-9]').hasMatch(value)) {
      score++;
    }
    return score;
  }

  static bool meetsMinimumPolicy(String value) {
    return value.length >= 8 &&
        RegExp(r'[A-Za-z]').hasMatch(value) &&
        RegExp(r'[0-9]').hasMatch(value);
  }

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    final score = evaluateScore(password);
    final (String label, Color color, int activeBars) = switch (score) {
      0 => ('Lemah', AppColors.error, 1),
      1 => ('Sedang', AppColors.warning, 2),
      2 => ('Baik', AppColors.primary, 2),
      _ => ('Kuat', AppColors.success, 3),
    };

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(3, (idx) {
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: idx < 2 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: idx < activeBars ? color : AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 2,
              children: [
                Text(
                  'Kekuatan sandi: $label',
                  key: const Key('password_strength_label'),
                  style: AppTypography.caption.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  meetsMinimumPolicy(password)
                      ? 'Syarat terpenuhi'
                      : 'Min. 8 karakter (huruf & angka)',
                  style: AppTypography.caption.copyWith(
                    color:
                        meetsMinimumPolicy(password)
                            ? AppColors.success
                            : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
