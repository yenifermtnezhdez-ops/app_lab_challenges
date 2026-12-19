import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_lab_challenges/providers/catalog_provider.dart';
import 'package:app_lab_challenges/services/catalog_service.dart';

Map<String, dynamic> productJson({
  int id = 1,
  String title = 'Producto de prueba',
  String category = 'beauty',
  List<String> images = const [],
}) {
  return {
    'id': id,
    'title': title,
    'description': 'Descripción del producto',
    'category': category,
    'price': 10.0,
    'rating': 4.5,
    'thumbnail': 'https://example.com/product.jpg',
    'images': images,
  };
}

Map<String, dynamic> catalogJson({
  List<Map<String, dynamic>>? products,
  int total = 1,
  int skip = 0,
  int limit = 20,
}) {
  return {
    'products': products ?? [productJson()],
    'total': total,
    'skip': skip,
    'limit': limit,
  };
}

http.Response jsonResponse(Map<String, dynamic> data) {
  return http.Response(
    jsonEncode(data),
    200,
    headers: {'content-type': 'application/json'},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CatalogProvider', () {
    test('Carga productos y cambia a estado success', () async {
      final client = MockClient((request) async {
        if (request.url.path.endsWith('/products/category-list')) {
          return http.Response(jsonEncode(['beauty', 'furniture']), 200);
        }

        return jsonResponse(catalogJson());
      });

      final service = CatalogService(client: client);
      final provider = CatalogProvider(catalogService: service);

      await provider.loadProducts();

      expect(provider.status, CatalogStatus.success);
      expect(provider.products, hasLength(1));
      expect(provider.products.first.title, 'Producto de prueba');
      expect(provider.isOffline, false);

      provider.dispose();
      service.dispose();
    });

    test('conserva las imágenes de producto en la caché local', () async {
      final images = [
        'https://example.com/product-1.jpg',
        'https://example.com/product-2.jpg',
      ];
      final initialService = CatalogService(
        client: MockClient(
          (request) async => jsonResponse(
            catalogJson(products: [productJson(images: images)]),
          ),
        ),
      );
      final initialProvider = CatalogProvider(catalogService: initialService);

      await initialProvider.loadProducts();
      initialProvider.dispose();
      initialService.dispose();

      final offlineService = CatalogService(
        client: MockClient((request) async => http.Response('Error', 500)),
      );
      final offlineProvider = CatalogProvider(catalogService: offlineService);

      await offlineProvider.loadProducts();

      expect(offlineProvider.status, CatalogStatus.success);
      expect(offlineProvider.products.single.images, images);

      offlineProvider.dispose();
      offlineService.dispose();
    });

    test('Carga la siguiente página de productos', () async {
      final client = MockClient((request) async {
        final skip =
            int.tryParse(request.url.queryParameters['skip'] ?? '0') ?? 0;

        if (skip == 0) {
          return jsonResponse(
            catalogJson(
              products: [productJson(id: 1, title: 'Producto 1')],
              total: 2,
              skip: 0,
            ),
          );
        }

        return jsonResponse(
          catalogJson(
            products: [productJson(id: 2, title: 'Producto 2')],
            total: 2,
            skip: 1,
          ),
        );
      });

      final service = CatalogService(client: client);
      final provider = CatalogProvider(catalogService: service);

      await provider.loadProducts();

      expect(provider.products, hasLength(1));

      await provider.loadMoreProducts();

      expect(provider.products, hasLength(2));
      expect(provider.products[0].id, 1);
      expect(provider.products[1].id, 2);

      provider.dispose();
      service.dispose();
    });

    test('Muestra estado empty cuando no hay productos', () async {
      final client = MockClient((request) async {
        return jsonResponse(catalogJson(products: [], total: 0));
      });

      final service = CatalogService(client: client);
      final provider = CatalogProvider(catalogService: service);

      await provider.loadProducts();

      expect(provider.status, CatalogStatus.empty);
      expect(provider.products, isEmpty);

      provider.dispose();
      service.dispose();
    });

    test('Muestra estado error cuando falla la API', () async {
      final client = MockClient((request) async {
        return http.Response('Error del servidor', 500);
      });

      final service = CatalogService(client: client);
      final provider = CatalogProvider(catalogService: service);

      await provider.loadProducts();

      expect(provider.status, CatalogStatus.error);
      expect(provider.products, isEmpty);
      expect(provider.isOffline, false);
      expect(provider.errorMessage, isNotEmpty);

      provider.dispose();
      service.dispose();
    });

    test('conserva los datos y avisa si falla su actualización', () async {
      var requestCount = 0;
      final client = MockClient((request) async {
        requestCount++;

        if (requestCount == 1) {
          return http.Response(
            jsonEncode(catalogJson(products: [productJson(id: 1)], total: 1)),
            200,
          );
        }

        return http.Response('Error del servidor', 500);
      });

      final service = CatalogService(client: client);
      final provider = CatalogProvider(catalogService: service);

      await provider.loadProducts();
      await provider.refresh();

      expect(provider.status, CatalogStatus.success);
      expect(provider.products, hasLength(1));
      expect(provider.isOffline, false);
      expect(provider.errorMessage, contains('datos disponibles'));
      expect(provider.errorMessage, contains('500'));

      provider.dispose();
      service.dispose();
    });

    test('Aplica el filtro por categoría', () async {
      String? requestedPath;

      final client = MockClient((request) async {
        requestedPath = request.url.path;

        return jsonResponse(
          catalogJson(
            products: [
              productJson(
                id: 2,
                title: 'Mueble de prueba',
                category: 'furniture',
              ),
            ],
          ),
        );
      });

      final service = CatalogService(client: client);
      final provider = CatalogProvider(catalogService: service);

      await provider.selectCategory('furniture');

      expect(requestedPath, contains('/products/category/furniture'));
      expect(provider.products, hasLength(1));
      expect(provider.products.first.category, 'furniture');
      expect(provider.status, CatalogStatus.success);

      provider.dispose();
      service.dispose();
    });

    test('Aplica la búsqueda después del debounce', () async {
      String? requestedPath;

      final client = MockClient((request) async {
        requestedPath = request.url.path;

        return jsonResponse(
          catalogJson(
            products: [
              productJson(
                id: 3,
                title: 'Laptop de prueba',
                category: 'laptops',
              ),
            ],
          ),
        );
      });

      final service = CatalogService(client: client);
      final provider = CatalogProvider(catalogService: service);

      provider.searchProducts('laptop');

      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(requestedPath, contains('/products/search'));
      expect(provider.products, hasLength(1));
      expect(provider.products.first.title, 'Laptop de prueba');

      provider.dispose();
      service.dispose();
    });
  });
}
