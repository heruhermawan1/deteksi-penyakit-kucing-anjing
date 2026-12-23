import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Shorthand factory untuk TextStyle Poppins yang konsisten.
/// Gunakan ini di seluruh widget sebagai pengganti `TextStyle(fontFamily: 'Poppins', ...)`.
///
/// Contoh:
///   Text('Halo', style: TS.w700(16))
///   Text('Sub', style: TS.w400(13, color: AppColors.textSecondary))
class TS {
  TS._();

  static TextStyle w400(
    double size, {
    Color color = AppColors.textPrimary,
    double? height,
    double letterSpacing = 0,
    FontStyle fontStyle = FontStyle.normal,
  }) =>
      GoogleFonts.poppins(
        fontSize: size,
        fontWeight: FontWeight.w400,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        fontStyle: fontStyle,
      );

  static TextStyle w500(
    double size, {
    Color color = AppColors.textPrimary,
    double? height,
    double letterSpacing = 0,
  }) =>
      GoogleFonts.poppins(
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle w600(
    double size, {
    Color color = AppColors.textPrimary,
    double? height,
    double letterSpacing = 0,
  }) =>
      GoogleFonts.poppins(
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle w700(
    double size, {
    Color color = AppColors.textPrimary,
    double? height,
    double letterSpacing = 0,
  }) =>
      GoogleFonts.poppins(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
}
