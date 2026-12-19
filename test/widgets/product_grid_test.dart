import 'package:app_lab_challenges/models/product_model.dart';
import 'package:app_lab_challenges/widgets/product_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const product = ProductModel(
    id: 1,
    title: 'Audífonos inalámbricos con cancelación de ruido',
    description: 'Producto de prueba',
    category: 'mobile-accessories',
    price: 99.99,
    rating: 4.5,
    thumbnail: '',
  );

  testWidgets('las tarjetas y skeletons se adaptan a distintos anchos', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final width in [320.0, 360.0, 599.0, 600.0, 900.0]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomScrollView(
              slivers: [
                ProductGrid(
                  products: List.filled(8, product),
                  onProductTap: (_) {},
                  onAddToCart: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull, reason: 'Tarjetas a $width px');

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomScrollView(slivers: [ProductGridSkeleton()]),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull, reason: 'Skeletons a $width px');
    }
  });

  testWidgets('el skeleton tolera métricas de pantalla iniciales en cero', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size.zero),
          child: const Scaffold(
            body: CustomScrollView(slivers: [ProductGridSkeleton()]),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
