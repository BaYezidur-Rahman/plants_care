import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/library_controller.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/glass_container.dart';

class CompanionGuideTab extends GetView<LibraryController> {
  const CompanionGuideTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 150),
        itemCount: controller.companions.length,
        itemBuilder: (context, index) {
          final item = controller.companions[index] as Map<String, dynamic>;
          return GlassCard(
            margin: const EdgeInsets.only(bottom: 14),
            tintColor: AppColors.leafJade,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🌱', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        (item['plant'] ?? '').toString(),
                        style: AppTextStyles.titleLarge(context),
                      ),
                    ),
                    GlassPill(
                      tintColor: AppColors.success,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      child: Text(
                        '🤝 ${item['companion'] ?? ''}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '✨ উপকারিতা: ${item['benefit'] ?? ''}',
                  style: AppTextStyles.bodyLarge(context).copyWith(fontSize: 14),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '🚫 দূরে রাখুন: ${item['avoid'] ?? ''}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}
