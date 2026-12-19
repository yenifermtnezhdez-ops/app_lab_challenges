import 'package:flutter/material.dart';

/// MarketLab's shared light and dark Material 3 themes.
class AppTheme {
  static const Color _brand = Color(0xFF145C4B);
  static const Color _mint = Color(0xFFD9F0E8);
  static const Color _lightSurface = Color(0xFFF7F9F8);
  static const Color _lightText = Color(0xFF202B27);
  static const Color _lightBorder = Color(0xFFE6ECE9);
  static const Color ratingAccent = Color(0xFFD49A33);
  static const Color promoForest = Color(0xFF16493B);
  static const Color promoDeepForest = Color(0xFF092A22);

  static ThemeData get light => _createTheme(Brightness.light);

  static ThemeData get dark => _createTheme(Brightness.dark);

  static ThemeData _createTheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: _brand,
          brightness: brightness,
          primary: isLight ? _brand : const Color(0xFF91CBB6),
          onPrimary: isLight ? Colors.white : const Color(0xFF12372B),
          secondary: isLight ? _mint : const Color(0xFFB7DCCF),
          onSecondary: isLight ? _lightText : const Color(0xFF20352C),
          surface: isLight ? _lightSurface : const Color(0xFF111915),
          onSurface: isLight ? _lightText : const Color(0xFFEAF2EE),
          onSurfaceVariant: isLight
              ? const Color(0xFF5F6C66)
              : const Color(0xFFB1BDB7),
        ).copyWith(
          surfaceContainerLowest: isLight
              ? Colors.white
              : const Color(0xFF111915),
          surfaceContainerLow: isLight ? Colors.white : const Color(0xFF1B2420),
          surfaceContainerHighest: isLight
              ? const Color(0xFFF0F5F2)
              : const Color(0xFF2A3530),
          outlineVariant: isLight ? _lightBorder : const Color(0xFF3B4942),
        );
    final foreground = colorScheme.onSurface;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: foreground,
        titleTextStyle: TextStyle(
          color: foreground,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        color: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shadowColor: colorScheme.shadow.withValues(
          alpha: isLight ? 0.06 : 0.18,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.16),
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            color: states.contains(WidgetState.selected)
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          );
        }),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: colorScheme.primary,
        textColor: colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerColor: colorScheme.outlineVariant,
    );
  }
}
