import 'package:flutter/material.dart';

// Colours taken from the NibbleNest prototype.
class AppColors {
  static const ink = Color(0xFF1C1917);
  static const brown = Color(0xFF24150E);
  static const muted = Color(0xFF716B64);
  static const paper = Color(0xFFF7F4EF);
  static const line = Color(0xFFE4DFD7);
  static const orange = Color(0xFFE3622F);
  static const orangeDark = Color(0xFFC84D1D);
  static const nav = Color(0xFFD95624);
  static const cream = Color(0xFFFFF6E8);
  static const card = Colors.white;
}

String rwf(int amount) {
  final digits = amount.abs().toString();
  final out = StringBuffer(amount < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return 'RWF $out';
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.orange,
      primary: AppColors.orange,
      surface: AppColors.paper,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 34,
        height: 1.08,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: AppColors.ink,
      ),
      bodyMedium: TextStyle(fontSize: 16, color: AppColors.muted, height: 1.35),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.orange, width: 1.6),
      ),
    ),
  );
}
