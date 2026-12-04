import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';

class ProductNetworkImage extends StatelessWidget {
  const ProductNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.backgroundColor = AppColors.surfaceMuted,
    this.placeholderIconSize = 28,
    this.cacheWidth,
  });

  final String imageUrl;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Color backgroundColor;
  final double placeholderIconSize;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    final content = trimmed.isEmpty
        ? _buildFallback()
        : Image.network(
            trimmed,
            fit: fit,
            cacheWidth: cacheWidth,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return ColoredBox(
                color: backgroundColor,
                child: const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            },
            errorBuilder: (_, _, _) => _buildFallback(),
          );

    final wrapped = backgroundColor == Colors.transparent
        ? content
        : ColoredBox(color: backgroundColor, child: content);

    if (borderRadius == null) return wrapped;

    return ClipRRect(
      borderRadius: borderRadius!,
      child: wrapped,
    );
  }

  Widget _buildFallback() {
    return ColoredBox(
      color: backgroundColor,
      child: Center(
        child: Icon(
          Icons.inventory_2_outlined,
          size: placeholderIconSize,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

class PageIndicatorDots extends StatelessWidget {
  const PageIndicatorDots({
    super.key,
    required this.count,
    required this.activeIndex,
    this.activeColor = AppColors.inkSurface,
    this.inactiveColor = AppColors.borderStrong,
  });

  final int count;
  final int activeIndex;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    if (count <= 1) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: isActive ? 18 : 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveColor,
            borderRadius: AppRadius.pill,
          ),
        );
      }),
    );
  }
}
