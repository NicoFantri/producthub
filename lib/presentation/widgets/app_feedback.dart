import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';

abstract final class AppFeedback {
  static void show(
    BuildContext context, {
    required String message,
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: Duration(milliseconds: isError ? 3400 : 2400),
          backgroundColor: AppColors.surface,
          elevation: 4,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 10,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.pill,
            side: BorderSide(
              color: isError
                  ? AppColors.danger.withValues(alpha: 0.4)
                  : AppColors.primary,
            ),
          ),
          content: _FeedbackContent(message: message, isError: isError),
        ),
      );
  }
}

class _FeedbackContent extends StatelessWidget {
  const _FeedbackContent({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        _AnimatedStatusBadge(isError: isError),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _AnimatedStatusBadge extends StatelessWidget {
  const _AnimatedStatusBadge({required this.isError});

  final bool isError;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        final scale = 0.72 + (0.28 * Curves.easeOutBack.transform(progress));
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isError ? AppColors.dangerSoft : AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: isError
                ? const Icon(
                    Icons.error_outline_rounded,
                    size: 17,
                    color: AppColors.danger,
                  )
                : CustomPaint(painter: _CheckmarkPainter(progress)),
          ),
        );
      },
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  const _CheckmarkPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final p1 = Offset(size.width * 0.27, size.height * 0.52);
    final p2 = Offset(size.width * 0.44, size.height * 0.69);
    final p3 = Offset(size.width * 0.74, size.height * 0.35);

    final path = Path()..moveTo(p1.dx, p1.dy);
    if (progress <= 0.45) {
      final t = (progress / 0.45).clamp(0.0, 1.0);
      final current = Offset.lerp(p1, p2, t)!;
      path.lineTo(current.dx, current.dy);
    } else {
      final t = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
      final current = Offset.lerp(p2, p3, t)!;
      path
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(current.dx, current.dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
