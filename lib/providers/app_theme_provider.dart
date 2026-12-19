import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores the user's preferred application theme.
class AppThemeProvider extends ChangeNotifier {
  static const String _preferenceKey = 'marketlab_theme_mode';

  ThemeMode _themeMode = ThemeMode.system;
  int _changeVersion = 0;
  bool _disposed = false;

  /// Creates the provider and restores the previously selected theme.
  AppThemeProvider() {
    initialized = _loadSavedTheme();
  }

  /// Completes when the saved theme preference has been restored.
  late final Future<void> initialized;

  /// The currently selected theme mode.
  ThemeMode get themeMode => _themeMode;

  Future<void> _loadSavedTheme() async {
    final changeVersion = _changeVersion;

    try {
      final preferences = await SharedPreferences.getInstance();
      final savedMode = preferences.getString(_preferenceKey);
      final themeMode = switch (savedMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

      if (_disposed || changeVersion != _changeVersion) return;

      _themeMode = themeMode;
      notifyListeners();
    } catch (error) {
      debugPrint('No se pudo restaurar el tema guardado: $error');
    }
  }

  /// Updates the theme and persists the selection for the next launch.
  Future<void> setThemeMode(ThemeMode themeMode) async {
    if (_disposed || _themeMode == themeMode) return;

    ++_changeVersion;
    _themeMode = themeMode;
    notifyListeners();

    try {
      final preferences = await SharedPreferences.getInstance();
      final value = switch (themeMode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
      await preferences.setString(_preferenceKey, value);
    } catch (error) {
      debugPrint('No se pudo guardar la preferencia de tema: $error');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
