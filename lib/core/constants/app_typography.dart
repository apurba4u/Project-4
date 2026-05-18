// app_typography.dart
// App er font styles, weights, sizes abong letter-spacing nirdharon kore.
// GoogleFonts Inter use kora hoyeche dynamic scaling abong super clear readability er jonno.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  AppTypography._();

  // --- Core Font Family ---
  static final String? fontFamily = GoogleFonts.inter().fontFamily;

  // --- Typography Scales ---
  static TextStyle displayLg({required Color color}) => GoogleFonts.inter(
        fontSize: 48.0,
        fontWeight: FontWeight.w700,
        height: 56.0 / 48.0,
        letterSpacing: -0.02 * 48.0,
        color: color,
      );

  static TextStyle headlineLg({required Color color}) => GoogleFonts.inter(
        fontSize: 32.0,
        fontWeight: FontWeight.w700,
        height: 40.0 / 32.0,
        letterSpacing: -0.01 * 32.0,
        color: color,
      );

  static TextStyle headlineLgMobile({required Color color}) => GoogleFonts.inter(
        fontSize: 28.0,
        fontWeight: FontWeight.w700,
        height: 36.0 / 28.0,
        color: color,
      );

  static TextStyle headlineMd({required Color color}) => GoogleFonts.inter(
        fontSize: 24.0,
        fontWeight: FontWeight.w600,
        height: 32.0 / 24.0,
        color: color,
      );

  static TextStyle bodyLg({required Color color}) => GoogleFonts.inter(
        fontSize: 18.0,
        fontWeight: FontWeight.w400,
        height: 28.0 / 18.0,
        color: color,
      );

  static TextStyle bodyMd({required Color color}) => GoogleFonts.inter(
        fontSize: 16.0,
        fontWeight: FontWeight.w400,
        height: 24.0 / 16.0,
        color: color,
      );

  static TextStyle labelLg({required Color color}) => GoogleFonts.inter(
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        height: 20.0 / 14.0,
        letterSpacing: 0.01 * 14.0,
        color: color,
      );

  static TextStyle labelSm({required Color color}) => GoogleFonts.inter(
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        height: 16.0 / 12.0,
        letterSpacing: 0.02 * 12.0,
        color: color,
      );
}
