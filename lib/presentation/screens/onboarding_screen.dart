import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/product_image.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<({IconData icon, String title, String subtitle})> _slides =
      [
        (
          icon: Icons.storefront_rounded,
          title: 'Explore Curated Products',
          subtitle:
              'Browse fresh catalog items with real-time pricing, ratings, discounts, and stock availability.',
        ),
        (
          icon: Icons.manage_search_rounded,
          title: 'Smart Search & Categories',
          subtitle:
              'Filter across categories or search products instantly with fast infinite scroll pagination.',
        ),
        (
          icon: Icons.inventory_2_rounded,
          title: 'Manage Your Catalog',
          subtitle:
              'Create, edit, delete, save favorites, and share product highlights in one seamless workspace.',
        ),
      ];

  final PageController _pageController = PageController();
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _skipToHome() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.productList);
  }

  void _openRegister() {
    Navigator.of(context).pushNamed(
      AppRoutes.auth,
      arguments: const AuthArgs(navigateToHomeOnSuccess: true),
    );
  }

  void _nextSlide() {
    if (_activeIndex >= _slides.length - 1) {
      _openRegister();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _activeIndex == _slides.length - 1;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('ProductHub'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: TextButton(
              onPressed: _skipToHome,
              child: const Text('Skip Register'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  Expanded(
                    child: Selector<ProductProvider, List<Product>>(
                      selector: (_, p) => p.products,
                      builder: (context, apiProducts, _) {
                        return PageView.builder(
                          controller: _pageController,
                          itemCount: _slides.length,
                          onPageChanged: (index) {
                            setState(() => _activeIndex = index);
                          },
                          itemBuilder: (context, index) {
                            final slide = _slides[index];
                            final showcaseProduct =
                                apiProducts.isNotEmpty
                                    ? apiProducts[index % apiProducts.length]
                                    : null;

                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 220,
                                  height: 220,
                                  child: showcaseProduct != null &&
                                          showcaseProduct
                                              .primaryImage
                                              .isNotEmpty
                                      ? ProductNetworkImage(
                                          imageUrl:
                                              showcaseProduct.primaryImage,
                                          fit: BoxFit.contain,
                                          backgroundColor: Colors.transparent,
                                          placeholderIconSize: 64,
                                          cacheWidth: 440,
                                        )
                                      : Icon(
                                          slide.icon,
                                          size: 72,
                                          color: AppColors.primaryDark,
                                        ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                if (showcaseProduct != null)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.xs,
                                    ),
                                    child: Text(
                                      showcaseProduct.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: AppColors.primaryDark,
                                          ),
                                    ),
                                  ),
                                Text(
                                  slide.title,
                                  style: theme.textTheme.headlineSmall,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  slide.subtitle,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
                  PageIndicatorDots(
                    count: _slides.length,
                    activeIndex: _activeIndex,
                    activeColor: AppColors.primary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (isLast)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _skipToHome,
                            child: const Text('Skip Register'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton(
                            onPressed: _openRegister,
                            child: const Text('Register'),
                          ),
                        ),
                      ],
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _nextSlide,
                        child: const Text('Next'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
