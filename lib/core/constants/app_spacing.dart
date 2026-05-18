// app_spacing.dart
// Ei file ti app er structure ebong layouts er padding/margin control kore.
// Pixel-perfect alignment and bento grids er jonno 8px and fluid rules ekhane deya holo.

class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;              // Extra small (gap, chip paddings)
  static const double base = 8.0;            // Standard baseline element distance
  static const double sm = 12.0;             // Small (cards inner details)
  static const double md = 24.0;             // Medium (default card padding, margins)
  static const double lg = 48.0;             // Large (screen header spacings)
  static const double xl = 64.0;             // Extra large (sign-in layout breaks)
  
  static const double marginMobile = 20.0;   // Default margin on mobile edges
  static const double marginDesktop = 40.0;  // Default margin on larger widths
  static const double gutter = 16.0;         // Grid spacing
}
