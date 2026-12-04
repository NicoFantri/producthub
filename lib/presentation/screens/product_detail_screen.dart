import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/app_feedback.dart';
import '../widgets/circular_icon_button.dart';
import '../widgets/empty_widget.dart';
import '../widgets/error_widget.dart';
import '../widgets/product_image.dart';
import '../widgets/product_skeleton.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.initialProduct,
  });

  final int productId;
  final Product? initialProduct;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _pageController = PageController();
  int _activeImageIndex = 0;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductProvider>().loadProductDetail(
        widget.productId,
        initialProduct: widget.initialProduct,
      );
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _shareProduct(Product product) async {
    await SharePlus.instance.share(
      ShareParams(
        text: AppFormatters.buildShareContent(product),
        subject: product.title,
      ),
    );
  }

  void _openEdit(Product product) {
    Navigator.of(context).pushNamed(
      AppRoutes.editProduct,
      arguments: EditProductArgs(product: product),
    );
  }

  void _addToCart(Product product) {
    final provider = context.read<ProductProvider>();
    provider.addToCart(product, quantity: _quantity);
    AppFeedback.show(
      context,
      message: 'Added $_quantity × "${product.title}" to cart.',
    );
  }

  Future<void> _confirmAndDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Product'),
          content: Text(
            'Are you sure you want to remove "${product.title}" from the catalog?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<ProductProvider>();
    final result = await provider.deleteProduct(
      product.id,
      fallbackProduct: product,
    );

    if (!mounted) return;
    AppFeedback.show(
      context,
      isError: !result.isSuccess,
      message:
          result.message ??
          (result.isSuccess
              ? 'Product deleted.'
              : 'Failed to delete product.'),
    );

    if (result.isSuccess) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Selector<
      ProductProvider,
      ({
        Product? product,
        bool isLoading,
        String? error,
        bool isSubmitting,
      })
    >(
      selector: (_, p) => (
        product: p.selectedProduct,
        isLoading: p.isDetailLoading,
        error: p.detailErrorMessage,
        isSubmitting: p.isSubmitting,
      ),
      builder: (context, state, _) {
        final product = state.product;
        return Scaffold(
          appBar: AppBar(
            leadingWidth: 66,
            leading: const AppBarBackButton(),
            title: const Text('Product Details'),
            actions: [
              if (product != null) ...[
                CircularIconButton(
                  icon: Icons.share_outlined,
                  tooltip: 'Share product',
                  size: 40,
                  onPressed: state.isSubmitting
                      ? null
                      : () => _shareProduct(product),
                ),
                const SizedBox(width: AppSpacing.xs),
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.md),
                  child: Material(
                    color: AppColors.surface,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: PopupMenuButton<String>(
                      enabled: !state.isSubmitting,
                      tooltip: 'Product options',
                      onSelected: (action) {
                        if (action == 'edit') {
                          _openEdit(product);
                        } else if (action == 'delete') {
                          _confirmAndDelete(product);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem<String>(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18),
                              SizedBox(width: 10),
                              Text('Edit Product'),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: AppColors.danger,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Delete Product',
                                style: TextStyle(color: AppColors.danger),
                              ),
                            ],
                          ),
                        ),
                      ],
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Center(
                          child: state.isSubmitting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.more_vert_rounded,
                                  size: AppIconSize.md,
                                  color: AppColors.textPrimary,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _buildBody(context, state),
          ),
          bottomNavigationBar: product == null
              ? null
              : _DetailBottomDock(
                  totalPrice: product.price * _quantity,
                  isSubmitting: state.isSubmitting,
                  onAddToCart: () => _addToCart(product),
                ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ({
      Product? product,
      bool isLoading,
      String? error,
      bool isSubmitting,
    })
    state,
  ) {
    if (state.isLoading) {
      return const ProductDetailSkeleton(key: ValueKey('detail-skeleton'));
    }

    if (state.error != null) {
      return ErrorStateWidget(
        key: const ValueKey('detail-error'),
        message: state.error!,
        onRetry: () => context.read<ProductProvider>().loadProductDetail(
          widget.productId,
          initialProduct: widget.initialProduct,
        ),
      );
    }

    final product = state.product;
    if (product == null) {
      return const EmptyStateWidget(
        key: ValueKey('detail-empty'),
        icon: Icons.inventory_2_outlined,
        title: 'Product not found',
        message: 'This product is no longer available in the catalog.',
      );
    }

    final theme = Theme.of(context);
    final images = product.galleryImages;
    final inStock = product.stock > 0;
    final maxQuantity = math.max(1, product.stock);

    return SingleChildScrollView(
      key: ValueKey('detail-content-${product.id}'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProductGallery(
                productId: product.id,
                images: images,
                pageController: _pageController,
                activeIndex: _activeImageIndex,
                onPageChanged: (index) {
                  setState(() {
                    _activeImageIndex = index;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppFormatters.formatCategoryLabel(product.category),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.star_rounded,
                    size: AppIconSize.md,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${AppFormatters.formatRating(product.rating)} / 5.0',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      product.title,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Selector<ProductProvider, bool>(
                    selector: (_, p) => p.isFavorite(product.id),
                    builder: (context, saved, _) {
                      return CircularIconButton(
                        icon: saved
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        tooltip: saved ? 'Remove from saved' : 'Save product',
                        foregroundColor: saved
                            ? AppColors.danger
                            : AppColors.textSecondary,
                        onPressed: () => context
                            .read<ProductProvider>()
                            .toggleFavorite(product.id),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.storefront_rounded,
                        size: AppIconSize.md,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.brand ?? 'Catalog Product',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            product.sku != null
                                ? 'SKU: ${product.sku}'
                                : 'DummyJSON Catalog',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _MetadataPill(
                      label: inStock
                          ? 'In Stock (${product.stock})'
                          : 'Out of Stock',
                      backgroundColor: inStock
                          ? AppColors.successSoft
                          : AppColors.dangerSoft,
                      foregroundColor: inStock
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _MetadataPill(
                          label: 'Stock: ${product.stock}',
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.textPrimary,
                          hasBorder: true,
                        ),
                        _MetadataPill(
                          label: product.discountPercentage > 0
                              ? '${product.discountPercentage.toStringAsFixed(1)}% OFF'
                              : 'Regular Price',
                          backgroundColor: product.discountPercentage > 0
                              ? AppColors.primarySoft
                              : AppColors.surface,
                          foregroundColor: product.discountPercentage > 0
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                          hasBorder: product.discountPercentage <= 0,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _QuantitySelector(
                    quantity: _quantity,
                    onDecrement: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                    onIncrement: _quantity < maxQuantity
                        ? () => setState(() => _quantity++)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Description', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                product.description.isNotEmpty
                    ? product.description
                    : 'No description provided.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Specifications', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              _SpecificationsList(product: product),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  const _QuantitySelector({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.pill,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          QtyStepButton(
            icon: Icons.remove_rounded,
            onTap: onDecrement,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '$quantity',
              style: theme.textTheme.titleSmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          QtyStepButton(
            icon: Icons.add_rounded,
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _ProductGallery extends StatelessWidget {
  const _ProductGallery({
    required this.productId,
    required this.images,
    required this.pageController,
    required this.activeIndex,
    required this.onPageChanged,
  });

  final int productId;
  final List<String> images;
  final PageController pageController;
  final int activeIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    if (images.length <= 1) {
      return AspectRatio(
        aspectRatio: 1.08,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: AppRadius.gallery,
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Hero(
            tag: 'product-image-$productId',
            child: ProductNetworkImage(
              imageUrl: images.isNotEmpty ? images.first : '',
              fit: BoxFit.contain,
              placeholderIconSize: 48,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.08,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: AppRadius.gallery,
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: PageView.builder(
              controller: pageController,
              itemCount: images.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, index) {
                final imageWidget = ProductNetworkImage(
                  imageUrl: images[index],
                  fit: BoxFit.contain,
                  placeholderIconSize: 48,
                );
                if (index == 0) {
                  return Hero(
                    tag: 'product-image-$productId',
                    child: imageWidget,
                  );
                }
                return imageWidget;
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        PageIndicatorDots(count: images.length, activeIndex: activeIndex),
      ],
    );
  }
}

class _MetadataPill extends StatelessWidget {
  const _MetadataPill({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.hasBorder = false,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool hasBorder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.pill,
        border: hasBorder ? Border.all(color: AppColors.border) : null,
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SpecificationsList extends StatelessWidget {
  const _SpecificationsList({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('Category', AppFormatters.formatCategoryLabel(product.category)),
      ('Brand', product.brand ?? 'Not specified'),
      ('Stock', '${product.stock} units'),
      ('Rating', '${AppFormatters.formatRating(product.rating)} / 5.0'),
      (
        'Discount',
        product.discountPercentage > 0
            ? '${product.discountPercentage.toStringAsFixed(1)}%'
            : 'None',
      ),
      if (product.sku != null) ('SKU', product.sku!),
      if (product.warrantyInformation != null)
        ('Warranty', product.warrantyInformation!),
      if (product.shippingInformation != null)
        ('Shipping', product.shippingInformation!),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 108,
                    child: Text(
                      rows[i].$1,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      rows[i].$2,
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (i < rows.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}

class _DetailBottomDock extends StatelessWidget {
  const _DetailBottomDock({
    required this.totalPrice,
    required this.isSubmitting,
    required this.onAddToCart,
  });

  final double totalPrice;
  final bool isSubmitting;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.gallery,
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total price',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      AppFormatters.formatPrice(totalPrice),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton.icon(
                onPressed: isSubmitting ? null : onAddToCart,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                ),
                icon: const Icon(
                  Icons.shopping_bag_outlined,
                  size: AppIconSize.sm,
                ),
                label: const Text(
                  'Add to Cart',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
