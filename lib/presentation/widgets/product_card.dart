import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import 'product_image.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final discountLabel = AppFormatters.formatDiscount(
      product.discountPercentage,
    );
    final isLowStock = product.stock > 0 && product.stock <= 5;
    final isOutOfStock = product.stock <= 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.18,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'product-image-${product.id}',
                      child: ProductNetworkImage(
                        imageUrl: product.primaryImage,
                        borderRadius: AppRadius.control,
                        cacheWidth: 420,
                      ),
                    ),
                    if (product.isLocalOnly || discountLabel.isNotEmpty)
                      Positioned(
                        top: AppSpacing.xs,
                        left: AppSpacing.xs,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: product.isLocalOnly
                                ? AppColors.primary
                                : AppColors.inkSurface,
                            borderRadius: AppRadius.pill,
                          ),
                          child: Text(
                            product.isLocalOnly ? 'New' : discountLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: product.isLocalOnly
                                  ? AppColors.textPrimary
                                  : Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: AppSpacing.xs,
                      right: AppSpacing.xs,
                      child: Selector<ProductProvider, bool>(
                        selector: (_, p) => p.isFavorite(product.id),
                        builder: (context, saved, _) {
                          return Material(
                            color: AppColors.surface.withValues(alpha: 0.94),
                            shape: const CircleBorder(
                              side: BorderSide(color: AppColors.border),
                            ),
                            child: InkWell(
                              onTap: () => context
                                  .read<ProductProvider>()
                                  .toggleFavorite(product.id),
                              customBorder: const CircleBorder(),
                              child: SizedBox(
                                width: 30,
                                height: 30,
                                child: Icon(
                                  saved
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 16,
                                  color: saved
                                      ? AppColors.danger
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppFormatters.formatCategoryLabel(product.category),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.star_rounded,
                    size: AppIconSize.xs,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    AppFormatters.formatRating(product.rating),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      AppFormatters.formatPrice(product.price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isOutOfStock
                          ? AppColors.dangerSoft
                          : (isLowStock
                                ? AppColors.warningSoft
                                : AppColors.surfaceMuted),
                      borderRadius: AppRadius.pill,
                    ),
                    child: Text(
                      isOutOfStock ? 'Empty' : '${product.stock} left',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isOutOfStock
                            ? AppColors.danger
                            : (isLowStock
                                  ? AppColors.warning
                                  : AppColors.textSecondary),
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
