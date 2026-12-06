import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../controllers/garden_controller.dart';
import '../../data/models/plant_model.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/bangla_numbers.dart';
import '../../widgets/glass_container.dart';
import 'widgets/add_plant_bottom_sheet.dart';

class GardenScreen extends GetView<GardenController> {
  const GardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildHeader(context),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  _buildSearchBar(context),
                  _buildCategoryFilter(context),
                  _buildStatsRow(context),
                ],
              ),
            ),
            Obx(() {
              final plants = controller.filteredPlants;
              if (plants.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(context),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 160),
                sliver: controller.isGridView.value
                    ? SliverAlignedGrid.count(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        itemCount: plants.length,
                        itemBuilder: (context, index) =>
                            _buildPlantCard(context, plants[index]),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) =>
                              _buildPlantListTile(context, plants[index]),
                          childCount: plants.length,
                        ),
                      ),
              );
            }),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 84),
        child: FloatingActionButton.extended(
          heroTag: 'garden_add_fab',
          onPressed: () => _showAddPlantBottomSheet(context),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 6,
          icon: const Icon(IconsaxPlusBold.add),
          label: const Text(
            'নতুন গাছ',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('আমার বাগান 🌿',
                      style: AppTextStyles.displayMedium(context)),
                  Text(
                    'আপনার সবুজ বন্ধুদের জীবন্ত সংগ্রহশালা',
                    style: AppTextStyles.labelSmall(context),
                  ),
                ],
              ),
            ),
            Obx(
              () => GlassPill(
                onTap: () => controller.isGridView.toggle(),
                padding: const EdgeInsets.all(10),
                child: Icon(
                  controller.isGridView.value
                      ? IconsaxPlusLinear.menu_1
                      : IconsaxPlusLinear.element_3,
                  size: 19,
                  color: AppColors.primaryFor(context),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GlassPill(
              onTap: () => _showSortOptions(context),
              padding: const EdgeInsets.all(10),
              child: Icon(
                IconsaxPlusLinear.sort,
                size: 19,
                color: AppColors.primaryFor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      child: TextField(
        onChanged: (val) => controller.searchQuery.value = val,
        decoration: const InputDecoration(
          hintText: 'গাছের নাম বা ডাকনাম দিয়ে খুঁজুন...',
          prefixIcon: Icon(IconsaxPlusLinear.search_normal),
        ),
      ),
    );
  }

  Widget _buildCategoryFilter(BuildContext context) {
    final categories = ['সব', 'ফলের গাছ', 'সবজি', 'ফুলের গাছ', 'ভেষজ', 'অন্যান্য'];
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return Obx(() {
            final isSelected = controller.filterCategory.value == cat;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GlassPill(
                selected: isSelected,
                onTap: () => controller.filterCategory.value = cat,
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : AppColors.textPrimaryFor(context),
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return Obx(() {
      final stats = controller.stats;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        child: Row(
          children: [
            _statCard(
              context,
              'মোট গাছ',
              BanglaNumbers.toBangla('${stats['total']}'),
              AppColors.primaryFor(context),
              '🌿',
            ),
            const SizedBox(width: 10),
            _statCard(
              context,
              'যত্ন চাই',
              BanglaNumbers.toBangla('${stats['needCare']}'),
              AppColors.warning,
              '💧',
            ),
            const SizedBox(width: 10),
            _statCard(
              context,
              'সুস্থ',
              BanglaNumbers.toBangla('${stats['healthy']}'),
              AppColors.success,
              '✨',
            ),
          ],
        ),
      );
    });
  }

  Widget _statCard(
    BuildContext context,
    String label,
    String value,
    Color color,
    String emoji,
  ) {
    return Expanded(
      child: GlassCard(
        tintColor: color,
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 15)),
                const SizedBox(width: 5),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.labelSmall(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantCard(BuildContext context, PlantModel plant) {
    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: 24,
      onTap: () => Get.toNamed(AppRoutes.plantDetail, arguments: plant),
      onLongPress: () => _showPlantOptions(context, plant),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1.08,
                child: Hero(
                  tag: 'plant_${plant.id}',
                  child: PlantPhotoBox(
                    photoPath: plant.photoPath,
                    category: plant.category,
                    emojiSize: 44,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: () async {
                    await controller.logCareAction(
                      plant: plant,
                      logType: 'water',
                      notes: 'দ্রুত পানি দেওয়া হয়েছে',
                    );
                    Get.snackbar(
                      'পানি দেওয়া হয়েছে 💧',
                      '${plant.nameBn} এখন আরও সতেজ!',
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.water.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.water.withValues(alpha: 0.35),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Icon(
                      IconsaxPlusBold.drop,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plant.nameBn,
                  style: AppTextStyles.titleMedium(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${plant.location} • ${controller.calculateAge(plant.datePlanted)}',
                  style: AppTextStyles.labelSmall(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildHealthRing(plant.healthScore.toDouble()),
                    Flexible(
                      child: Text(
                        controller.getUrgencyLabel(plant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: plant.healthScore < 50
                              ? AppColors.error
                              : (plant.healthScore < 75
                                  ? AppColors.warning
                                  : AppColors.success),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 280.ms).scale(begin: const Offset(0.96, 0.96));
  }

  Widget _buildPlantListTile(BuildContext context, PlantModel plant) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      borderRadius: 22,
      onTap: () => Get.toNamed(AppRoutes.plantDetail, arguments: plant),
      onLongPress: () => _showPlantOptions(context, plant),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            height: 58,
            child: PlantPhotoBox(
              photoPath: plant.photoPath,
              category: plant.category,
              emojiSize: 28,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plant.nameBn, style: AppTextStyles.titleMedium(context)),
                const SizedBox(height: 2),
                Text(
                  '${plant.category} • ${plant.location} • ${controller.calculateAge(plant.datePlanted)}',
                  style: AppTextStyles.labelSmall(context),
                ),
              ],
            ),
          ),
          _buildHealthRing(plant.healthScore.toDouble()),
        ],
      ),
    );
  }

  Widget _buildHealthRing(double score) {
    final color = score >= 80
        ? AppColors.success
        : (score >= 50 ? AppColors.warning : AppColors.error);
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 34,
          height: 34,
          child: CircularProgressIndicator(
            value: (score / 100).clamp(0.0, 1.0),
            strokeWidth: 3.2,
            backgroundColor: color.withValues(alpha: 0.18),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        Text(
          BanglaNumbers.toBangla(score.round().toString()),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 20, 32, 130),
        child: GlassCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🌱', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 14),
              Text('আপনার বাগানে কোনো গাছ নেই',
                  style: AppTextStyles.titleLarge(context)),
              const SizedBox(height: 6),
              Text(
                'নিচের "নতুন গাছ" বাটনে ট্যাপ করে আপনার প্রথম গাছ যোগ করুন',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSortOptions(BuildContext context) {
    Get.bottomSheet(
      GlassBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('সাজানোর পদ্ধতি', style: AppTextStyles.titleLarge(context)),
            const SizedBox(height: 12),
            _sortOption(context, 'প্রয়োজনীয়তা (আগে যত্ন)', 'urgent',
                IconsaxPlusLinear.danger),
            _sortOption(context, 'নাম অনুযায়ী', 'name', IconsaxPlusLinear.sort),
            _sortOption(context, 'সবচেয়ে সুস্থ আগে', 'health',
                IconsaxPlusLinear.heart),
            _sortOption(context, 'নতুন রোপণ আগে', 'date',
                IconsaxPlusLinear.calendar),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }

  Widget _sortOption(
      BuildContext context, String label, String value, IconData icon) {
    return Obx(() {
      final selected = controller.sortBy.value == value;
      return ListTile(
        leading: Icon(icon, color: AppColors.primaryFor(context)),
        title: Text(label, style: AppTextStyles.bodyLarge(context)),
        trailing: Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_off_rounded,
          color: selected
              ? AppColors.primaryFor(context)
              : AppColors.textHintFor(context),
        ),
        onTap: () {
          controller.sortBy.value = value;
          Get.back();
        },
      );
    });
  }

  void _showPlantOptions(BuildContext context, PlantModel plant) {
    Get.bottomSheet(
      GlassBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(plant.nameBn, style: AppTextStyles.titleLarge(context)),
            const SizedBox(height: 12),
            ListTile(
              leading:
                  Icon(IconsaxPlusLinear.edit, color: AppColors.primaryFor(context)),
              title: Text('তথ্য সংশোধন', style: AppTextStyles.bodyLarge(context)),
              onTap: () {
                Get.back();
                _showAddPlantBottomSheet(context, existingPlant: plant);
              },
            ),
            ListTile(
              leading: const Icon(IconsaxPlusLinear.trash, color: AppColors.error),
              title: const Text('ডিলিট করুন',
                  style: TextStyle(color: AppColors.error)),
              onTap: () {
                controller.deletePlant(plant.id);
                Get.back();
              },
            ),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }

  void _showAddPlantBottomSheet(BuildContext context,
      {PlantModel? existingPlant}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddPlantBottomSheet(existingPlant: existingPlant),
    );
  }
}
