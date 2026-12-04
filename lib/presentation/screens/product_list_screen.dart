import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/api_constants.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/debouncer.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/category_item.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/app_feedback.dart';
import '../widgets/catalog_tabs.dart';
import '../widgets/circular_icon_button.dart';
import '../widgets/empty_widget.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/product_grid.dart';
import '../widgets/product_image.dart';
import '../widgets/product_skeleton.dart';
import '../widgets/promo_carousel.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final Debouncer _searchDebouncer;
  CatalogTab _activeTab = CatalogTab.home;

  @override
  void initState() {
    super.initState();
    _searchDebouncer = Debouncer(duration: ApiConstants.searchDebounceDuration);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _activeTab != CatalogTab.home) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      context.read<ProductProvider>().loadMoreProducts();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebouncer.run(() {
      if (!mounted) return;
      context.read<ProductProvider>().searchProducts(value);
    });
  }

  void _onClearSearch() {
    _searchDebouncer.cancel();
    _searchController.clear();
    FocusScope.of(context).unfocus();
    context.read<ProductProvider>().clearSearch();
  }

  void _onSelectCategory(String? slug) {
    _searchDebouncer.cancel();
    if (_searchController.text.isNotEmpty) {
      _searchController.clear();
    }
    FocusScope.of(context).unfocus();
    context.read<ProductProvider>().selectCategory(slug);
  }

  Future<void> _onRefresh() async {
    final provider = context.read<ProductProvider>();
    final hadProducts = provider.products.isNotEmpty;
    final result = await provider.refreshProducts();
    if (!mounted) return;
    if (!result.isSuccess && hadProducts && result.message != null) {
      AppFeedback.show(context, isError: true, message: result.message!);
    }
  }

  Future<void> _showCategoryFilterPanel() async {
    final provider = context.read<ProductProvider>();
    final categories = provider.categories;
    final selected = provider.selectedCategory;

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close categories',
      barrierColor: Colors.black38,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, _, _) {
        return SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                64,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 560,
                  maxHeight: 420,
                ),
                child: Material(
                  color: AppColors.surface,
                  borderRadius: AppRadius.card,
                  elevation: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Filter by Category',
                              style: Theme.of(dialogContext)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            CircularIconButton(
                              icon: Icons.close_rounded,
                              tooltip: 'Close',
                              size: 34,
                              onPressed: () => Navigator.of(dialogContext).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                _CategoryPillChip(
                                  label: 'All Products',
                                  slug: '',
                                  thumbnailUrl: null,
                                  selected: selected == null,
                                  onSelected: () {
                                    Navigator.of(dialogContext).pop();
                                    _onSelectCategory(null);
                                  },
                                ),
                                for (final category in categories)
                                  _CategoryPillChip(
                                    label: category.name,
                                    slug: category.slug,
                                    thumbnailUrl: provider.categoryThumbnail(
                                      category.slug,
                                    ),
                                    selected: selected == category.slug,
                                    onSelected: () {
                                      Navigator.of(dialogContext).pop();
                                      _onSelectCategory(category.slug);
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, animation, _, child) {
        final offset = Tween<Offset>(
          begin: const Offset(0, -0.08),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offset, child: child),
        );
      },
    );
  }

  void _openProductDetail(Product product) {
    Navigator.of(context).pushNamed(
      AppRoutes.productDetail,
      arguments: ProductDetailArgs(
        productId: product.id,
        initialProduct: product,
      ),
    );
  }

  void _openAddProduct() {
    Navigator.of(context).pushNamed(AppRoutes.addProduct);
  }

  void _openRegister() {
    Navigator.of(context).pushNamed(AppRoutes.auth);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appBarTitle = switch (_activeTab) {
      CatalogTab.home => 'ProductHub',
      CatalogTab.cart => 'Shopping Cart',
      CatalogTab.saved => 'Saved Products',
      CatalogTab.profile => 'Profile',
    };

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: AppSpacing.md,
        title: Text(
          appBarTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          CircularIconButton(
            icon: Icons.add_rounded,
            tooltip: 'Add Product',
            size: 40,
            onPressed: _openAddProduct,
          ),
          const SizedBox(width: AppSpacing.xs),
          Selector<ProductProvider, int>(
            selector: (_, p) => p.totalCartCount,
            builder: (context, cartCount, _) {
              return Badge(
                isLabelVisible: cartCount > 0,
                label: Text('$cartCount'),
                backgroundColor: AppColors.primary,
                textColor: AppColors.textPrimary,
                child: CircularIconButton(
                  icon: Icons.shopping_bag_outlined,
                  tooltip: 'Open cart',
                  size: 40,
                  onPressed: () {
                    setState(() {
                      _activeTab = _activeTab == CatalogTab.cart
                          ? CatalogTab.home
                          : CatalogTab.cart;
                    });
                  },
                ),
              );
            },
          ),
          const SizedBox(width: AppSpacing.md),
        ],
      ),
      body: switch (_activeTab) {
        CatalogTab.home => _buildHomeTab(theme),
        CatalogTab.cart => CartTabView(
          onBrowseCatalog: () => setState(() => _activeTab = CatalogTab.home),
          onProductTap: _openProductDetail,
        ),
        CatalogTab.saved => SavedTabView(
          onBrowseCatalog: () => setState(() => _activeTab = CatalogTab.home),
          onProductTap: _openProductDetail,
        ),
        CatalogTab.profile => ProfileTabView(
          onOpenRegister: _openRegister,
          onSelectTab: (tab) => setState(() => _activeTab = tab),
        ),
      },
      bottomNavigationBar:
          Selector<ProductProvider, ({int cartCount, int savedCount})>(
            selector: (_, p) => (
              cartCount: p.totalCartCount,
              savedCount: p.favoriteCount,
            ),
            builder: (context, counts, _) {
              return CatalogFloatingBottomNav(
                activeTab: _activeTab,
                cartCount: counts.cartCount,
                savedCount: counts.savedCount,
                onSelectTab: (tab) => setState(() => _activeTab = tab),
              );
            },
          ),
    );
  }

  Widget _buildHomeTab(ThemeData theme) {
    return Column(
      children: [
        _SearchBarHeader(
          searchController: _searchController,
          onSearchChanged: _onSearchChanged,
          onClearSearch: _onClearSearch,
          onOpenCategorySheet: _showCategoryFilterPanel,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final metrics = ProductGridMetrics.compute(
                context,
                constraints.maxWidth,
              );
              return RefreshIndicator(
                onRefresh: _onRefresh,
                color: AppColors.primaryDark,
                child: Consumer<ProductProvider>(
                  builder: (context, provider, _) {
                    void handleReset() {
                      _searchController.clear();
                      provider.resetFilters();
                    }

                    if (provider.errorMessage != null) {
                      return _ScrollableCenteredState(
                        child: ErrorStateWidget(
                          message: provider.errorMessage!,
                          onRetry: provider.retryProducts,
                        ),
                      );
                    }

                    final showCategories =
                        provider.categories.isNotEmpty &&
                        (provider.products.isNotEmpty ||
                            provider.isLoading ||
                            provider.searchQuery.isEmpty);
                    final showBanner =
                        !provider.isLoading &&
                        provider.products.isNotEmpty &&
                        provider.searchQuery.isEmpty &&
                        provider.selectedCategory == null &&
                        provider.featuredOffers.isNotEmpty;

                    return CustomScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        if (showBanner)
                          SliverToBoxAdapter(
                            child: PromoCarousel(
                              offers: provider.featuredOffers,
                              onOfferTap: _openProductDetail,
                            ),
                          ),
                        if (showCategories)
                          SliverToBoxAdapter(
                            child: _CategoriesSection(
                              categories: provider.categories,
                              selectedCategory: provider.selectedCategory,
                              thumbnailResolver: provider.categoryThumbnail,
                              onSelectCategory: _onSelectCategory,
                              onSeeAll: _showCategoryFilterPanel,
                            ),
                          ),
                        if (provider.isLoading) ...[
                          SliverToBoxAdapter(
                            child: _CatalogStatusRow(
                              totalCount: provider.totalCount,
                              searchQuery: provider.searchQuery,
                              selectedCategory: provider.selectedCategory,
                              isLoading: true,
                              onResetFilters: handleReset,
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: ProductGridSkeleton(
                              crossAxisCount: metrics.crossAxisCount,
                              mainAxisExtent: metrics.mainAxisExtent,
                            ),
                          ),
                        ] else if (provider.products.isEmpty) ...[
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.md),
                              child: _buildEmptyState(provider),
                            ),
                          ),
                        ] else ...[
                          SliverToBoxAdapter(
                            child: _CatalogStatusRow(
                              totalCount: provider.totalCount,
                              searchQuery: provider.searchQuery,
                              selectedCategory: provider.selectedCategory,
                              isLoading: false,
                              onResetFilters: handleReset,
                            ),
                          ),
                          _SliverFadeIn(
                            sliver: ProductSliverGrid(
                              products: provider.products,
                              metrics: metrics,
                              onProductTap: _openProductDetail,
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: _PaginationFooter(
                              isLoadingMore: provider.isLoadingMore,
                              errorMessage: provider.paginationErrorMessage,
                              hasMore: provider.hasMore,
                              displayedCount: provider.products.length,
                              onRetry: provider.loadMoreProducts,
                              theme: theme,
                            ),
                          ),
                          const SliverToBoxAdapter(
                            child: SizedBox(height: AppSpacing.md),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(ProductProvider provider) {
    if (provider.searchQuery.isNotEmpty) {
      return EmptyStateWidget(
        icon: Icons.search_off_rounded,
        title: 'No matching products',
        message:
            'We could not find any products matching "${provider.searchQuery}".',
        actionLabel: 'Clear Search',
        onAction: _onClearSearch,
      );
    }

    if (provider.selectedCategory != null) {
      return EmptyStateWidget(
        icon: Icons.category_outlined,
        title: 'No products in this category',
        message:
            'There are currently no products listed under ${AppFormatters.formatCategoryLabel(provider.selectedCategory!)}.',
        actionLabel: 'Show All Products',
        onAction: () => _onSelectCategory(null),
      );
    }

    return EmptyStateWidget(
      icon: Icons.inventory_2_outlined,
      title: 'No products available',
      message: 'Pull down to refresh or add a new product to the catalog.',
      actionLabel: 'Refresh',
      onAction: provider.retryProducts,
    );
  }
}

class _SearchBarHeader extends StatelessWidget {
  const _SearchBarHeader({
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onOpenCategorySheet,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onOpenCategorySheet;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xxs,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
            Expanded(
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: searchController,
                builder: (context, value, _) {
                  final hasText = value.text.isNotEmpty;
                  final baseBorder = OutlineInputBorder(
                    borderRadius: AppRadius.pill,
                    borderSide: const BorderSide(color: AppColors.border),
                  );
                  return TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    textInputAction: TextInputAction.search,
                    onSubmitted: onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'What are you looking for?',
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 12,
                      ),
                      border: baseBorder,
                      enabledBorder: baseBorder,
                      focusedBorder: baseBorder.copyWith(
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: AppIconSize.md,
                          color: AppColors.textMuted,
                        ),
                        suffixIcon: hasText
                            ? IconButton(
                                onPressed: onClearSearch,
                                tooltip: 'Clear search',
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: AppIconSize.sm,
                                  color: AppColors.textMuted,
                                ),
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              CircularIconButton(
                icon: Icons.tune_rounded,
                tooltip: 'Filter categories',
                size: 46,
                onPressed: onOpenCategorySheet,
              ),
            ],
          ),
          Selector<ProductProvider, bool>(
            selector: (_, p) => p.isSearching,
            builder: (context, isSearching, _) {
              if (!isSearching) return const SizedBox(height: AppSpacing.xxs);
              return const Padding(
                padding: EdgeInsets.only(top: 6),
                child: LinearProgressIndicator(minHeight: 2),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection({
    required this.categories,
    required this.selectedCategory,
    required this.thumbnailResolver,
    required this.onSelectCategory,
    required this.onSeeAll,
  });

  final List<CategoryItem> categories;
  final String? selectedCategory;
  final String? Function(String slug) thumbnailResolver;
  final ValueChanged<String?> onSelectCategory;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Categories', style: theme.textTheme.titleMedium),
                TextButton(
                  onPressed: onSeeAll,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('See all'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: categories.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _CategoryPillChip(
                    label: 'All',
                    slug: '',
                    thumbnailUrl: null,
                    selected: selectedCategory == null,
                    onSelected: () => onSelectCategory(null),
                  );
                }
                final category = categories[index - 1];
                return _CategoryPillChip(
                  label: category.name,
                  slug: category.slug,
                  thumbnailUrl: thumbnailResolver(category.slug),
                  selected: selectedCategory == category.slug,
                  onSelected: () => onSelectCategory(category.slug),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPillChip extends StatelessWidget {
  const _CategoryPillChip({
    required this.label,
    required this.slug,
    required this.thumbnailUrl,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final String slug;
  final String? thumbnailUrl;
  final bool selected;
  final VoidCallback onSelected;

  static const List<(String, IconData)> _categoryIcons = [
    ('beauty', Icons.spa_outlined),
    ('skin', Icons.spa_outlined),
    ('fragrance', Icons.auto_awesome_outlined),
    ('furniture', Icons.chair_outlined),
    ('home', Icons.chair_outlined),
    ('grocer', Icons.local_grocery_store_outlined),
    ('kitchen', Icons.kitchen_outlined),
    ('laptop', Icons.laptop_mac_rounded),
    ('smartphone', Icons.smartphone_rounded),
    ('mobile', Icons.smartphone_rounded),
    ('tablet', Icons.tablet_mac_rounded),
    ('watch', Icons.watch_outlined),
    ('shirt', Icons.checkroom_outlined),
    ('dress', Icons.checkroom_outlined),
    ('top', Icons.checkroom_outlined),
    ('shoe', Icons.directions_walk_rounded),
    ('bag', Icons.work_outline_rounded),
    ('sunglasses', Icons.wb_sunny_outlined),
    ('sport', Icons.sports_basketball_outlined),
    ('vehicle', Icons.directions_car_outlined),
    ('motorcycle', Icons.directions_car_outlined),
  ];

  static IconData _iconForSlug(String slug) {
    final normalized = slug.toLowerCase();
    if (normalized.isEmpty) return Icons.grid_view_rounded;
    for (final (keyword, icon) in _categoryIcons) {
      if (normalized.contains(keyword)) return icon;
    }
    return Icons.category_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = thumbnailUrl != null && thumbnailUrl!.isNotEmpty;

    return Material(
      color: selected ? AppColors.primarySoft : AppColors.surface,
      borderRadius: AppRadius.control,
      child: InkWell(
        onTap: onSelected,
        borderRadius: AppRadius.control,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: AppRadius.control,
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: selected
                      ? AppColors.primaryDark
                      : AppColors.textPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              SizedBox(
                width: 28,
                height: 28,
                child: hasImage
                    ? ProductNetworkImage(
                        imageUrl: thumbnailUrl!,
                        fit: BoxFit.contain,
                        backgroundColor: Colors.transparent,
                        placeholderIconSize: 16,
                        cacheWidth: 96,
                      )
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.surface
                              : AppColors.surfaceMuted,
                          borderRadius: AppRadius.badge,
                        ),
                        child: Icon(
                          _iconForSlug(slug),
                          size: 16,
                          color: selected
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CatalogStatusRow extends StatelessWidget {
  const _CatalogStatusRow({
    required this.totalCount,
    required this.searchQuery,
    required this.selectedCategory,
    required this.isLoading,
    required this.onResetFilters,
  });

  final int totalCount;
  final String searchQuery;
  final String? selectedCategory;
  final bool isLoading;
  final VoidCallback onResetFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasFilter = searchQuery.isNotEmpty || selectedCategory != null;

    final String heading;
    final String subtitle;
    if (isLoading) {
      heading = 'Product Catalog';
      subtitle = 'Loading products...';
    } else if (searchQuery.isNotEmpty) {
      heading = 'Search Results';
      subtitle = '$totalCount found for "$searchQuery"';
    } else if (selectedCategory != null) {
      heading = AppFormatters.formatCategoryLabel(selectedCategory!);
      subtitle = '$totalCount products';
    } else {
      heading = 'New Arrival';
      subtitle = '$totalCount items';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xxs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  heading,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (hasFilter)
            TextButton(
              onPressed: onResetFilters,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Reset'),
            ),
        ],
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({
    required this.isLoadingMore,
    required this.errorMessage,
    required this.hasMore,
    required this.displayedCount,
    required this.onRetry,
    required this.theme,
  });

  final bool isLoadingMore;
  final String? errorMessage;
  final bool hasMore;
  final int displayedCount;
  final VoidCallback onRetry;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return const LoadingWidget(
        compact: true,
        message: 'Loading more products...',
      );
    }

    if (errorMessage != null) {
      return PaginationErrorBanner(
        message: errorMessage!,
        onRetry: onRetry,
      );
    }

    if (!hasMore && displayedCount > 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Center(
          child: Text(
            'End of catalog ($displayedCount shown)',
            style: theme.textTheme.bodySmall,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _SliverFadeIn extends StatefulWidget {
  const _SliverFadeIn({required this.sliver});

  final Widget sliver;

  @override
  State<_SliverFadeIn> createState() => _SliverFadeInState();
}

class _SliverFadeInState extends State<_SliverFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  )..forward();

  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SliverFadeTransition(opacity: _opacity, sliver: widget.sliver);
  }
}

class _ScrollableCenteredState extends StatelessWidget {
  const _ScrollableCenteredState({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: child,
          ),
        );
      },
    );
  }
}
