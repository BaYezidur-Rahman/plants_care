import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../../controllers/gamification_controller.dart';
import '../../../controllers/garden_controller.dart';
import '../../../controllers/theme_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/bangla_numbers.dart';
import '../../../utils/constants.dart';
import '../../../widgets/botanical_background.dart';
import '../../../widgets/glass_container.dart';
import '../../home/controllers/home_controller.dart';

class ProfileView extends GetView<GamificationController> {
  final bool embedded;
  const ProfileView({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final gardenController = Get.find<GardenController>();
    final themeController = Get.find<ThemeController>();
    final homeController = Get.find<HomeController>();

    final body = SafeArea(
      bottom: !embedded,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          if (!embedded)
            const SliverAppBar(
              backgroundColor: Colors.transparent,
              title: Text('প্রোফাইল ও টুলস 🌿'),
              pinned: true,
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, embedded ? 12 : 4, 20, embedded ? 140 : 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildProfileHero(context, homeController),
                const SizedBox(height: 18),
                _buildStatsRow(context, gardenController),
                const SizedBox(height: 24),
                _buildCareHubSection(context),
                const SizedBox(height: 24),
                _buildSettingsSection(context, themeController),
                const SizedBox(height: 24),
                _buildAboutSection(context),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'গাছের যত্ন • ভার্সন ${AppConstants.appVersion}',
                    style: AppTextStyles.labelSmall(context),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );

    if (embedded) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: body,
      );
    }

    return BotanicalGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: body,
      ),
    );
  }

  Widget _buildProfileHero(
      BuildContext context, HomeController homeController) {
    return GlassCard(
      tintColor: AppColors.primary,
      borderRadius: 28,
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.leafGlowGradient,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.75),
                width: 2.5,
              ),
            ),
            child: const Center(
              child: Text('🌿', style: TextStyle(fontSize: 34)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    homeController.userName.value,
                    style: AppTextStyles.displayMedium(context)
                        .copyWith(fontSize: 21),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${homeController.gardenerType.value} • 📍 ${homeController.userCity.value}',
                    style: AppTextStyles.bodyMedium(context)
                        .copyWith(fontSize: 12.5),
                  ),
                  const SizedBox(height: 8),
                  GlassPill(
                    tintColor: AppColors.sun,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: Text(
                      '💎 ${BanglaNumbers.toBangla(controller.totalPoints.value.toString())} পয়েন্ট',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryFor(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.04);
  }

  Widget _buildStatsRow(
      BuildContext context, GardenController gardenController) {
    return Obx(() {
      final stats = gardenController.stats;
      final earned = controller.badges.where((b) => b.isEarned).length;
      return Row(
        children: [
          _statCard(
            context,
            'মোট গাছ',
            BanglaNumbers.toBangla('${stats['total']}'),
            IconsaxPlusBold.tree,
            AppColors.leafEmerald,
          ),
          const SizedBox(width: 10),
          _statCard(
            context,
            'অর্জিত ব্যাজ',
            BanglaNumbers.toBangla('$earned'),
            IconsaxPlusBold.award,
            AppColors.warning,
            onTap: () => Get.toNamed(AppRoutes.badges),
          ),
          const SizedBox(width: 10),
          _statCard(
            context,
            'স্ট্রিক',
            '${BanglaNumbers.toBangla('${controller.currentStreak.value}')} দিন',
            IconsaxPlusBold.flash_1,
            AppColors.error,
            onTap: () => Get.toNamed(AppRoutes.badges),
          ),
        ],
      );
    }).animate().fadeIn(delay: 100.ms);
  }

  Widget _statCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GlassCard(
        onTap: onTap,
        tintColor: color,
        borderRadius: 22,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(label, style: AppTextStyles.labelSmall(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildCareHubSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('স্মার্ট টুলস ও সাফল্য ✨',
            style: AppTextStyles.titleLarge(context)),
        const SizedBox(height: 10),
        _menuTile(
          context,
          IconsaxPlusBold.award,
          'সাফল্য ও ব্যাজ',
          'আপনার ১৫টি অর্জনের অগ্রগতি দেখুন',
          AppColors.sun,
          () => Get.toNamed(AppRoutes.badges),
        ),
        _menuTile(
          context,
          IconsaxPlusBold.scan,
          'AI গাছ শনাক্তকরণ',
          'ছবি তুলে যেকোনো গাছের নাম ও যত্ন জানুন',
          AppColors.leafJade,
          () => Get.toNamed(AppRoutes.plantIdentifier),
        ),
        _menuTile(
          context,
          IconsaxPlusBold.magic_star,
          'পাতা AI বিশেষজ্ঞ',
          'রোগ, পোকা ও জৈব সার নিয়ে চ্যাট করুন',
          AppColors.leafEmerald,
          () => Get.toNamed(AppRoutes.aiChat),
        ),
        _menuTile(
          context,
          IconsaxPlusBold.refresh_circle,
          'কম্পোস্ট ট্র্যাকার',
          'জৈব সার তৈরির সময় ও গাইড দেখুন',
          AppColors.soil,
          () => Get.toNamed(AppRoutes.compost),
        ),
      ],
    );
  }

  Widget _buildSettingsSection(
      BuildContext context, ThemeController themeController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('সেটিংস ও ডাটা ⚙️', style: AppTextStyles.titleLarge(context)),
        const SizedBox(height: 10),
        Obx(
          () => GlassCard(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            borderRadius: 20,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                themeController.isDark
                    ? IconsaxPlusBold.moon
                    : IconsaxPlusBold.sun_1,
                color: AppColors.primaryFor(context),
              ),
              title: Text('ডার্ক গ্লাস মোড',
                  style: AppTextStyles.titleMedium(context)),
              subtitle: Text(
                themeController.isDark
                    ? 'রাতের প্রশান্ত বনাঞ্চল থিম চালু আছে'
                    : 'সকালের শিশির থিম চালু আছে',
                style: AppTextStyles.labelSmall(context),
              ),
              value: themeController.isDark,
              activeTrackColor: AppColors.primary,
              onChanged: (_) => themeController.toggleTheme(),
            ),
          ),
        ),
        _menuTile(
          context,
          IconsaxPlusBold.setting_2,
          'অ্যাপ সেটিংস',
          'নাম, শহর, থিম ও ভাষা পরিবর্তন করুন',
          AppColors.primaryFor(context),
          () => Get.toNamed(AppRoutes.settings),
        ),
        _menuTile(
          context,
          IconsaxPlusBold.cloud_change,
          'ব্যাকআপ ও রিস্টোর',
          'আপনার বাগানের ডাটা JSON হিসেবে সংরক্ষণ করুন',
          AppColors.water,
          () => Get.toNamed(AppRoutes.backup),
        ),
      ],
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('অ্যাপ তথ্য 🌿', style: AppTextStyles.titleLarge(context)),
        const SizedBox(height: 10),
        _menuTile(
          context,
          IconsaxPlusBold.info_circle,
          'আমাদের সম্পর্কে',
          'গাছের যত্ন • PlantCare Pro সম্পর্কে জানুন',
          AppColors.leafSprout,
          () => Get.bottomSheet(
            GlassBottomSheet(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🌿✨', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 10),
                  Text('গাছের যত্ন (PlantCare Pro)',
                      style: AppTextStyles.titleLarge(context)),
                  const SizedBox(height: 8),
                  Text(
                    'বাংলাদেশ ও দক্ষিণ এশিয়ার বাগানিদের জন্য তৈরি সম্পূর্ণ অফলাইন-প্রথম গ্লাসমরফিজম প্ল্যান্ট কেয়ার সঙ্গী।',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium(context),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    child: const Text('ঠিক আছে'),
                  ),
                ],
              ),
            ),
            backgroundColor: Colors.transparent,
          ),
        ),
      ],
    );
  }

  Widget _menuTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback onTap,
  ) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 20,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.titleMedium(context)),
                Text(subtitle, style: AppTextStyles.labelSmall(context)),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textHintFor(context),
          ),
        ],
      ),
    );
  }
}
