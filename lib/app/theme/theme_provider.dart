import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';

/// User-selectable appearance modes supported by Adhkar Pro.
enum AppThemeMode {
  /// Follow the operating system brightness setting.
  system,

  /// Always use the warm ivory light theme.
  light,

  /// Always use the charcoal dark theme.
  dark,

  /// Always use the pure black AMOLED theme.
  amoled;

  /// Maps this mode to Flutter's [ThemeMode] for `MaterialApp`.
  ThemeMode get toThemeMode {
    switch (this) {
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
      case AppThemeMode.amoled:
        return ThemeMode.dark;
    }
  }

  /// Resolves the appropriate dark [ThemeData] variant (Dark or AMOLED).
  ThemeData get darkThemeData =>
      this == AppThemeMode.amoled ? AppTheme.amoled() : AppTheme.dark();

  /// Human-readable Arabic label for settings controls.
  String get labelAr {
    switch (this) {
      case AppThemeMode.system:
        return 'النظام';
      case AppThemeMode.light:
        return 'فاتح';
      case AppThemeMode.dark:
        return 'داكن';
      case AppThemeMode.amoled:
        return 'AMOLED';
    }
  }
}

/// Storage key used to persist the user's theme mode preference.
const String _kThemeModePrefsKey = 'adhkar_pro_theme_mode';

/// Provides a [SharedPreferences] instance.
///
/// Override this provider inside `ProviderScope` in `main.dart` with an
/// already-initialized instance for synchronous boot-time reads.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'Override sharedPreferencesProvider in ProviderScope.',
  ),
);

/// Manages and persists the active [AppThemeMode].
class ThemeModeNotifier extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString(_kThemeModePrefsKey);
    return AppThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => AppThemeMode.light,
    );
  }

  /// Updates the active theme mode and persists it locally.
  Future<void> setThemeMode(AppThemeMode mode) async {
    if (state == mode) {
      return;
    }
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kThemeModePrefsKey, mode.name);
  }
}

/// Global Riverpod provider exposing the persisted [AppThemeMode].
final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, AppThemeMode>(ThemeModeNotifier.new);
