// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Theme-aware color tokens calibrated for high contrast in both light and dark modes.
class ShowcasePalette {
  const ShowcasePalette._({
    required this.isDark,
    required this.canvas,
    required this.surface,
    required this.elevated,
    required this.codeBg,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.amber,
    required this.amberFill,
    required this.emerald,
    required this.emeraldFill,
    required this.blue,
    required this.coral,
    required this.violet,
  });

  factory ShowcasePalette.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return ShowcasePalette._(
        isDark: true,
        canvas: const Color(0xFF07070A),
        surface: const Color(0xFF111116),
        elevated: const Color(0xFF181820),
        codeBg: const Color(0xFF0B0C10),
        border: Colors.white.withValues(alpha: 0.08),
        borderStrong: Colors.white.withValues(alpha: 0.16),
        textPrimary: const Color(0xFFF5F6FA),
        textSecondary: const Color(0xFFA1A6B3),
        textMuted: const Color(0xFF6F7584),
        amber: const Color(0xFFE8C97A),
        amberFill: const Color(0xFFE8C97A).withValues(alpha: 0.14),
        emerald: const Color(0xFF34D399),
        emeraldFill: const Color(0xFF34D399).withValues(alpha: 0.15),
        blue: const Color(0xFF60A5FA),
        coral: const Color(0xFFFB7185),
        violet: const Color(0xFFA78BFA),
      );
    }

    return ShowcasePalette._(
      isDark: false,
      canvas: const Color(0xFFF4F5F8),
      surface: const Color(0xFFFFFFFF),
      elevated: const Color(0xFFECEEF3),
      codeBg: const Color(0xFFEEF0F5),
      border: const Color(0xFF0F1117).withValues(alpha: 0.08),
      borderStrong: const Color(0xFF0F1117).withValues(alpha: 0.16),
      textPrimary: const Color(0xFF0F1117),
      textSecondary: const Color(0xFF474E5C),
      textMuted: const Color(0xFF667085),
      amber: const Color(0xFF9A6B16),
      amberFill: const Color(0xFF9A6B16).withValues(alpha: 0.11),
      emerald: const Color(0xFF047857),
      emeraldFill: const Color(0xFF047857).withValues(alpha: 0.10),
      blue: const Color(0xFF1D4ED8),
      coral: const Color(0xFFBE123C),
      violet: const Color(0xFF6D28D9),
    );
  }

  final bool isDark;
  final Color canvas;
  final Color surface;
  final Color elevated;
  final Color codeBg;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color amber;
  final Color amberFill;
  final Color emerald;
  final Color emeraldFill;
  final Color blue;
  final Color coral;
  final Color violet;
}

String formatUsd(num amount, {bool decimals = false}) {
  final negative = amount < 0;
  final abs = amount.abs();
  final fixed = decimals ? abs.toStringAsFixed(2) : abs.round().toString();
  final parts = fixed.split('.');
  final whole = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(whole[i]);
  }
  final fraction = parts.length > 1 ? '.${parts[1]}' : '';
  return '${negative ? '-' : ''}\$$buffer$fraction';
}
