// app_colors.dart
// Ei file ti app er shob color token nirdharon kore.
// Light mode abong Dark mode er shob premium color code ekhane organized ache.

import 'package:flutter/material.dart';

class AppColors {
  AppColors._(); // Private constructor, jate object create na kora jay.

  // --- Emerald Accents (FitCache Primary Core) ---
  static const Color emeraldPrimary = Color(0xFF10B981); // Core Brand Green (#10B981)
  static const Color emeraldLight = Color(0xFF34D399);   // Accent Mint Green
  static const Color emeraldDark = Color(0xFF047857);    // Deep Forest Green
  static const Color emeraldSoftBg = Color(0xFFECFDF5);  // Very Light Emerald Tint for tags/chips

  // --- Light Theme Colors ---
  static const Color lightBg = Color(0xFFF8FAF8);           // Soft Off-White/Greenish-Grey Background
  static const Color lightSurface = Color(0xFFFFFFFF);      // Pure White for Cards
  static const Color lightCardShadow = Color(0x060F172A);   // Subtle Ambient Slate Shadow (Opacity 3-4%)
  static const Color lightOutline = Color(0xFFE5E7EB);      // Premium soft border outline (#E5E7EB)
  static const Color lightTextPrimary = Color(0xFF111827);  // Deep Slate Near-Black Text (#111827)
  static const Color lightTextSecondary = Color(0xFF475569); // Slate Grey Subtitles
  static const Color lightTextTertiary = Color(0xFF94A3B8);  // Soft Muted Grey Hint

  // --- Dark Theme Colors (Premium Slate-Emerald, Clean Muted Slate, NO NEON) ---
  static const Color darkBg = Color(0xFF0E1118);           // Refined Charcoal-Slate Obsidian Background
  static const Color darkSurface = Color(0xFF161B26);      // Sleek Charcoal Card Surface
  static const Color darkCardShadow = Color(0x3F000000);   // Darker Ambient Shadow
  static const Color darkOutline = Color(0xFF222B3C);      // Subtle border lines
  static const Color darkTextPrimary = Color(0xFFF3F4F6);  // Soft White Text
  static const Color darkTextSecondary = Color(0xFF9CA3AF); // Muted Grey Subtitles
  static const Color darkTextTertiary = Color(0xFF6B7280);  // Soft Muted Grey Hint

  // --- Functional Alert Colors ---
  static const Color error = Color(0xFFEF4444);             // High-contrast Warning Red
  static const Color errorSoftBg = Color(0xFFFEE2E2);       // Light red alert background
  static const Color info = Color(0xFF3B82F6);              // Info/Link Blue
  static const Color infoSoftBg = Color(0xFFDBEAFE);        // Soft blue background
  static const Color success = Color(0xFF10B981);           // Success Emerald
  static const Color warning = Color(0xFFF59E0B);           // Alert Amber
}
