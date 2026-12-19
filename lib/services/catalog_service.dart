import 'dart:async';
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

/// Describes a failure while requesting or parsing catalog data.
class CatalogServiceException implements Exception {
  /// Human-readable explanation suitable for the application UI.
  final String message;

  /// Whether the request failed because the service could not be reached.
  final bool isConnectionError;

  /// Creates a catalog service exception.
  const CatalogServiceException(this.message, {this.isConnectionError = false});

  @override
  String toString() => message;
}

/// Handles HTTP requests to the DummyJSON product API.
class CatalogService {
  static const String _baseUrl = 'https://dummyjson.com';

  final http.Client _client;
  final Duration requestTimeout;

  /// Creates a catalog service with an optional client and request timeout.
  CatalogService({
    http.Client? client,
    this.requestTimeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  Map<String, String> _queryParameters({int? limit, int? skip, String? query}) {
    return {
      if (limit != null) 'limit': limit.toString(),
      if (skip != null) 'skip': skip.toString(),
      'q': ?query,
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
    final response = await _get(uri);
    final data = _decodeJson(response);

    if (data is! Map<String, dynamic>) {
      throw const CatalogServiceException(
        'El servicio devolvió datos de productos con un formato no válido.',
      );
    }

    return CatalogResult.fromJson(data);
  }

  /// Retrieves the available product categories.
  Future<List<String>> getCategories() async {
    final uri = Uri.parse('$_baseUrl/products/category-list');
    final response = await _get(uri);
    final categoriesJson = _decodeJson(response);

    if (categoriesJson is! List ||
        categoriesJson.any((category) => category is! String)) {
      throw const CatalogServiceException(
        'El servicio devolvió las categorías con un formato no válido.',
      );
    }

    return categoriesJson.cast<String>();
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await _client.get(uri).timeout(requestTimeout);
    } on TimeoutException {
      throw const CatalogServiceException(
        'La solicitud tardó demasiado. Comprueba tu conexión e inténtalo de nuevo.',
        isConnectionError: true,
      );
    } on http.ClientException {
      throw const CatalogServiceException(
        'No se pudo conectar con el servicio. Comprueba tu conexión e inténtalo de nuevo.',
        isConnectionError: true,
      );
    }
  }

  dynamic _decodeJson(http.Response response) {
    if (response.statusCode != 200) {
      throw CatalogServiceException(
        'El servicio no pudo completar la solicitud (código ${response.statusCode}).',
      );
    }

    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw const CatalogServiceException(
        'El servicio devolvió una respuesta que no se pudo leer.',
      );
    }
  }

  /// Releases the resources used by the HTTP client.
  void dispose() {
    _client.close();
  }
}
