import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../../controllers/gamification_controller.dart';
import '../../../data/models/badge_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/bangla_numbers.dart';
import '../../../utils/date_helpers.dart';
import '../../../widgets/botanical_background.dart';
import '../../../widgets/glass_container.dart';

class BadgesView extends GetView<GamificationController> {
  const BadgesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BotanicalGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('সাফল্য ও ব্যাজ 🏆')),
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildStreakHeader(context)),
            Obx(
              () => SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.78,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        _buildBadgeItem(context, controller.badges[index]),
                    childCount: controller.badges.length,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakHeader(BuildContext context) {
    return Obx(
      () => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        child: GlassCard(
          tintColor: AppColors.primary,
          borderRadius: 26,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _streakStat(
                context,
                '🔥 বর্তমান স্ট্রিক',
                '${BanglaNumbers.toBangla(controller.currentStreak.value.toString())} দিন',
              ),
              Container(
                width: 1,
                height: 38,
                color: AppColors.textHintFor(context).withValues(alpha: 0.25),
              ),
              _streakStat(
                context,
                '⭐ সেরা স্ট্রিক',
                '${BanglaNumbers.toBangla(controller.longestStreak.value.toString())} দিন',
              ),
              Container(
                width: 1,
                height: 38,
                color: AppColors.textHintFor(context).withValues(alpha: 0.25),
              ),
              _streakStat(
                context,
                '💎 পয়েন্ট',
                BanglaNumbers.toBangla(controller.totalPoints.value.toString()),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _streakStat(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: AppColors.primaryFor(context),
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.labelSmall(context)),
      ],
    );
  }

  Widget _buildBadgeItem(BuildContext context, BadgeModel badge) {
    final isEarned = badge.isEarned;
    final progress =
        (badge.currentCount / (badge.requiredCount == 0 ? 1 : badge.requiredCount))
            .clamp(0.0, 1.0);
    final badgeColor = Color(badge.iconColor);

    return GlassCard(
      onTap: () => _showBadgeDetail(context, badge),
      padding: const EdgeInsets.all(10),
      borderRadius: 22,
      tintColor: isEarned ? badgeColor : null,
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Opacity(
                opacity: isEarned ? 1.0 : 0.35,
                child: Text(
                  badge.iconEmoji,
                  style: const TextStyle(fontSize: 38),
                ),
              ),
            ),
          ),
          Text(
            badge.nameBn,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: isEarned ? FontWeight.w800 : FontWeight.w500,
              color: isEarned
                  ? AppColors.textPrimaryFor(context)
                  : AppColors.textHintFor(context),
            ),
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: isEarned ? 1.0 : progress,
              minHeight: 4.5,
              backgroundColor:
                  AppColors.textHintFor(context).withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                isEarned ? AppColors.success : badgeColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showBadgeDetail(BuildContext context, BadgeModel badge) {
    Get.bottomSheet(
      GlassBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(badge.iconEmoji, style: const TextStyle(fontSize: 62)),
            const SizedBox(height: 12),
            Text(badge.nameBn, style: AppTextStyles.titleLarge(context)),
            const SizedBox(height: 6),
            Text(
              badge.descriptionBn,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context),
            ),
            const SizedBox(height: 18),
            if (badge.isEarned && badge.earnedDate != null)
              GlassPill(
                tintColor: AppColors.success,
                child: Text(
                  '✅ অর্জিত: ${DateHelpers.banglaDate(badge.earnedDate!)}',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else
              GlassPill(
                child: Text(
                  'অগ্রগতি: ${BanglaNumbers.toBangla(badge.currentCount.toString())}/${BanglaNumbers.toBangla(badge.requiredCount.toString())}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimaryFor(context),
                  ),
                ),
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }
}
