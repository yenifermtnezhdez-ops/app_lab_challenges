import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_theme_provider.dart';

/// Toggles between light and dark themes and shows the next available mode.
class ThemeModeButton extends StatelessWidget {
  /// Creates a theme mode action for an app bar.
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppThemeProvider>(
      builder: (context, appThemeProvider, child) {
        final isDark =
            appThemeProvider.themeMode == ThemeMode.dark ||
            (appThemeProvider.themeMode == ThemeMode.system &&
                MediaQuery.platformBrightnessOf(context) == Brightness.dark);

        return IconButton(
          onPressed: () {
            appThemeProvider.setThemeMode(
              isDark ? ThemeMode.light : ThemeMode.dark,
            );
          },
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          tooltip: isDark ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro',
        );
      },
    );
  }
}
