import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/botanical_background.dart';
import '../../../widgets/glass_container.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BotanicalGlassBackground(
        leafCount: 15,
        intense: true,
        child: SafeArea(
          child: Stack(
            children: [
              PageView(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                children: [
                  _buildFeaturePage(
                    context,
                    emoji: '🌿',
                    accent: AppColors.leafEmerald,
                    badge: 'স্বাগতম',
                    title: 'গাছের যত্ন',
                    subtitle: 'আপনার বাগানের জীবন্ত ডিজিটাল সঙ্গী',
                    highlights: const [
                      'প্রতিটি গাছের স্বাস্থ্য ও বয়স ট্র্যাক করুন',
                      'পানি, সার ও ছাঁটাইয়ের স্মার্ট রিমাইন্ডার',
                      'প্রকৃতির ছোঁয়ায় শান্ত গ্লাসি অভিজ্ঞতা',
                    ],
                  ),
                  _buildFeaturePage(
                    context,
                    emoji: '🤖',
                    accent: AppColors.leafJade,
                    badge: 'AI বিশেষজ্ঞ',
                    title: 'পাতা AI ও স্ক্যানার',
                    subtitle: 'ছবি ও প্রশ্নেই পান তাৎক্ষণিক উদ্ভিদ পরামর্শ',
                    highlights: const [
                      'অচেনা গাছ মুহূর্তেই শনাক্ত করুন',
                      'পাতা হলুদ বা পোকার জৈব সমাধান জানুন',
                      'ইন্টারনেট ছাড়াও বাংলায় গাইডলাইন পান',
                    ],
                  ),
                  _buildFeaturePage(
                    context,
                    emoji: '💧',
                    accent: AppColors.water,
                    badge: 'স্মার্ট রুটিন',
                    title: 'আবহাওয়া-ভিত্তিক যত্ন',
                    subtitle: 'বৃষ্টির দিনে পানি সাশ্রয়, গরমে বাড়তি সতর্কতা',
                    highlights: const [
                      'এক ট্যাপে সব গাছের জন্য দৈনিক রুটিন',
                      'বৃষ্টির পূর্বাভাসে স্বয়ংক্রিয় রিশিডিউল',
                      'প্রতিটি যত্নে পয়েন্ট, স্ট্রিক ও ব্যাজ অর্জন',
                    ],
                  ),
                  _buildFeaturePage(
                    context,
                    emoji: '📚',
                    accent: AppColors.soil,
                    badge: 'তথ্য ভাণ্ডার',
                    title: 'বাংলাদেশি বাগান লাইব্রেরি',
                    subtitle: '৫০+ গাছ, জৈব সার রেসিপি, সাথী রোপণ ও কম্পোস্ট',
                    highlights: const [
                      'আম, পেয়ারা, গোলাপ, তুলসীসহ দেশি গাছের গাইড',
                      'নিম স্প্রে ও কলার খোসার ঘরোয়া জৈব রেসিপি',
                      'কম্পোস্ট ট্র্যাকারে জৈব সার তৈরির কাউন্টডাউন',
                    ],
                  ),
                  _buildSetupPage(context),
                ],
              ),

              // Skip Glass Pill
              Obx(() {
                if (controller.currentPage.value < 4) {
                  return Positioned(
                    top: 12,
                    right: 18,
                    child: GlassPill(
                      onTap: controller.skip,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Text(
                        'এড়িয়ে যান →',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryFor(context),
                        ),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),

              // Bottom Controls
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Obx(() {
                  final page = controller.currentPage.value;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      page > 0
                          ? GlassPill(
                              onTap: controller.previous,
                              padding: const EdgeInsets.all(12),
                              child: Icon(
                                IconsaxPlusLinear.arrow_left_2,
                                size: 20,
                                color: AppColors.textPrimaryFor(context),
                              ),
                            )
                          : const SizedBox(width: 46),
                      _buildProgressDots(context),
                      page < 4
                          ? GestureDetector(
                              onTap: controller.next,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 12),
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.3),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'পরবর্তী',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(
                                      IconsaxPlusLinear.arrow_right_3,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox(width: 46),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressDots(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Obx(() {
          final isSelected = controller.currentPage.value == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 8,
            width: isSelected ? 26 : 8,
            decoration: BoxDecoration(
              gradient: isSelected ? AppColors.primaryGradient : null,
              color: isSelected
                  ? null
                  : AppColors.textHintFor(context).withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(6),
            ),
          );
        });
      }),
    );
  }

  Widget _buildFeaturePage(
    BuildContext context, {
    required String emoji,
    required Color accent,
    required String badge,
    required String title,
    required String subtitle,
    required List<String> highlights,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 96),
        child: GlassCard(
          tintColor: accent,
          borderRadius: 32,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassPill(
                tintColor: accent,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      accent.withValues(alpha: 0.28),
                      accent.withValues(alpha: 0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 54)),
                ),
              ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.displayMedium(context),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(context),
              ),
              const SizedBox(height: 24),
              ...highlights.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.check_rounded, size: 15, color: accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item,
                          style: AppTextStyles.bodyLarge(context)
                              .copyWith(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 380.ms).slideY(begin: 0.06),
      ),
    );
  }

  Widget _buildSetupPage(BuildContext context) {
    final gardenerTypes = [
      '🌱 নতুন চাষি',
      '🌿 শখের বাগানি',
      '🌳 অভিজ্ঞ কৃষক',
      '🏠 ছাদ বাগানি',
    ];
    final plantTypes = [
      '🍎 ফলের গাছ',
      '🥬 সবজি',
      '🌸 ফুলের গাছ',
      '🌿 ভেষজ',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 100),
      child: GlassCard(
        borderRadius: 32,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  const Text('🌱', style: TextStyle(fontSize: 44)),
                  const SizedBox(height: 8),
                  Text('আপনার বাগান সাজিয়ে নিই',
                      style: AppTextStyles.displayMedium(context)),
                  const SizedBox(height: 4),
                  Text('আপনার পছন্দ অনুযায়ী অভিজ্ঞতা তৈরি করবো',
                      style: AppTextStyles.bodyMedium(context)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: controller.nameController,
              decoration: const InputDecoration(
                prefixIcon: Icon(IconsaxPlusLinear.user),
                hintText: 'আপনার নাম (যেমন: বায়েজিদ)',
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller.cityController,
              decoration: const InputDecoration(
                prefixIcon: Icon(IconsaxPlusLinear.location),
                hintText: 'আপনার শহর (যেমন: ঢাকা)',
              ),
            ),
            const SizedBox(height: 22),
            Text('আপনি কেমন বাগানি?',
                style: AppTextStyles.titleMedium(context)),
            const SizedBox(height: 10),
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: gardenerTypes.map((label) {
                  final selected =
                      controller.selectedGardenerType.value == label;
                  return GlassPill(
                    selected: selected,
                    onTap: () => controller.selectedGardenerType.value = label,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? Colors.white
                            : AppColors.textPrimaryFor(context),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            Text('কোন ধরনের গাছ পছন্দ?',
                style: AppTextStyles.titleMedium(context)),
            const SizedBox(height: 10),
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: plantTypes.map((label) {
                  final selected =
                      controller.selectedPlantTypes.contains(label);
                  return GlassPill(
                    selected: selected,
                    onTap: () {
                      if (selected) {
                        controller.selectedPlantTypes.remove(label);
                      } else {
                        controller.selectedPlantTypes.add(label);
                      }
                    },
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? Colors.white
                            : AppColors.textPrimaryFor(context),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 18),
            Obx(
              () => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: controller.seedStarterPlants.value,
                onChanged: (v) => controller.seedStarterPlants.value = v,
                activeTrackColor: AppColors.primary,
                title: Text(
                  '৩টি নমুনা গাছ দিয়ে শুরু করুন',
                  style: AppTextStyles.titleMedium(context)
                      .copyWith(fontSize: 14),
                ),
                subtitle: Text(
                  'তুলসী, বেলী ফুল ও টমেটো + আজকের রুটিন যুক্ত হবে',
                  style: AppTextStyles.labelSmall(context),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Obx(
              () => SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: controller.isFinishing.value
                      ? null
                      : controller.finishOnboarding,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: controller.isFinishing.value
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.2,
                              ),
                            )
                          : const Text(
                              'বাগানে প্রবেশ করুন 🌿',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
