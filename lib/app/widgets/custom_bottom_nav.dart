import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import '../theme/app_colors.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? bottomInset : 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        const Color(0xFF163525).withValues(alpha: 0.82),
                        const Color(0xFF0C2016).withValues(alpha: 0.78),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.82),
                        const Color(0xFFE9F8EE).withValues(alpha: 0.76),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: AppColors.glassBorder(isDark),
                width: 1.3,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDeep
                      .withValues(alpha: isDark ? 0.36 : 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  context,
                  0,
                  'হোম',
                  IconsaxPlusLinear.home_2,
                  IconsaxPlusBold.home_2,
                  isDark,
                ),
                _buildNavItem(
                  context,
                  1,
                  'বাগান',
                  IconsaxPlusLinear.tree,
                  IconsaxPlusBold.tree,
                  isDark,
                ),
                _buildNavItem(
                  context,
                  2,
                  'রুটিন',
                  IconsaxPlusLinear.calendar_tick,
                  IconsaxPlusBold.calendar_tick,
                  isDark,
                ),
                _buildNavItem(
                  context,
                  3,
                  'লাইব্রেরি',
                  IconsaxPlusLinear.book_1,
                  IconsaxPlusBold.book_1,
                  isDark,
                ),
                _buildNavItem(
                  context,
                  4,
                  'প্রোফাইল',
                  IconsaxPlusLinear.user_octagon,
                  IconsaxPlusBold.user_octagon,
                  isDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    String label,
    IconData outlineIcon,
    IconData filledIcon,
    bool isDark,
  ) {
    final isSelected = currentIndex == index;
    final activeColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final inactiveColor =
        isDark ? AppColors.darkTextHint : AppColors.textSecondary;

    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: isSelected
                ? LinearGradient(
                    colors: [
                      activeColor.withValues(alpha: isDark ? 0.28 : 0.16),
                      AppColors.leafSprout
                          .withValues(alpha: isDark ? 0.16 : 0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            border: isSelected
                ? Border.all(
                    color: activeColor.withValues(alpha: 0.35),
                    width: 1,
                  )
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutBack,
                child: Icon(
                  isSelected ? filledIcon : outlineIcon,
                  color: isSelected ? activeColor : inactiveColor,
                  size: 22,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  color: isSelected ? activeColor : inactiveColor,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
