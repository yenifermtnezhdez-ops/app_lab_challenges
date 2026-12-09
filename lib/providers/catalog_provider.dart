
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/cache_service.dart';
import '../services/catalog_service.dart';

enum CatalogStatus {
  loading,
  success,
  empty,
  error,
}

class CatalogProvider extends ChangeNotifier {
  final CatalogService _catalogService;
  final CacheService _cacheService;
  final bool _ownsCatalogService;

  CatalogProvider({
    CatalogService? catalogService,
    CacheService? cacheService,
  })  : _catalogService = catalogService ?? CatalogService(),
        _cacheService = cacheService ?? CacheService(),
        _ownsCatalogService = catalogService == null;

  CatalogStatus _status = CatalogStatus.loading;

  List<ProductModel> _products = [];
  List<String> _categories = [];

  String? _errorMessage;

  String _searchQuery = '';
  String? _selectedCategory;

  static const int _limit = 20;

  int _skip = 0;
  int _total = 0;

  bool _isLoadingMore = false;
  bool _isOffline = false;
  bool _hasCurrentData = false;

  DateTime? _lastUpdated;

  Timer? _debounce;
  int _requestId = 0;

  String? _activeCacheKey;

  CatalogStatus get status => _status;
  List<ProductModel> get products => List.unmodifiable(_products);
  List<String> get categories => List.unmodifiable(_categories);

  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;

  int get total => _total;

  bool get isLoadingMore => _isLoadingMore;
  bool get isOffline => _isOffline;
  DateTime? get lastUpdated => _lastUpdated;

  bool get hasMore =>
      _status == CatalogStatus.success &&
      !_isLoadingMore &&
      _skip < _total;

  String get _currentCacheKey {
    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim().toLowerCase();
      return 'catalog_search_${Uri.encodeComponent(query)}';
    }

    if (_selectedCategory != null) {
      return 'catalog_category_${Uri.encodeComponent(_selectedCategory!)}';
    }

    return 'catalog_all';
  }

  Map<String, dynamic> _productToJson(ProductModel product) {
    return {
      'id': product.id,
      'title': product.title,
      'description': product.description,
      'category': product.category,
      'price': product.price,
      'rating': product.rating,
      'thumbnail': product.thumbnail,
    };
  }

  Future<void> _saveCatalogCache(String key) async {
    try {
      final data = {
        'products': _products.map(_productToJson).toList(),
        'total': _total,
        'skip': _skip,
        'limit': _limit,
      };

      await _cacheService.saveJson(key, data);
    } catch (e) {
      debugPrint('Error guardando caché del catálogo: $e');
    }
  }

  Future<bool> _readCatalogCache(String key) async {
    try {
      final cached = await _cacheService.readJson(key);

      if (cached == null) return false;

      final data = cached['data'];

      if (data is! Map<String, dynamic>) {
        await _cacheService.removeCache(key);
        return false;
      }

      final productsJson = data['products'];

      if (productsJson is! List) {
        await _cacheService.removeCache(key);
        return false;
      }

      final cachedProducts = productsJson.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Producto almacenado inválido');
        }

        return ProductModel.fromJson(item);
      }).toList();

      final cachedDate = DateTime.tryParse(
        cached['cachedAt'] as String? ?? '',
      );

      if (cachedDate == null) {
        await _cacheService.removeCache(key);
        return false;
      }

      _products = cachedProducts;
      _total = (data['total'] as num?)?.toInt() ?? 0;
      _skip = (data['skip'] as num?)?.toInt() ?? _products.length;
      _lastUpdated = cachedDate;

      _hasCurrentData = true;
      _status = _products.isEmpty
          ? CatalogStatus.empty
          : CatalogStatus.success;

      _errorMessage = null;

      notifyListeners();

      return true;
    } catch (e) {
      debugPrint('Error leyendo caché del catálogo: $e');

      try {
        await _cacheService.removeCache(key);
      } catch (_) {
        // La caché dañada no debe detener la aplicación.
      }

      return false;
    }
  }

  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      await _applyFilters();
      return;
    }

    await _applyFilters();
  }

  Future<void> loadCategories() async {
    const cacheKey = 'catalog_categories';

    try {
      final cached = await _cacheService.readJson(cacheKey);

      if (cached != null) {
        final data = cached['data'];

        if (data is List) {
          _categories = data.cast<String>();
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error leyendo categorías guardadas: $e');
    }

    try {
      final result = await _catalogService.getCategories();

      _categories = result;

      await _cacheService.saveJson(cacheKey, result);

      notifyListeners();
    } catch (e) {
      debugPrint('No se pudieron actualizar las categorías: $e');
    }
  }

  void searchProducts(String query) {
    _searchQuery = query;

    if (query.trim().isNotEmpty) {
      _selectedCategory = null;
    }

    _debounce?.cancel();
    ++_requestId;

    _status = CatalogStatus.loading;
    _errorMessage = null;
    _isLoadingMore = false;
    _isOffline = false;

    notifyListeners();

    _debounce = Timer(
      const Duration(milliseconds: 450),
      _applyFilters,
    );
  }

  Future<void> selectCategory(String? category) async {
    _debounce?.cancel();

    _selectedCategory = category;
    _searchQuery = '';

    await _applyFilters();
  }

  Future<CatalogResult> _fetchCurrentCatalog({
    int skip = 0,
  }) {
    if (_searchQuery.trim().isNotEmpty) {
      return _catalogService.searchProducts(
        _searchQuery.trim(),
        limit: _limit,
        skip: skip,
      );
    }

    if (_selectedCategory != null) {
      return _catalogService.getProductsByCategory(
        _selectedCategory!,
        limit: _limit,
        skip: skip,
      );
    }

    return _catalogService.getProducts(
      limit: _limit,
      skip: skip,
    );
  }

  Future<void> _applyFilters() async {
    _debounce?.cancel();

    final requestId = ++_requestId;
    final cacheKey = _currentCacheKey;

    final sameQuery = _activeCacheKey == cacheKey;

    _activeCacheKey = cacheKey;

    if (!sameQuery) {
      _products = [];
      _total = 0;
      _skip = 0;
      _lastUpdated = null;
      _hasCurrentData = false;
    }

    _errorMessage = null;
    _isLoadingMore = false;
    _isOffline = false;

    if (!_hasCurrentData) {
      _status = CatalogStatus.loading;
    }

    notifyListeners();

    if (!sameQuery || !_hasCurrentData) {
      final hasCache = await _readCatalogCache(cacheKey);

      if (requestId != _requestId) return;

      if (!hasCache) {
        _hasCurrentData = false;
      }
    }

    if (requestId != _requestId) return;

    try {
      final result = await _fetchCurrentCatalog();

      if (requestId != _requestId) return;
      _products = result.products;
      _total = result.total;
      _skip = result.skip + result.products.length;

      _lastUpdated = DateTime.now();

      _hasCurrentData = true;
      _isOffline = false;
      _errorMessage = null;

      _status = _products.isEmpty
          ? CatalogStatus.empty
          : CatalogStatus.success;
      await _saveCatalogCache(cacheKey);
    } catch (e) {
      if (requestId != _requestId) return;


      if (_hasCurrentData) {
        _isOffline = true;

        _status = _products.isEmpty
            ? CatalogStatus.empty
            : CatalogStatus.success;

        _errorMessage = null;
      } else {
        _status = CatalogStatus.error;
        _isOffline = true;

        _errorMessage =
            'Sin conexión y sin datos guardados. Intenta de nuevo.';
      }
    }

    if (requestId == _requestId) {
      notifyListeners();
    }
  }


  Future<void> loadMoreProducts() async {
    if (!hasMore || _isLoadingMore) return;

    final requestId = _requestId;
    final cacheKey = _currentCacheKey;

    _isLoadingMore = true;
    _errorMessage = null;

    notifyListeners();

    try {
      final result = await _fetchCurrentCatalog(skip: _skip);

      if (requestId != _requestId) return;

      if (result.products.isEmpty) {
        _total = _products.length;
      } else {
        _products = [..._products, ...result.products];
        _total = result.total;
        _skip = result.skip + result.products.length;
      }

      _hasCurrentData = true;

      await _saveCatalogCache(cacheKey);
    } catch (e) {
      if (requestId == _requestId) {
        _isOffline = true;
        _errorMessage = 'No se pudieron cargar más productos.';
      }
    } finally {
      if (requestId == _requestId) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> retry() async {
    await _applyFilters();
  }

  Future<void> refresh() async {
    await _applyFilters();
  }

  @override
  void dispose() {
    ++_requestId;
    _debounce?.cancel();

    if (_ownsCatalogService) {
      _catalogService.dispose();
    }

    super.dispose();
  }
}
