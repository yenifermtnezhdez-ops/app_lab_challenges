import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product_model.dart';

/// Contains a paginated result returned by the product catalog API.
class CatalogResult {
  final List<ProductModel> products;
  final int total;
  final int skip;
  final int limit;

  /// Creates a catalog result with its pagination metadata.
  const CatalogResult({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  /// Creates a catalog result from the API JSON response.
  factory CatalogResult.fromJson(Map<String, dynamic> json) {
    final productsJson = json['products'] as List<dynamic>? ?? [];

    return CatalogResult(
      products: productsJson
          .map(
            (product) => ProductModel.fromJson(product as Map<String, dynamic>),
          )
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Handles HTTP requests to the DummyJSON product API.
class CatalogService {
  static const String _baseUrl = 'https://dummyjson.com';

  final http.Client _client;
  final int _delay;

  /// Creates a catalog service with an optional HTTP client and delay.
  CatalogService({http.Client? client, this._delay = 1500})
    : _client = client ?? http.Client();

  Map<String, String> _queryParameters({int? limit, int? skip, String? query}) {
    return {
      if (limit != null) 'limit': limit.toString(),
      if (skip != null) 'skip': skip.toString(),
      'q': ?query,
      if (_delay > 0) 'delay': _delay.toString(),
    };
  }

  /// Retrieves a paginated list of products.
  Future<CatalogResult> getProducts({int limit = 20, int skip = 0}) async {
    final uri = Uri.parse('$_baseUrl/products').replace(
      queryParameters: _queryParameters(limit: limit, skip: skip),
    );

    return _getCatalogResult(uri);
  }

  /// Searches for products matching the provided query.
  Future<CatalogResult> searchProducts(
    String query, {
    int limit = 20,
    int skip = 0,
  }) async {
    final uri = Uri.parse('$_baseUrl/products/search').replace(
      queryParameters: _queryParameters(query: query, limit: limit, skip: skip),
    );

    return _getCatalogResult(uri);
  }

  /// Retrieves products belonging to the specified category.
  Future<CatalogResult> getProductsByCategory(
    String category, {
    int limit = 20,
    int skip = 0,
  }) async {
    final uri =
        Uri.parse(
          '$_baseUrl/products/category/${Uri.encodeComponent(category)}',
        ).replace(
          queryParameters: _queryParameters(limit: limit, skip: skip),
        );

    return _getCatalogResult(uri);
  }

  Future<CatalogResult> _getCatalogResult(Uri uri) async {
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return CatalogResult.fromJson(data);
    }

    throw Exception('Error en la solicitud: ${response.statusCode}');
  }

  /// Retrieves the available product categories.
  Future<List<String>> getCategories() async {
    final uri = Uri.parse('$_baseUrl/products/category-list')
        .replace(queryParameters: {if (_delay > 0) 'delay': _delay.toString()});

    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final categoriesJson = jsonDecode(response.body) as List<dynamic>;
      return categoriesJson.cast<String>();
    }

    throw Exception('Error al cargar categorías: ${response.statusCode}');
  }

  /// Releases the resources used by the HTTP client.
  void dispose() {
    _client.close();
  }
}
