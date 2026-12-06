import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/library_controller.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/bangla_numbers.dart';
import '../../../widgets/glass_container.dart';

class OrganicRecipesTab extends GetView<LibraryController> {
  const OrganicRecipesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 150),
        itemCount: controller.recipes.length,
        itemBuilder: (context, index) {
          final recipe = controller.recipes[index] as Map<String, dynamic>;
          final cat = recipe['category']?.toString();
          final color = _getCategoryColor(cat);
          final mins = (recipe['prepTimeMinutes'] as num?)?.toInt() ?? 10;

          return GlassCard(
            margin: const EdgeInsets.only(bottom: 14),
            tintColor: color,
            onTap: () => _showRecipeDetail(context, recipe, color),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      _getCategoryIcon(cat),
                      style: const TextStyle(fontSize: 26),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (recipe['nameBn'] ?? '').toString(),
                        style: AppTextStyles.titleMedium(context),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${cat ?? 'জৈব'} • ${_formatPrepTime(mins)} • ${recipe['frequency'] ?? ''}',
                        style: AppTextStyles.bodyMedium(context)
                            .copyWith(fontSize: 12),
                      ),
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
        },
      );
    });
  }

  String _formatPrepTime(int minutes) {
    if (minutes >= 1440) {
      final days = (minutes / 1440).round();
      return '${BanglaNumbers.toBangla(days.toString())} দিন';
    }
    if (minutes >= 60) {
      final hrs = (minutes / 60).round();
      return '${BanglaNumbers.toBangla(hrs.toString())} ঘণ্টা';
    }
    return '${BanglaNumbers.toBangla(minutes.toString())} মিনিট';
  }

  void _showRecipeDetail(
      BuildContext context, Map<String, dynamic> recipe, Color color) {
    final ingredients = (recipe['ingredients'] as List<dynamic>? ?? []);
    final steps = (recipe['steps'] as List<dynamic>? ?? []);
    final plants = (recipe['suitablePlants'] as List<dynamic>? ?? []);

    Get.bottomSheet(
      GlassBottomSheet(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(_getCategoryIcon(recipe['category']?.toString()),
                      style: const TextStyle(fontSize: 34)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (recipe['nameBn'] ?? '').toString(),
                          style: AppTextStyles.titleLarge(context),
                        ),
                        Text(
                          '${recipe['category'] ?? ''} • ${recipe['frequency'] ?? ''}',
                          style: AppTextStyles.bodyMedium(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text('উপকরণ 🥣', style: AppTextStyles.titleMedium(context)),
              const SizedBox(height: 8),
              ...ingredients.map((ing) {
                final m = ing as Map<String, dynamic>;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${m['item']} — ${m['amount']} ${m['unit']}',
                    style: AppTextStyles.bodyLarge(context),
                  ),
                );
              }),
              const SizedBox(height: 16),
              Text('প্রস্তুত প্রণালি 📋',
                  style: AppTextStyles.titleMedium(context)),
              const SizedBox(height: 8),
              ...steps.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '${BanglaNumbers.toBangla((entry.key + 1).toString())}. ${entry.value}',
                    style: AppTextStyles.bodyLarge(context),
                  ),
                );
              }),
              if (plants.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text('উপযোগী গাছ: ${plants.join(', ')}',
                    style: AppTextStyles.bodyMedium(context)),
              ],
              if (recipe['precautions'] != null) ...[
                const SizedBox(height: 14),
                GlassCard(
                  tintColor: AppColors.warning,
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    '⚠️ সতর্কতা: ${recipe['precautions']}',
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      color: AppColors.textPrimaryFor(context),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text('বন্ধ করুন'),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  String _getCategoryIcon(String? category) {
    switch (category) {
      case 'সার':
        return '🌿';
      case 'কীটনাশক':
        return '🛡️';
      case 'ছত্রাকনাশক':
        return '🍄';
      default:
        return '🍃';
    }
  }

  Color _getCategoryColor(String? category) {
    switch (category) {
      case 'সার':
        return AppColors.leafEmerald;
      case 'কীটনাশক':
        return AppColors.warning;
      case 'ছত্রাকনাশক':
        return AppColors.leafJade;
      default:
        return AppColors.primary;
    }
  }
}
