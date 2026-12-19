import 'package:app_lab_challenges/models/product_model.dart';
import 'package:app_lab_challenges/providers/catalog_provider.dart';
import 'package:app_lab_challenges/widgets/catalog_content.dart';
import 'package:app_lab_challenges/widgets/product_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('el estado de carga muestra skeletons sin errores', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: _catalogContent(CatalogStatus.loading))),
    );

    expect(find.byType(ProductGridSkeleton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el estado vacío comunica qué puede intentar el usuario', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: _catalogContent(CatalogStatus.empty))),
    );

    expect(find.text('No encontramos productos'), findsOneWidget);
    expect(find.textContaining('Prueba otro término'), findsOneWidget);
  });

  testWidgets('el estado de error permite reintentar', (tester) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _catalogContent(
            CatalogStatus.error,
            errorMessage: 'Comprueba tu conexión.',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('No se pudo cargar el catálogo'), findsOneWidget);
    expect(find.text('Comprueba tu conexión.'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    expect(retried, isTrue);
  });
}

Widget _catalogContent(
  CatalogStatus status, {
  String? errorMessage,
  VoidCallback? onRetry,
}) {
  return CatalogContent(
    status: status,
    products: const <ProductModel>[],
    errorMessage: errorMessage,
    paginationErrorMessage: null,
    isLoadingMore: false,
    hasMore: false,
    header: const SizedBox.shrink(),
    onRefresh: () async {},
    onLoadMore: () async {},
    onProductTap: (_) {},
    onAddToCart: (_) {},
    onRetry: onRetry ?? () {},
  );
}
