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
            height: 300,
            child: ProductCard(product: mockProduct, onTap: _emptyCallback),
          ),
        ),
      ),
    );

    expect(find.text('Audífonos Studio'), findsOneWidget);
    expect(find.text('\$149.99'), findsOneWidget);
    expect(find.text('audio'), findsOneWidget);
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
            height: 300,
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
}

void _emptyCallback() {}
