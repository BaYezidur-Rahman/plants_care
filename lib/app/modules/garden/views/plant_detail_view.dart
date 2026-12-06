import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../../controllers/ai_controller.dart';
import '../../../controllers/garden_controller.dart';
import '../../../data/models/plant_model.dart';
import '../../../routes/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/bangla_numbers.dart';
import '../../../utils/date_helpers.dart';
import '../../../widgets/botanical_background.dart';
import '../../../widgets/glass_container.dart';
import '../widgets/add_plant_bottom_sheet.dart';

class PlantDetailView extends StatefulWidget {
  const PlantDetailView({super.key});

  @override
  State<PlantDetailView> createState() => _PlantDetailViewState();
}

class _PlantDetailViewState extends State<PlantDetailView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final controller = Get.find<GardenController>();
  String? _plantId;
  PlantModel? _fallbackPlant;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    final arg = Get.arguments;
    if (arg is PlantModel) {
      _plantId = arg.id;
      _fallbackPlant = arg;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  PlantModel? get _currentPlant {
    if (_plantId != null) {
      return controller.plants.firstWhereOrNull((p) => p.id == _plantId) ??
          _fallbackPlant;
    }
    return _fallbackPlant;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BotanicalGlassBackground(
      child: Obx(() {
        final plant = _currentPlant;
        if (plant == null) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(title: const Text('গাছের বিবরণ')),
            body: const Center(child: Text('গাছটির তথ্য পাওয়া যায়নি')),
          );
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: NestedScrollView(
            headerSliverBuilder: (context, _) {
              return [
                SliverAppBar(
                  expandedHeight: 260,
                  pinned: true,
                  stretch: true,
                  backgroundColor: isDark
                      ? AppColors.darkSurface.withValues(alpha: 0.9)
                      : AppColors.primary,
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: const [StretchMode.zoomBackground],
                    background: Hero(
                      tag: 'plant_${plant.id}',
                      child: PlantPhotoBox(
                        photoPath: plant.photoPath,
                        category: plant.category,
                        emojiSize: 82,
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                  ),
                  leading: Padding(
                    padding: const EdgeInsets.all(8),
                    child: GlassPill(
                      onTap: () => Get.back(),
                      padding: EdgeInsets.zero,
                      child: Icon(
                        IconsaxPlusLinear.arrow_left_2,
                        color: AppColors.textPrimaryFor(context),
                      ),
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: GlassPill(
                        onTap: () => _openEditSheet(plant),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(
                          IconsaxPlusLinear.edit,
                          size: 19,
                          color: AppColors.textPrimaryFor(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding:
                          const EdgeInsets.only(top: 8, bottom: 8, right: 12),
                      child: GlassPill(
                        onTap: () => _confirmDelete(plant),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: const Icon(
                          IconsaxPlusLinear.trash,
                          size: 19,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                    child: GlassCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(plant.nameBn,
                                        style:
                                            AppTextStyles.displayMedium(context)),
                                    if (plant.nicknameBn != plant.nameBn)
                                      Text(
                                        '"${plant.nicknameBn}"',
                                        style: AppTextStyles.bodyMedium(context),
                                      ),
                                  ],
                                ),
                              ),
                              GlassPill(
                                tintColor: plant.healthScore >= 80
                                    ? AppColors.success
                                    : AppColors.warning,
                                child: Text(
                                  'স্বাস্থ্য ${BanglaNumbers.toBangla(plant.healthScore.toString())}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                    color: plant.healthScore >= 80
                                        ? AppColors.success
                                        : AppColors.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _chip(context, plant.category,
                                  IconsaxPlusLinear.category),
                              _chip(context, plant.location,
                                  IconsaxPlusLinear.location),
                              _chip(
                                context,
                                controller.calculateAge(plant.datePlanted),
                                IconsaxPlusLinear.calendar,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _GlassTabBarDelegate(
                    TabBar(
                      controller: _tabController,
                      labelColor: AppColors.primaryFor(context),
                      unselectedLabelColor: AppColors.textHintFor(context),
                      indicatorColor: AppColors.primaryFor(context),
                      indicatorWeight: 3,
                      tabs: const [
                        Tab(text: 'সারসংক্ষেপ'),
                        Tab(text: 'ডায়েরি'),
                        Tab(text: 'যত্ন লগ'),
                        Tab(text: 'AI চেক'),
                      ],
                    ),
                    isDark: isDark,
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(context, plant),
                _buildJournalTab(context, plant),
                _buildCareLogTab(context, plant),
                _buildAiAnalysisTab(context, plant),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildOverviewTab(BuildContext context, PlantModel plant) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('দ্রুত যত্ন নিন ✨', style: AppTextStyles.titleLarge(context)),
          const SizedBox(height: 12),
          Row(
            children: [
              _quickCareButton(
                context,
                emoji: '💧',
                label: 'পানি দিন',
                color: AppColors.water,
                onTap: () => _logAction(plant, 'water', 'পানি দেওয়া হয়েছে'),
              ),
              const SizedBox(width: 10),
              _quickCareButton(
                context,
                emoji: '🌿',
                label: 'সার দিন',
                color: AppColors.soil,
                onTap: () =>
                    _logAction(plant, 'fertilize', 'জৈব সার প্রয়োগ করা হয়েছে'),
              ),
              const SizedBox(width: 10),
              _quickCareButton(
                context,
                emoji: '✂️',
                label: 'ছাঁটাই',
                color: AppColors.leafEmerald,
                onTap: () => _logAction(plant, 'prune', 'শুকনো পাতা ছাঁটাই'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('যত্নের তথ্য 📋', style: AppTextStyles.titleLarge(context)),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.15,
            children: [
              _careInfoCard(context, '💧 পানি', plant.waterFrequency, AppColors.water),
              _careInfoCard(context, '☀️ রোদ', plant.sunlightNeed, AppColors.sun),
              _careInfoCard(
                context,
                '📅 রোপণ',
                DateHelpers.banglaDate(plant.datePlanted),
                AppColors.leafJade,
              ),
              _careInfoCard(
                context,
                '🚿 শেষ পানি',
                plant.lastWatered != null
                    ? DateHelpers.banglaDate(plant.lastWatered!)
                    : 'তথ্য নেই',
                AppColors.primaryFor(context),
              ),
            ],
          ),
          const SizedBox(height: 24),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('বিশেষ নোট ও যত্ন গাইড 📝',
                    style: AppTextStyles.titleMedium(context)),
                const SizedBox(height: 8),
                Text(
                  plant.notes != null && plant.notes!.isNotEmpty
                      ? plant.notes!
                      : 'মাটির উপরের অংশ শুকিয়ে এলে পরিমিত পানি দিন এবং পর্যাপ্ত আলো-বাতাস নিশ্চিত করুন। মাসে একবার জৈব সার প্রয়োগ করলে গাছ আরও সতেজ থাকবে।',
                  style: AppTextStyles.bodyLarge(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _quickCareButton(
    BuildContext context, {
    required String emoji,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GlassCard(
        onTap: onTap,
        tintColor: color,
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logAction(PlantModel plant, String type, String note) async {
    await controller.logCareAction(plant: plant, logType: type, notes: note);
    Get.snackbar('যত্ন রেকর্ড হয়েছে 🌿', '${plant.nameBn}: $note (+১০ পয়েন্ট)');
  }

  Widget _buildJournalTab(BuildContext context, PlantModel plant) {
    return Obx(() {
      final entries = controller.getJournalsForPlant(plant.id);
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showAddJournalSheet(context, plant),
                icon: const Icon(IconsaxPlusBold.edit_2, size: 18),
                label: const Text('নতুন ডায়েরি লিখুন'),
              ),
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: GlassCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('📔', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 12),
                            Text('গাছের প্রথম স্মৃতি লিখে রাখুন',
                                style: AppTextStyles.titleMedium(context)),
                            const SizedBox(height: 6),
                            Text(
                              'নতুন পাতা, ফুল বা বেড়ে ওঠার গল্প এখানে জমা থাকবে',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyMedium(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final moodEmoji = entry.mood == 'happy'
                          ? '🌱'
                          : (entry.mood == 'concerned' ? '🍂' : '🌿');
                      return GlassCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(moodEmoji, style: const TextStyle(fontSize: 28)),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    DateHelpers.banglaDate(entry.date),
                                    style: AppTextStyles.labelSmall(context),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(entry.note,
                                      style: AppTextStyles.bodyLarge(context)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(IconsaxPlusLinear.trash,
                                  size: 18, color: AppColors.error),
                              onPressed: () =>
                                  controller.deleteJournalEntry(entry.id),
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

  void _showAddJournalSheet(BuildContext context, PlantModel plant) {
    final noteCtrl = TextEditingController();
    final mood = 'happy'.obs;

    Get.bottomSheet(
      GlassBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('নতুন ডায়েরি নোট 📝', style: AppTextStyles.titleLarge(context)),
            const SizedBox(height: 14),
            Obx(
              () => Row(
                children: [
                  _moodChip(context, '🌱 সতেজ', 'happy', mood),
                  const SizedBox(width: 8),
                  _moodChip(context, '🌿 স্বাভাবিক', 'neutral', mood),
                  const SizedBox(width: 8),
                  _moodChip(context, '🍂 চিন্তিত', 'concerned', mood),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'আজ গাছটিতে কী পরিবর্তন দেখলেন?',
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () async {
                if (noteCtrl.text.trim().isEmpty) return;
                await controller.addJournalEntry(
                  plant: plant,
                  note: noteCtrl.text.trim(),
                  mood: mood.value,
                );
                Get.back();
              },
              child: const Text('সংরক্ষণ করুন'),
            ),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  Widget _moodChip(
      BuildContext context, String label, String value, RxString selected) {
    final isSel = selected.value == value;
    return GlassPill(
      selected: isSel,
      onTap: () => selected.value = value,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isSel ? Colors.white : AppColors.textPrimaryFor(context),
        ),
      ),
    );
  }

  Widget _buildCareLogTab(BuildContext context, PlantModel plant) {
    return Obx(() {
      final logs = controller.getCareLogsForPlant(plant.id);
      if (logs.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('💧', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text('এখনো কোনো যত্ন লগ নেই',
                      style: AppTextStyles.titleMedium(context)),
                  const SizedBox(height: 6),
                  Text(
                    'সারসংক্ষেপ ট্যাব থেকে পানি, সার বা ছাঁটাই রেকর্ড করলে এখানে দেখাবে',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium(context),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: logs.length,
        itemBuilder: (context, index) {
          final log = logs[index];
          final (icon, color, title) = _careLogMeta(log.logType);
          return GlassCard(
            margin: const EdgeInsets.only(bottom: 12),
            tintColor: color,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.2),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.titleMedium(context)),
                      Text(
                        log.notes ?? DateHelpers.banglaDate(log.date),
                        style: AppTextStyles.bodyMedium(context),
                      ),
                    ],
                  ),
                ),
                Text(
                  DateHelpers.banglaDate(log.date),
                  style: AppTextStyles.labelSmall(context),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  (IconData, Color, String) _careLogMeta(String type) {
    switch (type) {
      case 'water':
        return (IconsaxPlusBold.drop, AppColors.water, 'পানি দেওয়া হয়েছে');
      case 'fertilize':
        return (IconsaxPlusBold.element_plus, AppColors.soil, 'সার প্রয়োগ');
      case 'prune':
        return (IconsaxPlusBold.scissor_1, AppColors.leafEmerald, 'ডাল ছাঁটাই');
      default:
        return (IconsaxPlusBold.tick_circle, AppColors.success, 'যত্ন নেওয়া হয়েছে');
    }
  }

  Widget _buildAiAnalysisTab(BuildContext context, PlantModel plant) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('🤖🌿', style: TextStyle(fontSize: 54)),
            const SizedBox(height: 16),
            Text(
              '${plant.nameBn} নিয়ে AI পরামর্শ',
              style: AppTextStyles.titleLarge(context),
            ),
            const SizedBox(height: 8),
            Text(
              'পাতার ছবি স্ক্যান করুন অথবা "পাতা AI" এর কাছে সরাসরি এই গাছের যত্ন, রোগবালাই ও সারের নিয়ম জেনে নিন।',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.plantIdentifier),
              icon: const Icon(IconsaxPlusBold.scan),
              label: const Text('ছবি দিয়ে স্ক্যান করুন'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () {
                  final ai = Get.find<AiController>();
                  ai.textController.text =
                      '${plant.nameBn} গাছের সঠিক যত্ন, পানি ও সার দেওয়ার নিয়ম কী?';
                  Get.toNamed(AppRoutes.aiChat);
                },
                icon: Icon(IconsaxPlusBold.magic_star,
                    color: AppColors.primaryFor(context)),
                label: Text(
                  'পাতা AI-কে জিজ্ঞেস করুন',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryFor(context),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.primaryFor(context)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _careInfoCard(
      BuildContext context, String label, String value, Color color) {
    return GlassCard(
      tintColor: color,
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
                fontSize: 12, color: color, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleMedium(context).copyWith(fontSize: 13.5),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, IconData icon) {
    return GlassPill(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primaryFor(context)),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryFor(context),
            ),
          ),
        ],
      ),
    );
  }

  void _openEditSheet(PlantModel plant) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddPlantBottomSheet(existingPlant: plant),
    );
  }

  void _confirmDelete(PlantModel plant) {
    Get.defaultDialog(
      title: 'ডিলিট নিশ্চিত করুন',
      middleText: 'আপনি কি "${plant.nameBn}" গাছটি বাগান থেকে মুছে ফেলতে চান?',
      textConfirm: 'ডিলিট',
      textCancel: 'বাতিল',
      confirmTextColor: Colors.white,
      buttonColor: AppColors.error,
      onConfirm: () async {
        await controller.deletePlant(plant.id);
        Get.back();
        Get.back();
      },
    );
  }
}

class _GlassTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  final bool isDark;

  _GlassTabBarDelegate(this._tabBar, {required this.isDark});

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: isDark
          ? AppColors.darkBackground.withValues(alpha: 0.85)
          : AppColors.background.withValues(alpha: 0.88),
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_GlassTabBarDelegate oldDelegate) =>
      oldDelegate.isDark != isDark;
}
