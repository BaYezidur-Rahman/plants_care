import 'package:flutter/material.dart';
import 'glass_container.dart';

/// Backward-compatible alias that renders every AppCard with Botanical Glassmorphism.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final List<BoxShadow>? shadow;
  final double? borderRadius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.shadow,
    this.borderRadius,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: padding,
      margin: margin,
      tintColor: color,
      borderRadius: borderRadius ?? 22,
      onTap: onTap,
      onLongPress: onLongPress,
      child: child,
    );
  }
}
