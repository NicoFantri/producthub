import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import 'circular_icon_button.dart';
import 'empty_widget.dart';
import 'product_grid.dart';
import 'product_image.dart';

enum CatalogTab { home, cart, saved, profile }

class CatalogFloatingBottomNav extends StatelessWidget {
  const CatalogFloatingBottomNav({
    super.key,
    required this.activeTab,
    required this.cartCount,
    required this.savedCount,
    required this.onSelectTab,
  });

  final CatalogTab activeTab;
  final int cartCount;
  final int savedCount;
  final ValueChanged<CatalogTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.pill,
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavPillItem(
                icon: Icons.home_rounded,
                label: 'Home',
                tooltip: 'Home',
                selected: activeTab == CatalogTab.home,
                onTap: () => onSelectTab(CatalogTab.home),
              ),
              _NavPillItem(
                icon: Icons.shopping_bag_outlined,
                label: 'Cart',
                tooltip: 'Cart',
                badgeCount: cartCount,
                selected: activeTab == CatalogTab.cart,
                onTap: () => onSelectTab(CatalogTab.cart),
              ),
              _NavPillItem(
                icon: Icons.favorite_border_rounded,
                label: 'Saved',
                tooltip: 'Saved',
                badgeCount: savedCount,
                selected: activeTab == CatalogTab.saved,
                onTap: () => onSelectTab(CatalogTab.saved),
              ),
              _NavPillItem(
                icon: Icons.person_outline_rounded,
                label: 'Profile',
                tooltip: 'Profile',
                selected: activeTab == CatalogTab.profile,
                onTap: () => onSelectTab(CatalogTab.profile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavPillItem extends StatelessWidget {
  const _NavPillItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
    this.tooltip,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconWidget = Badge(
      isLabelVisible: badgeCount > 0,
      label: Text('$badgeCount'),
      backgroundColor: AppColors.primary,
      textColor: AppColors.textPrimary,
      child: Icon(
        icon,
        size: AppIconSize.md,
        color: selected ? AppColors.primaryDark : AppColors.textSecondary,
      ),
    );

    final pill = Material(
      color: selected ? AppColors.primarySoft : Colors.transparent,
      borderRadius: AppRadius.pill,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pill,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: selected ? 14 : 12,
            vertical: 9,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconWidget,
              if (selected) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (tooltip == null) return pill;
    return Tooltip(message: tooltip!, child: pill);
  }
}

class CartTabView extends StatelessWidget {
  const CartTabView({
    super.key,
    required this.onBrowseCatalog,
    required this.onProductTap,
  });

  final VoidCallback onBrowseCatalog;
  final ValueChanged<Product> onProductTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        final entries = provider.cartItems;
        if (entries.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.shopping_bag_outlined,
            title: 'Your cart is empty',
            message:
                'Open any product and tap Add to Cart to track items in your session.',
            actionLabel: 'Browse Catalog',
            onAction: onBrowseCatalog,
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                itemCount: entries.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  final product = entry.product;
                  return Card(
                    child: InkWell(
                      onTap: () => onProductTap(product),
                      borderRadius: AppRadius.card,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 68,
                              height: 68,
                              child: ProductNetworkImage(
                                imageUrl: product.primaryImage,
                                borderRadius: AppRadius.control,
                                cacheWidth: 200,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    AppFormatters.formatPrice(product.price),
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: AppColors.primaryDark,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Row(
                                    children: [
                                      QtyStepButton(
                                        icon: Icons.remove_rounded,
                                        circular: false,
                                        onTap: () =>
                                            provider.updateCartQuantity(
                                              product.id,
                                              entry.quantity - 1,
                                            ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm,
                                        ),
                                        child: Text(
                                          '${entry.quantity}',
                                          style: theme.textTheme.titleSmall,
                                        ),
                                      ),
                                      QtyStepButton(
                                        icon: Icons.add_rounded,
                                        circular: false,
                                        onTap: () =>
                                            provider.updateCartQuantity(
                                              product.id,
                                              entry.quantity + 1,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  provider.removeFromCart(product.id),
                              tooltip: 'Remove item',
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cart Total (${provider.totalCartCount} items)',
                            style: theme.textTheme.bodySmall,
                          ),
                          Text(
                            AppFormatters.formatPrice(provider.cartTotalPrice),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: provider.clearCart,
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class SavedTabView extends StatelessWidget {
  const SavedTabView({
    super.key,
    required this.onBrowseCatalog,
    required this.onProductTap,
  });

  final VoidCallback onBrowseCatalog;
  final ValueChanged<Product> onProductTap;

  @override
  Widget build(BuildContext context) {
    return Selector<ProductProvider, List<Product>>(
      selector: (_, p) => p.favoriteProducts,
      builder: (context, saved, _) {
        if (saved.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.favorite_border_rounded,
            title: 'No saved products yet',
            message:
                'Tap the heart icon on any product card or detail screen to save it here.',
            actionLabel: 'Explore Products',
            onAction: onBrowseCatalog,
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final metrics = ProductGridMetrics.compute(
              context,
              constraints.maxWidth,
            );
            return CustomScrollView(
              slivers: [
                ProductSliverGrid(
                  products: saved,
                  metrics: metrics,
                  onProductTap: onProductTap,
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            );
          },
        );
      },
    );
  }
}

class ProfileTabView extends StatelessWidget {
  const ProfileTabView({
    super.key,
    required this.onOpenRegister,
    required this.onSelectTab,
  });

  final VoidCallback onOpenRegister;
  final ValueChanged<CatalogTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        final user = provider.currentUser;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.card,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: const BoxDecoration(
                                color: AppColors.primarySoft,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: user == null
                                  ? const Icon(
                                      Icons.person_outline_rounded,
                                      size: 28,
                                      color: AppColors.primaryDark,
                                    )
                                  : Text(
                                      user.initials,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: AppColors.primaryDark,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.name ?? 'Guest User',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user?.email ??
                                        'Register to personalize your session',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: user == null
                              ? FilledButton(
                                  onPressed: onOpenRegister,
                                  child: const Text('Register'),
                                )
                              : OutlinedButton.icon(
                                  onPressed: provider.logoutAccount,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                    side: const BorderSide(
                                      color: AppColors.danger,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.logout_rounded,
                                    size: AppIconSize.sm,
                                  ),
                                  label: const Text('Logout'),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.shopping_bag_outlined,
                            color: AppColors.primaryDark,
                          ),
                          title: const Text('Cart'),
                          subtitle: Text(
                            '${provider.totalCartCount} items in cart',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => onSelectTab(CatalogTab.cart),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(
                            Icons.favorite_border_rounded,
                            color: AppColors.primaryDark,
                          ),
                          title: const Text('Saved'),
                          subtitle: Text(
                            '${provider.favoriteCount} saved products',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => onSelectTab(CatalogTab.saved),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
