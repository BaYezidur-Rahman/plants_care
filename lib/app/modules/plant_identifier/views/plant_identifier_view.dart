import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:image_picker/image_picker.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/bangla_numbers.dart';
import '../../../widgets/botanical_background.dart';
import '../../../widgets/glass_container.dart';
import '../controllers/plant_identifier_controller.dart';

class PlantIdentifierView extends GetView<PlantIdentifierController> {
  const PlantIdentifierView({super.key});

  @override
  Widget build(BuildContext context) {
    return BotanicalGlassBackground(
      intense: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('গাছ শনাক্তকরণ 🔍'),
        ),
        body: Obx(() {
          switch (controller.state.value) {
            case IdentifierState.idle:
              return _buildIdleState(context);
            case IdentifierState.loading:
              return _buildLoadingState(context);
            case IdentifierState.success:
              return _buildSuccessState(context);
            case IdentifierState.notPlant:
              return _buildErrorLayout(
                context,
                '🍃',
                'গাছ খুঁজে পাওয়া যায়নি',
                'অনুগ্রহ করে গাছের পাতার একটি পরিষ্কার ছবি তুলে আবার চেষ্টা করুন',
              );
            case IdentifierState.error:
              return _buildErrorLayout(
                context,
                '⚠️',
                'শনাক্ত করতে সমস্যা হয়েছে',
                'অনুগ্রহ করে আবার চেষ্টা করুন',
              );
          }
        }),
      ),
    );
  }

  Widget _buildIdleState(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          GlassCard(
            borderRadius: 30,
            padding: const EdgeInsets.all(26),
            tintColor: AppColors.leafJade,
            child: Column(
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.leafGlowGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.leafSprout.withValues(alpha: 0.35),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(IconsaxPlusBold.scan,
                        size: 50, color: Colors.white),
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      begin: const Offset(0.96, 0.96),
                      end: const Offset(1.04, 1.04),
                      duration: 1800.ms,
                    ),
                const SizedBox(height: 22),
                Text(
                  'অচেনা গাছ মুহূর্তেই চিনুন',
                  style: AppTextStyles.titleLarge(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'গাছের পাতা বা ফুলের ছবি তুলুন অথবা গ্যালারি থেকে বেছে নিন — নাম, পানি ও রোদের নিয়ম জানতে পারবেন',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium(context),
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            controller.pickImage(ImageSource.camera),
                        icon: const Icon(IconsaxPlusBold.camera, size: 18),
                        label: const Text('ক্যামেরা'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            controller.pickImage(ImageSource.gallery),
                        icon: Icon(IconsaxPlusBold.gallery,
                            size: 18, color: AppColors.primaryFor(context)),
                        label: Text(
                          'গ্যালারি',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryFor(context),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                          side: BorderSide(color: AppColors.primaryFor(context)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: controller.runQuickDemoScan,
                  icon: Icon(IconsaxPlusLinear.magic_star,
                      size: 18, color: AppColors.primaryFor(context)),
                  label: Text(
                    'নমুনা গাছ স্ক্যান করে দেখুন ✨',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryFor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Obx(() {
            if (controller.history.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('সাম্প্রতিক শনাক্তকরণ 🌿',
                    style: AppTextStyles.titleMedium(context)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: controller.history.map((item) {
                    return GlassPill(
                      child: Text(
                        '🌱 ${item['name'] ?? ''}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryFor(context),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: GlassCard(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text('পাতা বিশ্লেষণ করা হচ্ছে...',
                style: AppTextStyles.titleLarge(context)),
            const SizedBox(height: 6),
            Text('অনুগ্রহ করে একটু অপেক্ষা করুন 🌿',
                style: AppTextStyles.bodyMedium(context)),
          ],
        ),
      ).animate().fadeIn(),
    );
  }

  Widget _buildSuccessState(BuildContext context) {
    final data = controller.result.value!;
    final care = (data['careBasics'] as Map?) ?? {};
    final confidence = (data['confidence'] as num?)?.round() ?? 80;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: GlassCard(
        borderRadius: 28,
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (controller.selectedImageBytes.value != null &&
                controller.selectedImageBytes.value!.length > 256)
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.memory(
                    controller.selectedImageBytes.value!,
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((data['plantNameBn'] ?? '').toString(),
                          style: AppTextStyles.displayMedium(context)),
                      Text((data['plantName'] ?? '').toString(),
                          style: AppTextStyles.bodyMedium(context)),
                    ],
                  ),
                ),
                GlassPill(
                  tintColor: AppColors.success,
                  child: Text(
                    '${BanglaNumbers.toBangla(confidence.toString())}% নিশ্চিত',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              (data['description'] ?? '').toString(),
              style: AppTextStyles.bodyLarge(context),
            ),
            const SizedBox(height: 20),
            Text('মৌলিক যত্ন 🌿', style: AppTextStyles.titleMedium(context)),
            const SizedBox(height: 10),
            _infoRow(context, IconsaxPlusLinear.drop,
                'পানি: ${care['water'] ?? '-'}'),
            _infoRow(context, IconsaxPlusLinear.sun_1,
                'আলো: ${care['sunlight'] ?? '-'}'),
            _infoRow(context, IconsaxPlusLinear.status,
                'মাটি: ${care['soil'] ?? '-'}'),
            if (data['funFact'] != null) ...[
              const SizedBox(height: 14),
              GlassCard(
                tintColor: AppColors.leafSprout,
                padding: const EdgeInsets.all(14),
                child: Text(
                  '💡 ${data['funFact']}',
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    color: AppColors.textPrimaryFor(context),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: controller.addIdentifiedToGarden,
              icon: const Icon(IconsaxPlusBold.add),
              label: const Text('আমার বাগানে যোগ করুন 🌱'),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: controller.reset,
                child: const Text('আরেকটি গাছ স্ক্যান করুন'),
              ),
            ),
          ],
        ),
      ).animate().fadeIn().slideY(begin: 0.06),
    );
  }

  Widget _buildErrorLayout(
      BuildContext context, String emoji, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 56)),
              const SizedBox(height: 14),
              Text(title, style: AppTextStyles.titleLarge(context)),
              const SizedBox(height: 8),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium(context)),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: controller.reset,
                child: const Text('আবার চেষ্টা করুন'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primaryFor(context)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppTextStyles.bodyLarge(context))),
        ],
      ),
    );
  }
}
