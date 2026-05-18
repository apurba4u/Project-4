// app_shadows.dart
// Soft, modern, ambient shadows tint kora custom definition.
// Card abong elevation elements gulo jate screen theke canvas level a bheshe thake.

import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppShadows {
  AppShadows._();

  // --- Light Mode Ambient Shadows ---
  static const BoxShadow lightCard = BoxShadow(
    color: AppColors.lightCardShadow,
    blurRadius: 20.0,
    offset: Offset(0, 4),
    spreadRadius: 0.0,
  );

  static const BoxShadow lightButton = BoxShadow(
    color: Color(0x1F10B981), // Emerald tint shadow
    blurRadius: 12.0,
    offset: Offset(0, 4),
    spreadRadius: -2.0,
  );

  static const BoxShadow lightModal = BoxShadow(
    color: Color(0x1F0F172A),
    blurRadius: 32.0,
    offset: Offset(0, -8),
    spreadRadius: 0.0,
  );

  // --- Dark Mode Ambient Shadows ---
  static const BoxShadow darkCard = BoxShadow(
    color: AppColors.darkCardShadow,
    blurRadius: 16.0,
    offset: Offset(0, 4),
    spreadRadius: 0.0,
  );

  static const BoxShadow darkButton = BoxShadow(
    color: Color(0x3F000000),
    blurRadius: 8.0,
    offset: Offset(0, 2),
    spreadRadius: 0.0,
  );
}
