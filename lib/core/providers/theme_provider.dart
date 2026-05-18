// theme_provider.dart
// App er visual mode (Light/Dark) controller.
// User choice local cache Box a state persist kore.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light) {
    _loadTheme();
  }

  static const String _boxName = 'theme_box';
  static const String _key = 'current_theme';

  Future<void> _loadTheme() async {
    try {
      final box = await Hive.openBox(_boxName);
      final savedTheme = box.get(_key) as String?;
      if (savedTheme == 'light') {
        state = ThemeMode.light;
      } else if (savedTheme == 'dark') {
        state = ThemeMode.dark;
      } else {
        state = ThemeMode.light; // App must launch in LIGHT MODE by default
      }
    } catch (_) {
      state = ThemeMode.light;
    }
  }

  Future<void> toggleTheme(bool isDark) async {
    final nextMode = isDark ? ThemeMode.dark : ThemeMode.light;
    state = nextMode;
    try {
      final box = await Hive.openBox(_boxName);
      await box.put(_key, isDark ? 'dark' : 'light');
    } catch (_) {}
  }
}
