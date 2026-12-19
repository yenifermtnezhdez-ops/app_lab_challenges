import 'package:app_lab_challenges/models/product_model.dart';
import 'package:app_lab_challenges/providers/app_theme_provider.dart';
import 'package:app_lab_challenges/providers/cart_provider.dart';
import 'package:app_lab_challenges/screens/product_detail_screen.dart';
import 'package:app_lab_challenges/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('el detalle muestra precio y agrega el producto al carrito', (
    tester,
  ) async {
    const product = ProductModel(
      id: 10,
      title: 'Silla decorativa',
      description: 'Silla de prueba para sala.',
      category: 'furniture',
      price: 59.99,
      rating: 4.8,
      thumbnail: '',
    );
    final themeProvider = AppThemeProvider();
    final cartProvider = CartProvider();
    addTearDown(themeProvider.dispose);
    addTearDown(cartProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider.value(value: cartProvider),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const ProductDetailScreen(product: product),
        ),
      ),
    );

    expect(find.text('USD 59.99'), findsOneWidget);
    expect(find.text('MUEBLES'), findsOneWidget);

    await tester.tap(find.text('Agregar al carrito'));
    await tester.pump();

    expect(cartProvider.itemCount, 1);
    expect(find.text('Silla decorativa se agregó al carrito.'), findsOneWidget);
  });

  testWidgets('permite seleccionar otras imágenes del producto', (
    tester,
  ) async {
    const productWithGallery = ProductModel(
      id: 11,
      title: 'Silla con galería',
      description: 'Silla de prueba.',
      category: 'furniture',
      price: 59.99,
      rating: 4.8,
      thumbnail: 'https://example.com/chair-1.jpg',
      images: [
        'https://example.com/chair-1.jpg',
        'https://example.com/chair-2.jpg',
        'https://example.com/chair-3.jpg',
      ],
    );
    final themeProvider = AppThemeProvider();
    final cartProvider = CartProvider();
    addTearDown(themeProvider.dispose);
    addTearDown(cartProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider.value(value: cartProvider),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const ProductDetailScreen(product: productWithGallery),
        ),
      ),
    );

    expect(find.text('1 / 3'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('product-image-thumbnail-1')));
    await tester.pump();

    expect(find.text('2 / 3'), findsOneWidget);
  });
}
