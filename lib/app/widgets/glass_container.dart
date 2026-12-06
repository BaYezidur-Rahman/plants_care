import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'plant_image_io.dart' if (dart.library.html) 'plant_image_web.dart';

/// Frosted Botanical Glassmorphism container with specular border & gentle depth.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? tintColor;
  final double borderRadius;
  final double blurSigma;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Border? border;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.tintColor,
    this.borderRadius = 24,
    this.blurSigma = 14,
    this.onTap,
    this.onLongPress,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final topColor = tintColor != null
        ? Color.alphaBlend(
            tintColor!.withValues(alpha: isDark ? 0.20 : 0.12),
            AppColors.glassFillTop(isDark),
          )
        : AppColors.glassFillTop(isDark);

    final bottomColor = tintColor != null
        ? Color.alphaBlend(
            tintColor!.withValues(alpha: isDark ? 0.12 : 0.06),
            AppColors.glassFillBottom(isDark),
          )
        : AppColors.glassFillBottom(isDark);

    final radius = BorderRadius.circular(borderRadius);

    final cardContent = Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          colors: [topColor, bottomColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: border ??
            Border.all(
              color: tintColor != null
                  ? tintColor!.withValues(alpha: isDark ? 0.34 : 0.28)
                  : AppColors.glassBorder(isDark),
              width: 1.2,
            ),
        boxShadow: [
          BoxShadow(
            color: (tintColor ?? AppColors.primaryDeep)
                .withValues(alpha: isDark ? 0.24 : 0.08),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              onLongPress: onLongPress,
              borderRadius: radius,
              splashColor:
                  AppColors.primaryFor(context).withValues(alpha: 0.12),
              highlightColor:
                  AppColors.primaryFor(context).withValues(alpha: 0.06),
              child: Padding(
                padding: padding ?? const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );

    if (margin != null) {
      return Padding(padding: margin!, child: cardContent);
    }
    return cardContent;
  }
}

/// Compact frosted glass pill for badges, filter chips, and quick triggers.
class GlassPill extends StatelessWidget {
  final Widget child;
  final Color? tintColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool selected;

  const GlassPill({
    super.key,
    required this.child,
    this.tintColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final active = tintColor ?? AppColors.primaryFor(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(30),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: selected
                    ? AppColors.primaryGradient
                    : LinearGradient(
                        colors: [
                          AppColors.glassFillTop(isDark),
                          AppColors.glassFillBottom(isDark),
                        ],
                      ),
                border: Border.all(
                  color: selected
                      ? active.withValues(alpha: 0.8)
                      : AppColors.glassBorder(isDark),
                  width: 1.1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: active.withValues(alpha: 0.28),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Frosted modal bottom sheet wrapper that adapts cleanly to light and dark modes.
class GlassBottomSheet extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassBottomSheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(24, 14, 24, 28),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            gradient: LinearGradient(
              colors: isDark
                  ? [
                      const Color(0xFF132D1F).withValues(alpha: 0.94),
                      const Color(0xFF0A1B12).withValues(alpha: 0.96),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.92),
                      const Color(0xFFECF9F1).withValues(alpha: 0.95),
                    ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            border: Border(
              top: BorderSide(
                color: AppColors.glassBorder(isDark),
                width: 1.4,
              ),
            ),
          ),
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4.5,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: AppColors.textHintFor(context).withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Cross-platform safe plant image widget (handles local file on mobile/desktop,
/// graceful botanical emoji fallback on web or when missing).
class PlantPhotoBox extends StatelessWidget {
  final String? photoPath;
  final String category;
  final double emojiSize;
  final BorderRadius? borderRadius;

  const PlantPhotoBox({
    super.key,
    required this.photoPath,
    required this.category,
    this.emojiSize = 38,
    this.borderRadius,
  });

  static String categoryEmoji(String cat) {
    switch (cat) {
      case 'ফলের গাছ':
        return '🥭';
      case 'সবজি':
        return '🥬';
      case 'ফুলের গাছ':
        return '🌺';
      case 'ভেষজ':
        return '🌿';
      default:
        return '🪴';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(18);

    final fallback = Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          colors: isDark
              ? [
                  const Color(0xFF1D4A33).withValues(alpha: 0.8),
                  const Color(0xFF103121).withValues(alpha: 0.9),
                ]
              : [
                  const Color(0xFFD7F5E3),
                  const Color(0xFFB3E8CB),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          categoryEmoji(category),
          style: TextStyle(fontSize: emojiSize),
        ),
      ),
    );

    if (kIsWeb || photoPath == null || photoPath!.isEmpty) {
      return fallback;
    }

    return ClipRRect(
      borderRadius: radius,
      child: buildLocalPlantImage(photoPath!, fallback),
    );
  }
}
