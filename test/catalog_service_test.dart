
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:app_lab_challenges/providers/catalog_provider.dart';
import 'package:app_lab_challenges/services/catalog_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> catalogJson({
  List<Map<String, dynamic>> products = const [],
  int total = 0,
  int skip = 0,
  int limit = 20,
}) {
  return {
    'products': products,
    'total': total,
    'skip': skip,
    'limit': limit,
  };
}

Map<String, dynamic> productJson(int id) {
  return {
    'id': id,
    'title': 'Producto $id',
    'description': 'Descripción del producto $id',
    'category': 'smartphones',
    'price': 100,
    'rating': 4.5,
    'thumbnail': 'https://example.com/product.jpg',
  };
}

void main() {
    TestWidgetsFlutterBinding.ensureInitialized();

setUp(() {
  SharedPreferences.setMockInitialValues({});
});
  group('CatalogProvider', () {
    late CatalogService service;
    late CatalogProvider provider;

    tearDown(() {
      provider.dispose();
      service.dispose();
    });

    test('Carga productos y cambia a estado success', () async {
      service = CatalogService(
        client: MockClient((request) async {
          return http.Response(
            jsonEncode(
              catalogJson(
                products: [productJson(1), productJson(2)],
                total: 2,
              ),
            ),
            200,
          );
        }),
      );

      provider = CatalogProvider(catalogService: service);

      await provider.loadProducts();

      expect(provider.status, CatalogStatus.success);
      expect(provider.products.length, 2);
      expect(provider.products.first.title, 'Producto 1');
      expect(provider.total, 2);
      expect(provider.hasMore, false);
    });

    test('Carga la siguiente página de productos', () async {
      service = CatalogService(
        client: MockClient((request) async {
          final skip =
              int.parse(request.url.queryParameters['skip'] ?? '0');

          if (skip == 0) {
            return http.Response(
              jsonEncode(
                catalogJson(
                  products: List.generate(
                    20,
                    (index) => productJson(index + 1),
                  ),
                  total: 40,
                ),
              ),
              200,
            );
          }

          expect(skip, 20);

          return http.Response(
            jsonEncode(
              catalogJson(
                products: List.generate(
                  20,
                  (index) => productJson(index + 21),
                ),
                total: 40,
                skip: 20,
              ),
            ),
            200,
          );
        }),
      );

      provider = CatalogProvider(catalogService: service);

      await provider.loadProducts();

      expect(provider.products.length, 20);
      expect(provider.hasMore, true);

      await provider.loadMoreProducts();

      expect(provider.products.length, 40);
      expect(provider.hasMore, false);
      expect(provider.products.last.id, 40);
    });

    test('Muestra estado empty cuando no hay productos', () async {
      service = CatalogService(
        client: MockClient((request) async {
          return http.Response(
            jsonEncode(catalogJson()),
            200,
          );
        }),
      );

      provider = CatalogProvider(catalogService: service);

      await provider.loadProducts();

      expect(provider.status, CatalogStatus.empty);
      expect(provider.products, isEmpty);
    });

    test('Muestra estado error cuando falla la API', () async {
      service = CatalogService(
        client: MockClient((request) async {
          return http.Response('Error del servidor', 500);
        }),
      );

      provider = CatalogProvider(catalogService: service);

      await provider.loadProducts();

      expect(provider.status, CatalogStatus.error);
      expect(provider.errorMessage, isNotNull);
    });

    test('Aplica el filtro por categoría', () async {
      service = CatalogService(
        client: MockClient((request) async {
          expect(
            request.url.path,
            '/products/category/laptops',
          );

          return http.Response(
            jsonEncode(
              catalogJson(
                products: [productJson(1)],
                total: 1,
              ),
            ),
            200,
          );
        }),
      );

      provider = CatalogProvider(catalogService: service);

      await provider.selectCategory('laptops');

      expect(provider.selectedCategory, 'laptops');
      expect(provider.searchQuery, '');
      expect(provider.status, CatalogStatus.success);
      expect(provider.products.length, 1);
    });

    test('Aplica la búsqueda después del debounce', () async {
      service = CatalogService(
        client: MockClient((request) async {
          expect(request.url.path, '/products/search');
          expect(request.url.queryParameters['q'], 'phone');

          return http.Response(
            jsonEncode(
              catalogJson(
                products: [productJson(1)],
                total: 1,
              ),
            ),
            200,
          );
        }),
      );

      provider = CatalogProvider(catalogService: service);

      provider.searchProducts('phone');

      expect(provider.status, CatalogStatus.loading);

      await Future.delayed(const Duration(milliseconds: 500));

      expect(provider.searchQuery, 'phone');
      expect(provider.status, CatalogStatus.success);
      expect(provider.products.length, 1);
    });
  });
}
