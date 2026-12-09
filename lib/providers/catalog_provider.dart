
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/catalog_service.dart';

enum CatalogStatus {
  loading,
  success,
  empty,
  error,
}

class CatalogProvider extends ChangeNotifier {
  final CatalogService _catalogService;

  CatalogProvider({CatalogService? catalogService})
      : _catalogService = catalogService ?? CatalogService();

  CatalogStatus _status = CatalogStatus.loading;
  List<ProductModel> _products = [];
  List<String> _categories = [];
  String? _errorMessage;

  String _searchQuery = '';
  String? _selectedCategory;

  final int _limit = 20;
  int _skip = 0;
  int _total = 0;

  bool _isLoadingMore = false;
  Timer? _debounce;

  // Identifica la solicitud más reciente para ignorar respuestas antiguas.
  int _requestId = 0;

  CatalogStatus get status => _status;
  List<ProductModel> get products => List.unmodifiable(_products);
  List<String> get categories => List.unmodifiable(_categories);
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  int get total => _total;
  bool get isLoadingMore => _isLoadingMore;

  bool get hasMore => _products.length < _total;

  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      await _applyFilters();
      return;
    }

    final requestId = ++_requestId;

    _status = CatalogStatus.loading;
    _errorMessage = null;
    _isLoadingMore = false;
    notifyListeners();

    try {
      final result = await _catalogService.getProducts(
        limit: _limit,
        skip: 0,
      );

      if (requestId != _requestId) return;

      _updateCatalog(result);
    } catch (e) {
      if (requestId != _requestId) return;

      _status = CatalogStatus.error;
      _errorMessage = 'No se pudieron cargar los productos.';
    }

    if (requestId == _requestId) {
      notifyListeners();
    }
  }

  Future<void> loadCategories() async {
    try {
      final result = await _catalogService.getCategories();
      _categories = result;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'No se pudieron cargar las categorías.';
      notifyListeners();
    }
  }

  Future<void> loadMoreProducts() async {
    if (!hasMore ||
        _isLoadingMore ||
        _status != CatalogStatus.success) {
      return;
    }

    final requestId = _requestId;

    _isLoadingMore = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final CatalogResult result;

      if (_searchQuery.trim().isNotEmpty) {
        result = await _catalogService.searchProducts(
          _searchQuery.trim(),
          limit: _limit,
          skip: _skip,
        );
      } else if (_selectedCategory != null) {
        result = await _catalogService.getProductsByCategory(
          _selectedCategory!,
          limit: _limit,
          skip: _skip,
        );
      } else {
        result = await _catalogService.getProducts(
          limit: _limit,
          skip: _skip,
        );
      }

      if (requestId != _requestId) return;

      _products = [..._products, ...result.products];
      _total = result.total;
      _skip = result.skip + result.products.length;
    } catch (e) {
      if (requestId == _requestId) {
        _errorMessage = 'No se pudieron cargar más productos.';
      }
    } finally {
      if (requestId == _requestId) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  void searchProducts(String query) {
    _searchQuery = query;
    _debounce?.cancel();

    _debounce = Timer(
      const Duration(milliseconds: 450),
      _applyFilters,
    );
  }

  Future<void> selectCategory(String? category) async {
    _selectedCategory = category;
    await _applyFilters();
  }

  Future<void> _applyFilters() async {
    final requestId = ++_requestId;

    _status = CatalogStatus.loading;
    _errorMessage = null;
    _isLoadingMore = false;
    _skip = 0;
    notifyListeners();

    try {
      final CatalogResult result;

      if (_searchQuery.trim().isNotEmpty) {
        result = await _catalogService.searchProducts(
          _searchQuery.trim(),
          limit: _limit,
          skip: 0,
        );
      } else if (_selectedCategory != null) {
        result = await _catalogService.getProductsByCategory(
          _selectedCategory!,
          limit: _limit,
          skip: 0,
        );
      } else {
        result = await _catalogService.getProducts(
          limit: _limit,
          skip: 0,
        );
      }

      if (requestId != _requestId) return;

      _updateCatalog(result);
    } catch (e) {
      if (requestId != _requestId) return;

      _status = CatalogStatus.error;
      _errorMessage = 'No se pudieron filtrar los productos.';
    }

    if (requestId == _requestId) {
      notifyListeners();
    }
  }

  void _updateCatalog(CatalogResult result) {
    _products = result.products;
    _total = result.total;
    _skip = result.skip + result.products.length;

    _status = _products.isEmpty
        ? CatalogStatus.empty
        : CatalogStatus.success;
  }

  Future<void> retry() async {
    await _applyFilters();
  }

  Future<void> refresh() async {
    await _applyFilters();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _catalogService.dispose();
    super.dispose();
  }
}
