import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';
import '../../domain/entities/product.dart';
import 'product_card.dart';

class ProductGridMetrics {
  const ProductGridMetrics({
    required this.crossAxisCount,
    required this.mainAxisExtent,
  });

  final int crossAxisCount;
  final double mainAxisExtent;

  static ProductGridMetrics compute(BuildContext context, double maxWidth) {
    final int columns;
    if (maxWidth < 320) {
      columns = 1;
    } else if (maxWidth < 600) {
      columns = 2;
    } else if (maxWidth < 900) {
      columns = 3;
    } else {
      columns = 4;
    }

    const horizontalPadding = AppSpacing.md * 2;
    final totalSpacing = AppSpacing.sm * (columns - 1);
    final cardWidth = math.max(
      120.0,
      (maxWidth - horizontalPadding - totalSpacing) / columns,
    );

    final innerWidth = math.max(100.0, cardWidth - AppSpacing.xs * 2);
    final imageHeight = innerWidth / 1.18;

    final scaledFontSize = MediaQuery.textScalerOf(context).scale(14.0);
    final textScale = math.max(1.0, scaledFontSize / 14.0);
    final textSectionHeight = 50.0 + (88.0 * textScale);

    return ProductGridMetrics(
      crossAxisCount: columns,
      mainAxisExtent: imageHeight + textSectionHeight,
    );
  }
}

class ProductSliverGrid extends StatelessWidget {
  const ProductSliverGrid({
    super.key,
    required this.products,
    required this.metrics,
    required this.onProductTap,
  });

  final List<Product> products;
  final ProductGridMetrics metrics;
  final ValueChanged<Product> onProductTap;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: metrics.crossAxisCount,
          crossAxisSpacing: AppSpacing.sm,
          mainAxisSpacing: AppSpacing.sm,
          mainAxisExtent: metrics.mainAxisExtent,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final product = products[index];
            return ProductCard(
              key: ValueKey('product-card-${product.id}'),
              product: product,
              onTap: () => onProductTap(product),
            );
          },
          childCount: products.length,
        ),
      ),
    );
  }
}
