import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/cache_service.dart';
import '../services/catalog_service.dart';

/// Defines the possible states of the product catalog.
enum CatalogStatus { loading, success, empty, error }

/// Manages catalog data, filters, pagination, and offline caching.
class CatalogProvider extends ChangeNotifier {
  final CatalogService _catalogService;
  final CacheService _cacheService;
  final bool _ownsCatalogService;

  /// Creates a catalog provider with optional service dependencies.
  ///
  /// Default service instances are created when dependencies are not provided.
  CatalogProvider({CatalogService? catalogService, CacheService? cacheService})
    : _catalogService = catalogService ?? CatalogService(),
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
  String? _loadMoreErrorMessage;

  DateTime? _lastUpdated;

  Timer? _debounce;

  int _requestId = 0;
  int _categoriesRequestId = 0;

  bool _disposed = false;

  String? _activeCacheKey;

  /// Returns the current catalog state.
  CatalogStatus get status => _status;

  /// Returns an unmodifiable list of the currently loaded products.
  List<ProductModel> get products => List.unmodifiable(_products);

  /// Returns an unmodifiable list of available product categories.
  List<String> get categories => List.unmodifiable(_categories);

  /// Returns the current catalog error message, if any.
  String? get errorMessage => _errorMessage;

  /// Returns the current search query.
  String get searchQuery => _searchQuery;

  /// Returns the selected category, or null when no category is selected.
  String? get selectedCategory => _selectedCategory;

  /// Returns the total number of products available for the current filter.
  int get total => _total;

  /// Indicates whether additional products are currently being loaded.
  bool get isLoadingMore => _isLoadingMore;

  /// Returns an error shown with the next-page retry control, if any.
  String? get loadMoreErrorMessage => _loadMoreErrorMessage;

  /// Indicates whether the catalog is currently using offline data.
  bool get isOffline => _isOffline;

  /// Returns the date and time when the catalog was last updated.
  DateTime? get lastUpdated => _lastUpdated;

  /// Indicates whether more products can be loaded.
  bool get hasMore =>
      _status == CatalogStatus.success && !_isLoadingMore && _skip < _total;

  void _notifyIfActive() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  bool _isCurrentRequest(int requestId) {
    return !_disposed && requestId == _requestId;
  }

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
      'images': product.images,
    };
  }

  Future<void> _saveCatalogCache(String key) async {
    if (_disposed) return;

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

  Future<bool> _readCatalogCache(String key, {required int requestId}) async {
    if (!_isCurrentRequest(requestId)) return false;

    try {
      final cached = await _cacheService.readJson(key);

      if (!_isCurrentRequest(requestId)) return false;

      if (cached == null) return false;

      final data = cached['data'];

      if (data is! Map<String, dynamic>) {
        await _cacheService.removeCache(key);
        return false;
      }

      if (!_isCurrentRequest(requestId)) return false;

      final productsJson = data['products'];

      if (productsJson is! List) {
        await _cacheService.removeCache(key);
        return false;
      }

      final cachedProducts = productsJson.map((item) {
        if (item is! Map) {
          throw const FormatException('Producto almacenado inválido');
        }

        return ProductModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();

      final cachedDate = DateTime.tryParse(cached['cachedAt'] as String? ?? '');

      if (cachedDate == null) {
        await _cacheService.removeCache(key);
        return false;
      }

      if (!_isCurrentRequest(requestId)) return false;

      _products = cachedProducts;

      _total = (data['total'] as num?)?.toInt() ?? 0;

      _skip = (data['skip'] as num?)?.toInt() ?? _products.length;

      _lastUpdated = cachedDate;

      _hasCurrentData = true;

      _status = _products.isEmpty ? CatalogStatus.empty : CatalogStatus.success;

      _errorMessage = null;
      _isOffline = false;

      return true;
    } catch (e) {
      debugPrint('Error leyendo caché del catálogo: $e');

      if (_isCurrentRequest(requestId)) {
        try {
          await _cacheService.removeCache(key);
        } catch (_) {
          // A corrupted cache entry must not prevent the app from running.
        }
      }

      return false;
    }
  }

  /// Loads products using the currently selected search or category filters.
  Future<void> loadProducts({bool refresh = false}) async {
    if (_disposed) return;

    await _applyFilters();
  }

  /// Loads product categories from the cache and refreshes them from the API.
  Future<void> loadCategories() async {
    if (_disposed) return;

    const cacheKey = 'catalog_categories';

    final requestId = ++_categoriesRequestId;

    bool isCurrent() {
      return !_disposed && requestId == _categoriesRequestId;
    }

    try {
      final cached = await _cacheService.readJson(cacheKey);

      if (!isCurrent()) return;

      if (cached != null) {
        final data = cached['data'];

        if (data is List && data.every((item) => item is String)) {
          _categories = List<String>.from(data);

          _notifyIfActive();
        }
      }
    } catch (e) {
      debugPrint('Error leyendo categorías guardadas: $e');
    }

    if (!isCurrent()) return;

    try {
      final result = await _catalogService.getCategories();

      if (!isCurrent()) return;

      _categories = result;

      _notifyIfActive();

      await _cacheService.saveJson(cacheKey, result);
    } catch (e) {
      debugPrint('No se pudieron actualizar las categorías: $e');
    }
  }

  /// Updates the search query and schedules a debounced catalog request.
  void searchProducts(String query) {
    if (_disposed) return;

    _searchQuery = query;

    if (query.trim().isNotEmpty) {
      _selectedCategory = null;
    }

    _debounce?.cancel();

    ++_requestId;

    _status = CatalogStatus.loading;
    _errorMessage = null;
    _loadMoreErrorMessage = null;
    _isLoadingMore = false;
    _isOffline = false;

    _notifyIfActive();

    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!_disposed) {
        _applyFilters();
      }
    });
  }

  /// Selects a category and reloads the catalog without a search query.
  Future<void> selectCategory(String? category) async {
    if (_disposed) return;

    _debounce?.cancel();
    _debounce = null;

    _selectedCategory = category;
    _searchQuery = '';

    await _applyFilters();
  }

  Future<CatalogResult> _fetchCurrentCatalog({int skip = 0}) {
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

    return _catalogService.getProducts(limit: _limit, skip: skip);
  }

  Future<void> _applyFilters() async {
    if (_disposed) return;

    _debounce?.cancel();
    _debounce = null;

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

    if (!sameQuery || !_hasCurrentData) {
      _status = CatalogStatus.loading;
    }

    _notifyIfActive();

    if (!sameQuery || !_hasCurrentData) {
      final hasCache = await _readCatalogCache(cacheKey, requestId: requestId);

      if (!_isCurrentRequest(requestId)) return;

      if (hasCache) {
        _notifyIfActive();
      } else {
        _hasCurrentData = false;
      }
    }

    if (!_isCurrentRequest(requestId)) return;

    try {
      final result = await _fetchCurrentCatalog();

      if (!_isCurrentRequest(requestId)) return;

      _products = result.products;

      _total = result.total;

      _skip = result.skip + result.products.length;

      _lastUpdated = DateTime.now();

      _hasCurrentData = true;
      _isOffline = false;
      _errorMessage = null;

      _status = _products.isEmpty ? CatalogStatus.empty : CatalogStatus.success;

      await _saveCatalogCache(cacheKey);
    } catch (e) {
      if (!_isCurrentRequest(requestId)) return;

      debugPrint('Error cargando catálogo: $e');

      if (_hasCurrentData) {
        _isOffline = e is CatalogServiceException && e.isConnectionError;

        _status = _products.isEmpty
            ? CatalogStatus.empty
            : CatalogStatus.success;

        _errorMessage = e is CatalogServiceException
            ? 'No se pudo actualizar el catálogo. ${e.message} Se muestran los datos disponibles.'
            : 'No se pudo actualizar el catálogo. Se muestran los datos disponibles.';
      } else {
        _status = CatalogStatus.error;
        _isOffline = e is CatalogServiceException && e.isConnectionError;
        _errorMessage = e is CatalogServiceException
            ? e.message
            : 'No se pudo cargar el catálogo. Inténtalo de nuevo.';
      }
    }

    if (_isCurrentRequest(requestId)) {
      _notifyIfActive();
    }
  }

  /// Loads the next page of products when more results are available.
  Future<void> loadMoreProducts() async {
    if (_disposed || !hasMore || _isLoadingMore) return;

    final requestId = _requestId;
    final cacheKey = _currentCacheKey;

    _isLoadingMore = true;
    _errorMessage = null;

    _notifyIfActive();

    try {
      final result = await _fetchCurrentCatalog(skip: _skip);

      if (!_isCurrentRequest(requestId)) return;

      if (result.products.isEmpty) {
        _total = _products.length;
      } else {
        _products = [..._products, ...result.products];

        _total = result.total;

        _skip = result.skip + result.products.length;
      }

      _hasCurrentData = true;
      _isOffline = false;
      _loadMoreErrorMessage = null;

      await _saveCatalogCache(cacheKey);
    } catch (e) {
      if (_isCurrentRequest(requestId)) {
        _isOffline = e is CatalogServiceException && e.isConnectionError;
        _loadMoreErrorMessage = e is CatalogServiceException
            ? e.message
            : 'No se pudieron cargar más productos. Inténtalo de nuevo.';
      }
    } finally {
      if (_isCurrentRequest(requestId)) {
        _isLoadingMore = false;

        _notifyIfActive();
      }
    }
  }

  /// Retries loading the catalog with the current filters.
  Future<void> retry() async {
    if (_disposed) return;

    await _applyFilters();
  }

  /// Refreshes the catalog using the current filters.
  Future<void> refresh() async {
    if (_disposed) return;

    await _applyFilters();
  }

  @override
  void dispose() {
    if (_disposed) return;

    _disposed = true;

    ++_requestId;
    ++_categoriesRequestId;

    _debounce?.cancel();
    _debounce = null;

    if (_ownsCatalogService) {
      _catalogService.dispose();
    }

    super.dispose();
  }
}
