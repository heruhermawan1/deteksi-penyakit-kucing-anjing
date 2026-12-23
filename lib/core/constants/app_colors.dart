import 'package:flutter/material.dart';

/// Palet warna utama aplikasi — nuansa hijau/biru medis yang bersih dan profesional.
class AppColors {
  AppColors._();

  // === PRIMARY — Medical Teal/Green ===
  static const Color primary = Color(0xFF00897B);        // Teal 600
  static const Color primaryLight = Color(0xFF4DB6AC);   // Teal 300
  static const Color primaryDark = Color(0xFF00695C);    // Teal 800
  static const Color primaryContainer = Color(0xFFB2DFDB); // Teal 100

  // === SECONDARY — Medical Blue ===
  static const Color secondary = Color(0xFF0277BD);      // Blue 800
  static const Color secondaryLight = Color(0xFF58A5F0); // Blue 400
  static const Color secondaryDark = Color(0xFF004C8C);  // Blue 900
  static const Color secondaryContainer = Color(0xFFBBDEFB); // Blue 100

  // === SURFACE & BACKGROUND ===
  static const Color background = Color(0xFFF5F9F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFE8F5F3);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // === TEXT ===
  static const Color textPrimary = Color(0xFF1A2E2B);
  static const Color textSecondary = Color(0xFF4A6360);
  static const Color textHint = Color(0xFF90A4A2);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // === STATUS COLORS ===
  static const Color success = Color(0xFF2E7D32);        // Green 800
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFF57F17);        // Amber 900
  static const Color warningLight = Color(0xFFFFF8E1);
  static const Color error = Color(0xFFC62828);          // Red 800
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF01579B);           // Light Blue 900
  static const Color infoLight = Color(0xFFE1F5FE);

  // === CONFIDENCE SCORE COLORS ===
  static const Color confidenceHigh = Color(0xFF2E7D32);    // >= 80%
  static const Color confidenceMedium = Color(0xFFF57F17);  // 50–79%
  static const Color confidenceLow = Color(0xFFC62828);     // < 50%

  // === DIVIDER & BORDER ===
  static const Color divider = Color(0xFFE0EFED);
  static const Color border = Color(0xFFB2D8D4);
  static const Color shadowColor = Color(0x1A00897B);

  // === GRADIENT ===
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00897B), Color(0xFF0277BD)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF004D40), Color(0xFF00695C)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00897B), Color(0xFF26A69A)],
  );

  // === SHIMMER ===
  static const Color shimmerBase = Color(0xFFE8F5F3);
  static const Color shimmerHighlight = Color(0xFFFFFFFF);
}
