
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product_model.dart';

class CatalogResult {
  final List<ProductModel> products;
  final int total;
  final int skip;
  final int limit;

  const CatalogResult({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory CatalogResult.fromJson(Map<String, dynamic> json) {
    final productsJson = json['products'] as List<dynamic>? ?? [];

    return CatalogResult(
      products: productsJson
          .map(
            (product) => ProductModel.fromJson(
              product as Map<String, dynamic>,
            ),
          )
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
    );
  }
}

class CatalogService {
  static const String _baseUrl = 'https://dummyjson.com';

  final http.Client _client;

  CatalogService({http.Client? client})
      : _client = client ?? http.Client();

  Future<CatalogResult> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    final uri = Uri.parse('$_baseUrl/products').replace(
      queryParameters: {
        'limit': limit.toString(),
        'skip': skip.toString(),
      },
    );

    return _getCatalogResult(uri);
  }

  Future<CatalogResult> searchProducts(
    String query, {
    int limit = 20,
    int skip = 0,
  }) async {
    final uri = Uri.parse('$_baseUrl/products/search').replace(
      queryParameters: {
        'q': query,
        'limit': limit.toString(),
        'skip': skip.toString(),
      },
    );

    return _getCatalogResult(uri);
  }

  Future<CatalogResult> getProductsByCategory(
    String category, {
    int limit = 20,
    int skip = 0,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/products/category/${Uri.encodeComponent(category)}',
    ).replace(
      queryParameters: {
        'limit': limit.toString(),
        'skip': skip.toString(),
      },
    );

    return _getCatalogResult(uri);
  }

  Future<CatalogResult> _getCatalogResult(Uri uri) async {
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return CatalogResult.fromJson(data);
    }

    throw Exception(
      'Error en la solicitud: ${response.statusCode}',
    );
  }

  Future<List<String>> getCategories() async {
    final uri = Uri.parse('$_baseUrl/products/category-list');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final categoriesJson = jsonDecode(response.body) as List<dynamic>;
      return categoriesJson.cast<String>();
    }

    throw Exception(
      'Error al cargar categorías: ${response.statusCode}',
    );
  }

  void dispose() {
    _client.close();
  }
}
