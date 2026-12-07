import 'package:flutter/material.dart';
import '../theme/sentry_tokens.dart';

class SentryCard extends StatelessWidget {
  const SentryCard({
    super.key,
    required this.child,
    this.padding,
    this.radius,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? radius;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final r = radius ?? tokens.radiusCard;

    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(r),
        boxShadow: tokens.cardShadow,
        border: borderColor != null && borderWidth > 0
            ? Border.all(color: borderColor!, width: borderWidth)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );

    if (onTap == null) return box;

    return GestureDetector(
      onTap: onTap,
      child: box,
    );
  }
}

