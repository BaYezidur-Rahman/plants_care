import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../../controllers/garden_controller.dart';
import '../../../controllers/library_controller.dart';
import '../../../data/models/plant_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/glass_container.dart';

class PlantEncyclopediaTab extends StatefulWidget {
  const PlantEncyclopediaTab({super.key});

  @override
  State<PlantEncyclopediaTab> createState() => _PlantEncyclopediaTabState();
}

class _PlantEncyclopediaTabState extends State<PlantEncyclopediaTab> {
  final controller = Get.find<LibraryController>();
  String _query = '';
  String _category = 'সব';

  @override
  Widget build(BuildContext context) {
    final categories = ['সব', 'ফলের গাছ', 'সবজি', 'ফুলের গাছ', 'ভেষজ'];

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final filtered = controller.encyclopedia.where((item) {
        final p = item as Map<String, dynamic>;
        final cat = (p['category'] ?? '').toString();
        final nameBn = (p['nameBn'] ?? '').toString();
        final nameEn = (p['name'] ?? '').toString().toLowerCase();
        final matchesCat = _category == 'সব' || cat == _category;
        final matchesQuery = _query.isEmpty ||
            nameBn.contains(_query) ||
            nameEn.contains(_query.toLowerCase());
        return matchesCat && matchesQuery;
      }).toList();

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: const InputDecoration(
                hintText: 'গাছের নাম খুঁজুন (যেমন: আম, গোলাপ, তুলসী)...',
                prefixIcon: Icon(IconsaxPlusLinear.search_normal),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: categories.length,
              itemBuilder: (context, idx) {
                final cat = categories[idx];
                final selected = _category == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GlassPill(
                    selected: selected,
                    onTap: () => setState(() => _category = cat),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Text(
                      cat,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? Colors.white
                            : AppColors.textPrimaryFor(context),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 150),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final plant = filtered[index] as Map<String, dynamic>;
                final cat = (plant['category'] ?? '').toString();
                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  onTap: () => _showPlantGuideSheet(context, plant),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 64,
                        height: 64,
                        child: PlantPhotoBox(
                          photoPath: null,
                          category: cat,
                          emojiSize: 30,
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    (plant['nameBn'] ?? '').toString(),
                                    style: AppTextStyles.titleMedium(context),
                                  ),
                                ),
                                GlassPill(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  child: Text(
                                    cat,
                                    style: AppTextStyles.labelSmall(context)
                                        .copyWith(fontSize: 10),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              (plant['description'] ?? '').toString(),
                              style: AppTextStyles.bodyMedium(context)
                                  .copyWith(fontSize: 12.5),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textHintFor(context),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  void _showPlantGuideSheet(BuildContext context, Map<String, dynamic> plant) {
    final nameBn = (plant['nameBn'] ?? '').toString();
    final nameEn = (plant['name'] ?? '').toString();
    final cat = (plant['category'] ?? 'অন্যান্য').toString();

    Get.bottomSheet(
      GlassBottomSheet(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 62,
                    height: 62,
                    child: PlantPhotoBox(
                      photoPath: null,
                      category: cat,
                      emojiSize: 30,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nameBn, style: AppTextStyles.displayMedium(context)),
                        Text('$nameEn • $cat',
                            style: AppTextStyles.bodyMedium(context)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                (plant['description'] ?? '').toString(),
                style: AppTextStyles.bodyLarge(context),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _metaChip(context, '💧 ${plant['waterFrequency'] ?? ''}'),
                  _metaChip(context, '☀️ ${plant['sunlightRequirement'] ?? ''}'),
                  _metaChip(context, '🌱 ${plant['soilType'] ?? ''}'),
                  _metaChip(context, '📅 ${plant['bestSeason'] ?? ''}'),
                ],
              ),
              const SizedBox(height: 16),
              GlassCard(
                tintColor: AppColors.leafEmerald,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('যত্নের নির্দেশনা 🌿',
                        style: AppTextStyles.titleMedium(context)),
                    const SizedBox(height: 4),
                    Text(
                      (plant['careInstructions'] ?? '').toString(),
                      style: AppTextStyles.bodyMedium(context)
                          .copyWith(color: AppColors.textPrimaryFor(context)),
                    ),
                  ],
                ),
              ),
              if (plant['funFact'] != null) ...[
                const SizedBox(height: 12),
                Text(
                  '💡 ${plant['funFact']}',
                  style: AppTextStyles.bodyMedium(context)
                      .copyWith(fontStyle: FontStyle.italic),
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () async {
                  final garden = Get.find<GardenController>();
                  await garden.addPlant(
                    PlantModel(
                      name: nameEn,
                      nameBn: nameBn,
                      nickname: nameBn,
                      nicknameBn: nameBn,
                      category: cat,
                      location: 'ছাদ',
                      datePlanted: DateTime.now(),
                      waterFrequency:
                          (plant['waterFrequency'] ?? '২দিনে').toString(),
                      sunlightNeed:
                          (plant['sunlightRequirement'] ?? 'পূর্ণ রোদ')
                              .toString(),
                      notes: (plant['careInstructions'] ?? '').toString(),
                      healthScore: 95,
                    ),
                  );
                  Get.back();
                  Get.snackbar(
                    'বাগানে যুক্ত হয়েছে 🌱',
                    '"$nameBn" আপনার বাগানে সংরক্ষণ করা হয়েছে',
                  );
                },
                icon: const Icon(IconsaxPlusBold.add),
                label: const Text('আমার বাগানে যোগ করুন'),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  Widget _metaChip(BuildContext context, String label) {
    return GlassPill(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimaryFor(context),
        ),
      ),
    );
  }
}
