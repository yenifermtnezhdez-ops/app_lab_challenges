import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_theme_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/cart_provider.dart';
import 'screens/catalog_screen.dart';
import 'theme/app_theme.dart';

/// Initializes and launches the MarketLab application.
void main() {
  runApp(const MarketLabApp());
}

/// Configures the application, its providers, and its visual theme.
class MarketLabApp extends StatelessWidget {
  /// Creates the root widget of the MarketLab application.
  const MarketLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CatalogProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => AppThemeProvider()),
      ],
      child: Consumer<AppThemeProvider>(
        builder: (context, appThemeProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'MarketLab',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: appThemeProvider.themeMode,
            home: const CatalogScreen(),
          );
        },
      ),
    );
  }
}
