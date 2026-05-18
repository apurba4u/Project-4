// app_radius.dart
// App er shob container, button abong card er shape er border radius token.
// Design language rounded system follow kore, jate UI seamless/smooth dekhay.

import 'package:flutter/material.dart';

class AppRadius {
  AppRadius._();

  static const double sm = 4.0;             // Chips and micro-details
  static const double base = 8.0;           // Input fields, small action buttons
  static const double md = 12.0;            // Alert boxes, filter items
  static const double lg = 16.0;            // Standard metric tiles and bento boxes
  static const double xl = 24.0;            // Modals, large bottom sheets
  static const double full = 9999.0;        // Fully pill-shaped action triggers

  // --- Reusable BorderRadius objects ---
  static const BorderRadius smBorder = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius baseBorder = BorderRadius.all(Radius.circular(base));
  static const BorderRadius mdBorder = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgBorder = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlBorder = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillBorder = BorderRadius.all(Radius.circular(full));
}
