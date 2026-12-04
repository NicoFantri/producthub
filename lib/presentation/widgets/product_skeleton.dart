import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius,
  });

  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  static const Color _shimmerHighlight = Color(0xFFF4F6F0);

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppRadius.badge;
    final animation = _ShimmerScope.maybeOf(context);
    if (animation == null) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.skeletonHighlight,
          borderRadius: radius,
        ),
      );
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final slide = animation.value * 2.8 - 1.4;
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: const Alignment(-1.0, -0.25),
              end: const Alignment(1.0, 0.25),
              colors: const [
                AppColors.skeletonHighlight,
                _shimmerHighlight,
                AppColors.skeletonHighlight,
              ],
              stops: const [0.08, 0.5, 0.92],
              transform: _SlidingGradientTransform(slide),
            ),
          ),
        );
      },
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform(this.slidePercent);

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0.0, 0.0);
  }
}

class _ShimmerScope extends StatefulWidget {
  const _ShimmerScope({required this.child});

  final Widget child;

  static Animation<double>? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShimmerControllerScope>()
        ?.notifier;
  }

  @override
  State<_ShimmerScope> createState() => _ShimmerScopeState();
}

class _ShimmerScopeState extends State<_ShimmerScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1450),
  )..repeat();

  late final Animation<double> _shimmerProgress = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.88, curve: Curves.easeInOutSine),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: _ShimmerControllerScope(
        notifier: _shimmerProgress,
        child: widget.child,
      ),
    );
  }
}

class _ShimmerControllerScope extends InheritedNotifier<Animation<double>> {
  const _ShimmerControllerScope({
    required Animation<double> super.notifier,
    required super.child,
  });
}

class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.18,
              child: SkeletonBox(
                height: double.infinity,
                borderRadius: AppRadius.control,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(width: 68, height: 11, borderRadius: AppRadius.pill),
                SkeletonBox(width: 34, height: 11, borderRadius: AppRadius.pill),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            const SkeletonBox(height: 14),
            const SizedBox(height: 6),
            const SkeletonBox(width: 96, height: 14),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SkeletonBox(width: 60, height: 18),
                SkeletonBox(width: 52, height: 18, borderRadius: AppRadius.pill),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({
    super.key,
    required this.crossAxisCount,
    required this.mainAxisExtent,
    this.itemCount = 6,
  });

  final int crossAxisCount;
  final double mainAxisExtent;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return _ShimmerScope(
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: AppSpacing.sm,
          mainAxisSpacing: AppSpacing.sm,
          mainAxisExtent: mainAxisExtent,
        ),
        itemBuilder: (context, index) => const ProductCardSkeleton(),
      ),
    );
  }
}

class ProductDetailSkeleton extends StatelessWidget {
  const ProductDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return _ShimmerScope(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.08,
              child: SkeletonBox(
                height: double.infinity,
                borderRadius: AppRadius.gallery,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                SkeletonBox(width: 86, height: 22, borderRadius: AppRadius.pill),
                const SizedBox(width: AppSpacing.xs),
                SkeletonBox(width: 64, height: 22, borderRadius: AppRadius.pill),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const SkeletonBox(height: 24),
            const SizedBox(height: AppSpacing.xs),
            const SkeletonBox(width: 210, height: 24),
            const SizedBox(height: AppSpacing.md),
            SkeletonBox(height: 64, borderRadius: AppRadius.card),
            const SizedBox(height: AppSpacing.lg),
            const SkeletonBox(width: 100, height: 16),
            const SizedBox(height: AppSpacing.sm),
            const SkeletonBox(height: 14),
            const SizedBox(height: AppSpacing.xs),
            const SkeletonBox(height: 14),
            const SizedBox(height: AppSpacing.xs),
            const SkeletonBox(width: 240, height: 14),
            const SizedBox(height: AppSpacing.lg),
            SkeletonBox(height: 120, borderRadius: AppRadius.card),
          ],
        ),
      ),
    );
  }
}
