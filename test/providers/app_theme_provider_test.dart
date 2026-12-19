import 'package:app_lab_challenges/providers/app_theme_provider.dart';
import 'package:app_lab_challenges/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists and restores the selected dark theme', () async {
    final provider = AppThemeProvider();
    await provider.initialized;

    await provider.setThemeMode(ThemeMode.dark);
    provider.dispose();

    final restoredProvider = AppThemeProvider();
    addTearDown(restoredProvider.dispose);
    await restoredProvider.initialized;

    expect(restoredProvider.themeMode, ThemeMode.dark);
  });

  test('defines separate light and dark color schemes', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(
      AppTheme.light.colorScheme.primary,
      isNot(AppTheme.dark.colorScheme.primary),
    );
  });

  test('uses the approved MarketLab light palette', () {
    final scheme = AppTheme.light.colorScheme;

    expect(scheme.primary, const Color(0xFF145C4B));
    expect(scheme.secondary, const Color(0xFFD9F0E8));
    expect(scheme.surface, const Color(0xFFF7F9F8));
    expect(scheme.surfaceContainerLow, Colors.white);
    expect(scheme.onSurface, const Color(0xFF202B27));
    expect(scheme.outlineVariant, const Color(0xFFE6ECE9));
  });

  test('centralizes the rating and promotion accent colors', () {
    expect(AppTheme.ratingAccent, const Color(0xFFD49A33));
    expect(AppTheme.promoForest, const Color(0xFF16493B));
    expect(AppTheme.promoDeepForest, const Color(0xFF092A22));
  });
}
