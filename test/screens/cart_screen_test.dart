import 'package:app_lab_challenges/models/product_model.dart';
import 'package:app_lab_challenges/providers/app_theme_provider.dart';
import 'package:app_lab_challenges/providers/cart_provider.dart';
import 'package:app_lab_challenges/screens/cart_screen.dart';
import 'package:app_lab_challenges/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('el carrito conserva cantidad, total y eliminación', (
    tester,
  ) async {
    const product = ProductModel(
      id: 21,
      title: 'Bolso de prueba',
      description: '',
      category: 'womens-bags',
      price: 99.99,
      rating: 4.5,
      thumbnail: '',
    );
    final themeProvider = AppThemeProvider();
    final cartProvider = CartProvider()..addProduct(product);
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
          home: const CartScreen(onContinueShopping: _emptyCallback),
        ),
      ),
    );

    expect(find.text('1 producto en tu carrito'), findsOneWidget);
    expect(find.text(r'$99.99'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Aumentar cantidad'));
    await tester.pumpAndSettle();
    expect(cartProvider.itemCount, 2);
    expect(find.text(r'$199.98'), findsOneWidget);

    await tester.tap(find.byTooltip('Disminuir cantidad'));
    await tester.pumpAndSettle();
    expect(cartProvider.itemCount, 1);
    expect(find.text(r'$99.99'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Eliminar producto'));
    await tester.pumpAndSettle();
    expect(find.text('Tu carrito está vacío'), findsOneWidget);
  });

  testWidgets('la compra de demostración confirma y vacía el carrito', (
    tester,
  ) async {
    const product = ProductModel(
      id: 22,
      title: 'Taza de prueba',
      description: '',
      category: 'kitchen',
      price: 14.50,
      rating: 4.5,
      thumbnail: '',
    );
    final themeProvider = AppThemeProvider();
    final cartProvider = CartProvider()..addProduct(product);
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
          home: const CartScreen(),
        ),
      ),
    );

    await tester.tap(find.text('Continuar compra'));
    await tester.pumpAndSettle();

    expect(find.text('¡Tu pedido va en camino!'), findsOneWidget);
    expect(find.text('Compra simulada'), findsOneWidget);
    expect(find.textContaining('no se realizó ningún pago'), findsOneWidget);
    expect(find.text(r'$14.50'), findsOneWidget);
    expect(cartProvider.isEmpty, isTrue);
  });
}

void _emptyCallback() {}
