import 'package:flutter/material.dart';

class AppColors {
  // Core Botanical Emerald & Forest Palette
  static const primary = Color(0xFF1B7A4E);
  static const primaryDeep = Color(0xFF0F4C30);
  static const primaryLight = Color(0xFF40B87D);
  static const accent = Color(0xFF7CE0AE);
  static const accentWarm = Color(0xFFD9F7E6);

  // Leaf Color Animation Spectrum (Living Foliage Morphing)
  static const leafEmerald = Color(0xFF1F8A56);
  static const leafSprout = Color(0xFF52C482);
  static const leafJade = Color(0xFF2EA88D);
  static const leafSunlit = Color(0xFFA3DF72);
  static const leafDewGold = Color(0xFFE0C86B);

  static const List<Color> leafAnimationColorsLight = [
    leafEmerald,
    leafSprout,
    leafJade,
    leafSunlit,
    leafDewGold,
  ];

  static const List<Color> leafAnimationColorsDark = [
    Color(0xFF39C682),
    Color(0xFF66E6A4),
    Color(0xFF2CC2A8),
    Color(0xFFA2E87A),
    Color(0xFF72D6B8),
  ];

  // Light Mode Surfaces ("Morning Dew Conservatory")
  static const background = Color(0xFFEEF8F1);
  static const backgroundAlt = Color(0xFFDFF2E5);
  static const surface = Color(0xFFFFFFFF);
  static const cardBg = Color(0xB8FFFFFF);
  static const textPrimary = Color(0xFF102A1C);
  static const textSecondary = Color(0xFF3A5F49);
  static const textHint = Color(0xFF6D917B);
  static const divider = Color(0xFFD3ECDC);

  // Dark Mode Surfaces ("Moonlit Rainforest Glass")
  static const darkBackground = Color(0xFF07160E);
  static const darkBackgroundAlt = Color(0xFF0E2519);
  static const darkSurface = Color(0xFF122C1E);
  static const darkCardBg = Color(0x94163424);
  static const darkPrimary = Color(0xFF4CD693);
  static const darkTextPrimary = Color(0xFFEAF9F0);
  static const darkTextSecondary = Color(0xFFA6D4BA);
  static const darkTextHint = Color(0xFF6BA688);
  static const darkIcons = Color(0xFF8BE5B6);
  static const darkDivider = Color(0xFF1F4230);

  // Semantic Botanical Accents
  static const warning = Color(0xFFF39C4F);
  static const error = Color(0xFFE65F5C);
  static const success = Color(0xFF2EAD6B);
  static const water = Color(0xFF38B6E8);
  static const soil = Color(0xFFC77D3B);
  static const sun = Color(0xFFF7B731);

  // Gradients
  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF1B7A4E), Color(0xFF38B676)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const leafGlowGradient = LinearGradient(
    colors: [Color(0xFF15613E), Color(0xFF2FA96E), Color(0xFF6CE0A5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const lightCanvasGradient = LinearGradient(
    colors: [
      Color(0xFFF1FBF4),
      Color(0xFFDEF4E6),
      Color(0xFFE8F7EB),
      Color(0xFFF4FAF1),
    ],
    stops: [0.0, 0.35, 0.72, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const darkCanvasGradient = LinearGradient(
    colors: [
      Color(0xFF06130C),
      Color(0xFF0B2216),
      Color(0xFF102D1E),
      Color(0xFF081A11),
    ],
    stops: [0.0, 0.35, 0.72, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Adaptive helpers
  static Color primaryFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkPrimary : primary;

  static Color textPrimaryFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkTextPrimary
          : textPrimary;

  static Color textSecondaryFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkTextSecondary
          : textSecondary;

  static Color textHintFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextHint : textHint;

  static Color getCardColor(bool isDark) => isDark ? darkCardBg : cardBg;

  static Color getTextColor(bool isDark) =>
      isDark ? darkTextPrimary : textPrimary;

  static Color glassBorder(bool isDark) => isDark
      ? Colors.white.withValues(alpha: 0.14)
      : Colors.white.withValues(alpha: 0.78);

  static Color glassFillTop(bool isDark) => isDark
      ? const Color(0xFF1B3F2C).withValues(alpha: 0.56)
      : Colors.white.withValues(alpha: 0.72);

  static Color glassFillBottom(bool isDark) => isDark
      ? const Color(0xFF0E2418).withValues(alpha: 0.40)
      : const Color(0xFFF0FBF4).withValues(alpha: 0.44);
}
