import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/catalog_provider.dart';
import '../providers/cart_provider.dart';
import '../utils/category_labels.dart';
import '../widgets/catalog_content.dart';
import '../widgets/catalog_header.dart';
import '../widgets/catalog_promo_banner.dart';
import '../widgets/catalog_search_field.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/offline_banner.dart';
import '../widgets/theme_mode_button.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';
import 'welcome_screen.dart';

enum _CatalogSection { home, store }

/// Displays MarketLab's home catalog and bottom-tab navigation.
class CatalogScreen extends StatefulWidget {
  /// Creates the catalog screen.
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  _CatalogSection _section = _CatalogSection.home;
  int _selectedStoreTab = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<CatalogProvider>();
      provider.loadProducts();
      provider.loadCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isStoreSection = _section == _CatalogSection.store;
    final isHomeSection = _section == _CatalogSection.home;
    final showsStoreAppBar =
        isHomeSection || (isStoreSection && _selectedStoreTab == 0);
    final transitionDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: showsStoreAppBar
          ? AppBar(
              title: isHomeSection
                  ? Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.shopping_bag_rounded,
                            color: theme.colorScheme.onSecondary,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'MarketLab',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    )
                  : Text(_selectedStoreTab == 0 ? 'Productos' : 'Carrito'),
              actions: [const ThemeModeButton(), const SizedBox(width: 8)],
            )
          : null,
      body: AnimatedSwitcher(
        duration: transitionDuration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(
          key: ValueKey('$_section-$_selectedStoreTab'),
          child: switch (_section) {
            _CatalogSection.home => _buildWelcome(),
            _CatalogSection.store =>
              _selectedStoreTab == 0 ? _buildCatalog() : _buildCart(),
          },
        ),
      ),
      bottomNavigationBar: isStoreSection
          ? NavigationBar(
              selectedIndex: _selectedStoreTab,
              onDestinationSelected: _selectStoreTab,
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront_rounded),
                  label: 'Productos',
                ),
                NavigationDestination(
                  icon: Consumer<CartProvider>(
                    builder: (context, cart, child) => _cartBadge(
                      context,
                      Icons.shopping_bag_outlined,
                      cart.itemCount,
                    ),
                  ),
                  selectedIcon: Consumer<CartProvider>(
                    builder: (context, cart, child) => _cartBadge(
                      context,
                      Icons.shopping_bag_rounded,
                      cart.itemCount,
                    ),
                  ),
                  label: 'Carrito',
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildWelcome() {
    return WelcomeScreen(onExploreProducts: _enterStore);
  }

  Widget _buildCatalog() {
    return Consumer<CatalogProvider>(
      builder: (context, provider, child) {
        return CatalogContent(
          status: provider.status,
          products: provider.products,
          errorMessage: provider.errorMessage,
          paginationErrorMessage: provider.loadMoreErrorMessage,
          isLoadingMore: provider.isLoadingMore,
          hasMore: provider.hasMore,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (provider.isOffline ||
                  (provider.status != CatalogStatus.error &&
                      provider.errorMessage != null))
                OfflineBanner(
                  message:
                      provider.errorMessage ??
                      'Sin conexión · Mostrando catálogo guardado',
                  isOffline: provider.isOffline,
                  onRetry: provider.retry,
                ),
              CatalogSearchField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: provider.searchProducts,
              ),
              CatalogPromoBanner(
                imageUrl: provider.products.isEmpty
                    ? null
                    : provider.products.first.thumbnail,
                onExplore: _searchFocusNode.requestFocus,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Text(
                  provider.searchQuery.isEmpty &&
                          provider.selectedCategory == null
                      ? 'CATÁLOGO MARKETLAB'
                      : 'EXPLORAR PRODUCTOS',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              CatalogHeader(
                title: provider.searchQuery.isNotEmpty
                    ? 'Resultados para ti'
                    : provider.selectedCategory != null
                    ? displayCategoryName(provider.selectedCategory!)
                    : 'Todos los productos',
                productCount: provider.products.length,
                total: provider.total,
                lastUpdated: provider.lastUpdated,
              ),
              CategoryChipBar(
                categories: provider.categories,
                selectedCategory: provider.selectedCategory,
                onCategorySelected: (category) {
                  _searchController.clear();
                  provider.selectCategory(category);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
          onRefresh: provider.refresh,
          onLoadMore: provider.loadMoreProducts,
          onRetry: provider.retry,
          onProductTap: (product) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductDetailScreen(product: product),
              ),
            );
          },
          onAddToCart: (product) {
            context.read<CartProvider>().addProduct(product);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('${product.title} se agregó al carrito.'),
                  action: SnackBarAction(
                    label: 'Ver carrito',
                    onPressed: () => _selectStoreTab(1),
                  ),
                ),
              );
          },
        );
      },
    );
  }

  Widget _buildCart() {
    return CartScreen(onContinueShopping: () => _selectStoreTab(0));
  }

  void _enterStore() {
    if (!mounted) return;
    setState(() {
      _section = _CatalogSection.store;
      _selectedStoreTab = 0;
    });
  }

  void _selectStoreTab(int index) {
    if (!mounted) return;
    setState(() {
      _section = _CatalogSection.store;
      _selectedStoreTab = index;
    });
  }

  Widget _cartBadge(BuildContext context, IconData icon, int itemCount) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);

    return Badge(
      isLabelVisible: itemCount > 0,
      label: AnimatedSwitcher(
        duration: duration,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Text('$itemCount', key: ValueKey(itemCount)),
      ),
      child: Icon(icon),
    );
  }
}
