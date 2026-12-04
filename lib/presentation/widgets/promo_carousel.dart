import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/product.dart';
import 'product_image.dart';

class PromoCarousel extends StatefulWidget {
  const PromoCarousel({
    super.key,
    required this.offers,
    required this.onOfferTap,
  });

  final List<Product> offers;
  final ValueChanged<Product> onOfferTap;

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  final PageController _pageController = PageController();
  Timer? _autoSlideTimer;
  int _activePage = 0;

  @override
  void initState() {
    super.initState();
    _restartAutoSlide();
  }

  @override
  void didUpdateWidget(covariant PromoCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_activePage >= widget.offers.length && widget.offers.isNotEmpty) {
      _activePage = 0;
    }
    if (oldWidget.offers.length != widget.offers.length) {
      _restartAutoSlide();
    }
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _restartAutoSlide() {
    _autoSlideTimer?.cancel();
    if (widget.offers.length <= 1) return;

    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients || widget.offers.length <= 1) {
        return;
      }
      final nextPage = (_activePage + 1) % widget.offers.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.offers.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final count = widget.offers.length;
    final isCompactScreen = MediaQuery.sizeOf(context).width < 360;
    final imageSize = isCompactScreen ? 92.0 : 114.0;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        children: [
          SizedBox(
            height: 164,
            child: PageView.builder(
              controller: _pageController,
              itemCount: count,
              onPageChanged: (index) {
                setState(() {
                  _activePage = index;
                });
                _restartAutoSlide();
              },
              itemBuilder: (context, index) {
                final product = widget.offers[index];
                final discount = product.discountPercentage > 0
                    ? '${product.discountPercentage.round()}% Off'
                    : 'Featured';

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Material(
                    color: const Color(0xFFBBE374),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.gallery,
                      side: const BorderSide(color: Color(0xFFA7D458)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => widget.onOfferTap(product),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: AppRadius.pill,
                                    ),
                                    child: Text(
                                      'Special Offer · $discount',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              height: 1.2,
                                            ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        AppFormatters.formatPrice(
                                          product.price,
                                        ),
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: AppColors.inkSurface,
                                              fontWeight: FontWeight.w800,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      5,
                                      5,
                                      5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.inkSurface,
                                      borderRadius: AppRadius.pill,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Shop Now',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          width: 22,
                                          height: 22,
                                          decoration: const BoxDecoration(
                                            color: AppColors.surface,
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: const Icon(
                                            Icons.north_east_rounded,
                                            size: 13,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            SizedBox(
                              width: imageSize,
                              height: 130,
                              child: ProductNetworkImage(
                                imageUrl: product.primaryImage,
                                fit: BoxFit.contain,
                                backgroundColor: Colors.transparent,
                                cacheWidth: 320,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (count > 1) ...[
            const SizedBox(height: AppSpacing.xs),
            PageIndicatorDots(
              count: count,
              activeIndex: _activePage,
              activeColor: AppColors.primary,
            ),
          ],
        ],
      ),
    );
  }
}
