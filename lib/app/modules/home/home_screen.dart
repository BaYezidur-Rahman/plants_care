import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../controllers/gamification_controller.dart';
import '../../controllers/garden_controller.dart';
import '../../controllers/routine_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../controllers/weather_controller.dart';
import '../../data/models/plant_model.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/bangla_numbers.dart';
import '../../utils/date_helpers.dart';
import '../../widgets/glass_container.dart';
import 'controllers/home_controller.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final weatherController = Get.find<WeatherController>();
    final themeController = Get.find<ThemeController>();
    final gamification = Get.find<GamificationController>();
    final gardenController = Get.find<GardenController>();
    final routineController = Get.find<RoutineController>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildHeader(context, themeController, gamification),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 14),
                  _buildGreeting(context),
                  const SizedBox(height: 20),
                  _buildWeatherGlassCard(context, weatherController),
                  const SizedBox(height: 22),
                  _buildQuickToolsHub(context, gamification),
                  const SizedBox(height: 26),
                  _buildSmartAdviceSection(context, weatherController),
                  const SizedBox(height: 26),
                  _buildTasksSection(context, routineController),
                  const SizedBox(height: 26),
                  _buildMyPlantsSection(context, gardenController),
                  const SizedBox(height: 150),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ThemeController themeController,
    GamificationController gamification,
  ) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Row(
          children: [
            // Botanical Glass Avatar (no external network dependency)
            GestureDetector(
              onTap: () => controller.changePage(4),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.leafGlowGradient,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('🌿', style: TextStyle(fontSize: 22)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'গাছের যত্ন',
                    style: AppTextStyles.titleMedium(context).copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryFor(context),
                    ),
                  ),
                  Obx(
                    () => Text(
                      controller.gardenerType.value,
                      style: AppTextStyles.labelSmall(context),
                    ),
                  ),
                ],
              ),
            ),
            // Live Streak & Points Pill -> Badges
            Obx(
              () => GlassPill(
                onTap: () => Get.toNamed(AppRoutes.badges),
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 4),
                    Text(
                      BanglaNumbers.toBangla(
                        gamification.currentStreak.value.toString(),
                      ),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimaryFor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Theme Toggle Glass Button
            Obx(
              () => GlassPill(
                onTap: themeController.toggleTheme,
                padding: const EdgeInsets.all(9),
                child: Icon(
                  themeController.isDark
                      ? IconsaxPlusBold.sun_1
                      : IconsaxPlusBold.moon,
                  size: 18,
                  color: AppColors.primaryFor(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGreeting(BuildContext context) {
    final now = DateTime.now();
    final dateStr =
        '${DateHelpers.getBanglaDay(now)}বার, ${DateHelpers.banglaDate(now)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(
          () => Text(
            '${controller.greeting.value}, ${controller.userName.value}! 🌱',
            style: AppTextStyles.displayMedium(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(dateStr, style: AppTextStyles.bodyMedium(context)),
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          borderRadius: 18,
          tintColor: AppColors.leafSprout,
          child: Row(
            children: [
              const Text('🍃', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Expanded(
                child: Obx(
                  () => Text(
                    controller.dailyTip.value,
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      fontSize: 12.5,
                      color: AppColors.textPrimaryFor(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 380.ms).slideY(begin: 0.05);
  }

  Widget _buildWeatherGlassCard(
      BuildContext context, WeatherController weather) {
    return Obx(() {
      final data = weather.weatherData.value;
      if (data == null) {
        return const GlassCard(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }

      final advice = controller.advisor.getWateringAdvice(
        temp: data.temp,
        humidity: data.humidity,
        rainProbability: data.rainProbability,
      );
      final isWaterNeeded = !advice.contains('দরকার নেই');
      final accent = isWaterNeeded ? AppColors.leafEmerald : AppColors.water;

      return GlassCard(
        padding: EdgeInsets.zero,
        borderRadius: 28,
        tintColor: accent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              IconsaxPlusBold.location,
                              size: 14,
                              color: AppColors.primaryFor(context),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                data.city,
                                style: AppTextStyles.titleMedium(context)
                                    .copyWith(fontSize: 14),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: weather.retry,
                              child: Icon(
                                Icons.refresh_rounded,
                                size: 15,
                                color: AppColors.textHintFor(context),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${BanglaNumbers.toBangla(data.temp.round().toString())}°C',
                              style: TextStyle(
                                fontSize: 38,
                                height: 1.0,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryFor(context),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                data.condition,
                                style: AppTextStyles.bodyMedium(context)
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'অনুভূত ${BanglaNumbers.toBangla(data.feelsLike.round().toString())}°C • বৃষ্টির সম্ভাবনা ${BanglaNumbers.toBangla(data.rainProbability.toString())}%',
                          style: AppTextStyles.labelSmall(context),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              accent.withValues(alpha: 0.25),
                              accent.withValues(alpha: 0.08),
                            ],
                          ),
                        ),
                        child: Icon(
                          _getWeatherIcon(data.conditionCode),
                          size: 32,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _miniWeatherStat(
                            context,
                            Icons.water_drop_rounded,
                            '${BanglaNumbers.toBangla(data.humidity.toString())}%',
                          ),
                          const SizedBox(width: 8),
                          _miniWeatherStat(
                            context,
                            Icons.air_rounded,
                            '${BanglaNumbers.toBangla(data.windSpeed.round().toString())} কিমি',
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 18),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                border: Border(
                  top: BorderSide(color: accent.withValues(alpha: 0.18)),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isWaterNeeded
                        ? Icons.opacity_rounded
                        : Icons.umbrella_rounded,
                    size: 16,
                    color: accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      advice,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ).animate().fadeIn(delay: 120.ms).slideY(begin: 0.05);
    });
  }

  Widget _miniWeatherStat(BuildContext context, IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.primaryFor(context)),
        const SizedBox(width: 3),
        Text(
          value,
          style: AppTextStyles.labelSmall(context).copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimaryFor(context),
          ),
        ),
      ],
    );
  }

  IconData _getWeatherIcon(int code) {
    if (code >= 200 && code <= 531) return Icons.umbrella_rounded;
    if (code >= 600 && code <= 622) return Icons.ac_unit_rounded;
    if (code == 800) return Icons.wb_sunny_rounded;
    return Icons.wb_cloudy_rounded;
  }

  Widget _buildQuickToolsHub(
      BuildContext context, GamificationController gamification) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('দ্রুত যত্ন টুলস ✨', style: AppTextStyles.titleLarge(context)),
        const SizedBox(height: 12),
        Row(
          children: [
            _quickToolCard(
              context,
              emoji: '🔍',
              title: 'গাছ চিনুন',
              subtitle: 'AI স্ক্যানার',
              color: AppColors.leafJade,
              onTap: () => Get.toNamed(AppRoutes.plantIdentifier),
            ),
            const SizedBox(width: 10),
            _quickToolCard(
              context,
              emoji: '🍃',
              title: 'পাতা AI',
              subtitle: 'রোগ ও পরামর্শ',
              color: AppColors.leafEmerald,
              onTap: () => Get.toNamed(AppRoutes.aiChat),
            ),
            const SizedBox(width: 10),
            _quickToolCard(
              context,
              emoji: '♻️',
              title: 'কম্পোস্ট',
              subtitle: 'জৈব সার ট্র্যাক',
              color: AppColors.soil,
              onTap: () => Get.toNamed(AppRoutes.compost),
            ),
            const SizedBox(width: 10),
            Obx(
              () => _quickToolCard(
                context,
                emoji: '🏆',
                title: 'ব্যাজ',
                subtitle:
                    '${BanglaNumbers.toBangla(gamification.badges.where((b) => b.isEarned).length.toString())} অর্জিত',
                color: AppColors.sun,
                onTap: () => Get.toNamed(AppRoutes.badges),
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.05);
  }

  Widget _quickToolCard(
    BuildContext context, {
    required String emoji,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GlassCard(
        onTap: onTap,
        tintColor: color,
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleMedium(context).copyWith(fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSmall(context).copyWith(fontSize: 9.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmartAdviceSection(
      BuildContext context, WeatherController weather) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('আজকের স্মার্ট পরামর্শ 🌱',
            style: AppTextStyles.titleLarge(context)),
        const SizedBox(height: 12),
        Obx(() {
          final data = weather.weatherData.value;
          if (data == null) return const SizedBox.shrink();

          return Row(
            children: [
              _adviceCard(
                context,
                'রোপণ 🌾',
                controller.advisor
                    .getRecommendedPlantsToPlant(
                      country: data.country,
                      month: DateTime.now().month,
                      temp: data.temp,
                      humidity: data.humidity,
                    )
                    .take(4)
                    .join(', '),
                'এই মাসের সেরা গাছ',
                AppColors.leafEmerald,
              ),
              const SizedBox(width: 10),
              _adviceCard(
                context,
                'সার দিন 🌿',
                controller.advisor.getFertilizerAdvice(
                  temp: data.temp,
                  humidity: data.humidity,
                  month: DateTime.now().month,
                ),
                'আবহাওয়া অনুযায়ী',
                AppColors.warning,
              ),
              const SizedBox(width: 10),
              _adviceCard(
                context,
                'সুরক্ষা 🛡️',
                controller.advisor.getPesticideAdvice(
                  temp: data.temp,
                  humidity: data.humidity,
                  isRaining: data.rainProbability > 50,
                ),
                'পোকা প্রতিরোধ',
                AppColors.error,
              ),
            ],
          );
        }),
      ],
    ).animate().fadeIn(delay: 280.ms).slideY(begin: 0.05);
  }

  Widget _adviceCard(
    BuildContext context,
    String title,
    String advice,
    String sub,
    Color color,
  ) {
    return Expanded(
      child: GlassCard(
        onTap: () => _showAdviceDetail(context, title, advice, color),
        padding: const EdgeInsets.all(12),
        borderRadius: 20,
        tintColor: color,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              advice,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium(context).copyWith(
                fontSize: 11,
                color: AppColors.textPrimaryFor(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSmall(context).copyWith(fontSize: 9.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksSection(
      BuildContext context, RoutineController routineController) {
    return Obx(() {
      final tasks = routineController.todayPendingTasks;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('আজকের কাজ 📋', style: AppTextStyles.titleLarge(context)),
              GestureDetector(
                onTap: () => controller.changePage(2),
                child: Text(
                  tasks.isEmpty
                      ? 'রুটিন দেখুন →'
                      : '${BanglaNumbers.toBangla(tasks.length.toString())}টি বাকি →',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryFor(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            GlassCard(
              tintColor: AppColors.success,
              onTap: () => controller.changePage(2),
              child: Row(
                children: [
                  const Text('🎉', style: TextStyle(fontSize: 32)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('আজ সব কাজ সম্পন্ন!',
                            style: AppTextStyles.titleMedium(context)),
                        Text(
                          'আপনার গাছগুলো বেশ সতেজ ও সুখে আছে — নতুন রুটিন দেখতে ট্যাপ করুন',
                          style: AppTextStyles.bodyMedium(context)
                              .copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 122,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return Container(
                    width: 196,
                    margin: const EdgeInsets.only(right: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      borderRadius: 22,
                      tintColor: task.taskType == 'water'
                          ? AppColors.water
                          : AppColors.leafEmerald,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                task.taskType == 'water' ? '💧' : '🌿',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  task.plantNameBn,
                                  style: AppTextStyles.titleMedium(context)
                                      .copyWith(fontSize: 13.5),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              InkWell(
                                onTap: () => controller.completeTask(task.id),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppColors.success
                                        .withValues(alpha: 0.16),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: AppColors.success,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            task.titleBn,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMedium(context).copyWith(
                              fontSize: 12,
                              color: AppColors.textPrimaryFor(context),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            task.scheduledTime,
                            style: AppTextStyles.labelSmall(context),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      );
    }).animate().fadeIn(delay: 340.ms).slideY(begin: 0.05);
  }

  Widget _buildMyPlantsSection(
      BuildContext context, GardenController gardenController) {
    return Obx(() {
      final plants = gardenController.plants.toList()
        ..sort((a, b) => a.healthScore.compareTo(b.healthScore));
      final shown = plants.take(6).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text('আমার বাগান 🌱', style: AppTextStyles.titleLarge(context)),
                  const SizedBox(width: 8),
                  GlassPill(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    child: Text(
                      BanglaNumbers.toBangla(plants.length.toString()),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryFor(context),
                      ),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => controller.changePage(1),
                child: Text(
                  'সব দেখুন →',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryFor(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 158,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: shown.length + 1,
              itemBuilder: (context, index) {
                if (index == shown.length) {
                  return _buildAddPlantMiniCard(context);
                }
                return _buildMiniPlantCard(context, shown[index]);
              },
            ),
          ),
        ],
      );
    }).animate().fadeIn(delay: 400.ms).slideY(begin: 0.05);
  }

  Widget _buildMiniPlantCard(BuildContext context, PlantModel plant) {
    final healthColor = plant.healthScore >= 80
        ? AppColors.success
        : (plant.healthScore >= 50 ? AppColors.warning : AppColors.error);

    return Container(
      width: 124,
      margin: const EdgeInsets.only(right: 12),
      child: GlassCard(
        onTap: () => Get.toNamed(AppRoutes.plantDetail, arguments: plant),
        padding: const EdgeInsets.all(9),
        borderRadius: 22,
        child: Column(
          children: [
            Expanded(
              child: PlantPhotoBox(
                photoPath: plant.photoPath,
                category: plant.category,
                emojiSize: 34,
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              plant.nameBn,
              style: AppTextStyles.titleMedium(context).copyWith(fontSize: 12.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration:
                      BoxDecoration(color: healthColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 4),
                Text(
                  '${BanglaNumbers.toBangla(plant.healthScore.toString())}% ${plant.healthStatus}',
                  style: AppTextStyles.labelSmall(context)
                      .copyWith(fontSize: 10, color: healthColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddPlantMiniCard(BuildContext context) {
    return Container(
      width: 118,
      margin: const EdgeInsets.only(right: 12),
      child: GlassCard(
        onTap: () => controller.changePage(1),
        tintColor: AppColors.primary,
        borderRadius: 22,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text(
              'নতুন গাছ',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryFor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAdviceDetail(
    BuildContext context,
    String title,
    String advice,
    Color color,
  ) {
    Get.bottomSheet(
      GlassBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.eco_rounded, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Text(
                  title,
                  style: AppTextStyles.titleLarge(context)
                      .copyWith(color: color),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              advice,
              style: AppTextStyles.bodyLarge(context).copyWith(height: 1.65),
            ),
            const SizedBox(height: 26),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(backgroundColor: color),
              child: const Text('বুঝেছি 🌿',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }
}
