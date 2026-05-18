// app_durations.dart
// Micro-interaction ebong page transition timings centralize korar file.
// App er shob screen animation jate ek e speed and timing framework follow kore.

class AppDurations {
  AppDurations._();

  static const Duration fast = Duration(milliseconds: 150);      // Button ripple, scale taps
  static const Duration medium = Duration(milliseconds: 300);    // Card entry, modal popup sheets
  static const Duration slow = Duration(milliseconds: 500);      // Large graphs transitions, splash entries
  static const Duration staggeredStep = Duration(milliseconds: 50); // Delay between list items
}
