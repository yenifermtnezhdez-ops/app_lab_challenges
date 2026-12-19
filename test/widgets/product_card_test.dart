import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_lab_challenges/models/product_model.dart';
import 'package:app_lab_challenges/widgets/product_card.dart';

void main() {
  const mockProduct = ProductModel(
    id: 10,
    title: 'Audífonos Studio',
    description: 'Cancelación de ruido',
    category: 'audio',
    price: 149.99,
    rating: 4.7,
    thumbnail: '',
  );

  testWidgets('ProductCard muestra título, precio, categoría y valoración', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 250,
            height: 420,
            child: ProductCard(product: mockProduct, onTap: _emptyCallback),
          ),
        ),
      ),
    );

    expect(find.text('Audífonos Studio'), findsOneWidget);
    expect(find.text('USD 149.99'), findsOneWidget);
    expect(find.text('AUDIO'), findsOneWidget);
    expect(find.text('4.7'), findsOneWidget);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
  });

  testWidgets('ProductCard ejecuta onTap cuando se toca', (tester) async {
    var wasTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 250,
            height: 420,
            child: ProductCard(
              product: mockProduct,
              onTap: () {
                wasTapped = true;
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(ProductCard));
    await tester.pump();
    expect(wasTapped, isTrue);
  });

  testWidgets('ProductCard permite agregar al carrito desde la tarjeta', (
    tester,
  ) async {
    var wasAdded = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 250,
            height: 420,
            child: ProductCard(
              product: mockProduct,
              onTap: _emptyCallback,
              onAddToCart: () => wasAdded = true,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Agregar Audífonos Studio al carrito'));
    await tester.pump();

    expect(wasAdded, isTrue);
  });

  testWidgets('ProductCard cabe en una tarjeta compacta de móvil', (
    tester,
  ) async {
    const compactProduct = ProductModel(
      id: 11,
      title: 'Audífonos inalámbricos con cancelación de ruido',
      description: '',
      category: 'mens-clothing',
      price: 149.99,
      rating: 4.7,
      thumbnail: '',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 138,
              height: 256,
              child: ProductCard(
                product: compactProduct,
                onTap: _emptyCallback,
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}

void _emptyCallback() {}
