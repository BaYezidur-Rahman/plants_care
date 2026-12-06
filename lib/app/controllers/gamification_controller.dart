import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../utils/hive_boxes.dart';
import '../data/models/badge_model.dart';
import '../data/models/plant_model.dart';
import '../theme/app_colors.dart';

class GamificationController extends GetxController {
  late Box<BadgeModel> _badgeBox;
  late Box _settingsBox;

  final badges = <BadgeModel>[].obs;
  final currentStreak = 0.obs;
  final longestStreak = 0.obs;
  final totalPoints = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _badgeBox = Hive.box<BadgeModel>(HiveBoxes.badges);
    _settingsBox = Hive.box(HiveBoxes.settings);
    _loadData();
    initBadgesOnFirstRun();
  }

  void _loadData() {
    badges.assignAll(_badgeBox.values.toList());
    currentStreak.value = _settingsBox.get('currentStreak', defaultValue: 0);
    longestStreak.value = _settingsBox.get('longestStreak', defaultValue: 0);
    totalPoints.value = _settingsBox.get('totalPoints', defaultValue: 0);
  }

  Future<void> initBadgesOnFirstRun() async {
    if (_badgeBox.isEmpty) {
      final initialBadges = [
        _b('seedling', 'Seedling Starter', 'নতুন বাগানি',
            'প্রথম গাছ যোগ করেছেন', 1, '🌱', Colors.green),
        _b('green_thumb', 'Green Thumb', 'সবুজ হাত', '৫টি গাছ যোগ করেছেন', 5,
            '🌿', Colors.teal),
        _b('variety_lover', 'Variety Lover', 'বৈচিত্র্য প্রেমী',
            '৩টি আলাদা ক্যাটাগরির গাছ', 3, '🌈', Colors.orange),
        _b('first_drop', 'First Drop', 'প্রথম বিন্দু',
            'প্রথম কাজ সম্পন্ন করেছেন', 1, '💧', Colors.blue),
        _b('century_club', 'Century Club', 'শতক ক্লাব',
            '১০০টি কাজ সম্পন্ন করেছেন', 100, '💯', Colors.purple),
        _b('early_bird', 'Early Bird', 'ভোরজাগা পাখি',
            'সকাল ৮টার আগে ৫টি কাজ করেছেন', 5, '🌅', Colors.amber),
        _b('streak_7', 'Week Warrior', 'সপ্তাহের যোদ্ধা',
            'টানা ৭ দিন কাজ করেছেন', 7, '🔥', Colors.deepOrange),
        _b('ai_enthusiast', 'AI Enthusiast', 'AI অনুরাগী',
            '১০ বার AI চ্যাট ব্যবহার করেছেন', 10, '🤖', Colors.indigo),
        _b('plant_doctor', 'Plant Doctor', 'উদ্ভিদ চিকিৎসক',
            '৫ বার গাছ শনাক্ত করেছেন', 5, '🔍', Colors.red),
        _b('compost_king', 'Compost King', 'কম্পোস্ট রাজা',
            'প্রথম কম্পোস্ট তৈরি করেছেন', 1, '♻️', Colors.brown),
        _b('social_sharer', 'Social Sharer', 'সামাজিক বাগানি',
            'আপনার বাগানের ব্যাকআপ নিয়েছেন', 1, '☁️', Colors.lightBlue),
        _b('night_owl', 'Night Owl', 'রাতজাগা পাখি',
            'রাত ১০টার পর ৫টি কাজ করেছেন', 5, '🦉', Colors.blueGrey),
        _b('weather_wise', 'Weather Wise', 'আবহাওয়া সচেতন',
            'বৃষ্টির সময় পানি দেওয়া স্থগিত করেছেন', 1, '🌦️', Colors.cyan),
        _b('persistent_planter', 'Persistent Planter', 'একনিষ্ঠ বাগানি',
            'টানা ৩০ দিন বাগান চেক করেছেন', 30, '💪', Colors.redAccent),
        _b('master_gardener', 'Master Gardener', 'মাস্টার গার্ডেনার',
            'সবগুলো ব্যাজ অর্জন করেছেন', 14, '👑', Colors.amber),
      ];
      for (final badge in initialBadges) {
        await _badgeBox.put(badge.id, badge);
      }
      _loadData();
    }
  }

  BadgeModel _b(String id, String name, String nameBn, String descBn, int req,
      String emoji, Color color) {
    return BadgeModel(
      id: id,
      name: name,
      nameBn: nameBn,
      description: name,
      descriptionBn: descBn,
      category: 'general',
      iconEmoji: emoji,
      iconColor: color.toARGB32(),
      requiredCount: req,
    );
  }

  void onPlantAdded() {
    _addPoints(15);
    _updateProgress('seedling');
    _updateProgress('green_thumb');
    _checkVariety();
  }

  void onTaskComplete() {
    _updateProgress('first_drop');
    _updateProgress('century_club');

    final hour = DateTime.now().hour;
    if (hour < 8) _updateProgress('early_bird');
    if (hour >= 22) _updateProgress('night_owl');

    _addPoints(10);
    updateStreak();
  }

  void onAIChatUsed() {
    _addPoints(5);
    _updateProgress('ai_enthusiast');
  }

  void onPlantIdentified() {
    _addPoints(10);
    _updateProgress('plant_doctor');
  }

  void onCompostCompleted() {
    _addPoints(25);
    _updateProgress('compost_king');
  }

  void onBackupCreated() {
    _updateProgress('social_sharer');
  }

  void onWeatherWise() {
    _updateProgress('weather_wise');
  }

  Future<void> _updateProgress(String badgeId, {int? setExactCount}) async {
    final badge = _badgeBox.get(badgeId);
    if (badge != null && !badge.isEarned) {
      final newCount = setExactCount ?? (badge.currentCount + 1);
      final earned = newCount >= badge.requiredCount;
      final updated = badge.copyWith(
        currentCount: newCount.clamp(0, badge.requiredCount),
        isEarned: earned,
        earnedDate: earned ? DateTime.now() : null,
      );
      await _badgeBox.put(badgeId, updated);
      _loadData();
      if (updated.isEarned) {
        _showBadgeOverlay(updated);
        if (badgeId != 'master_gardener') {
          _checkMasterGardener();
        }
      }
    }
  }

  void _checkVariety() {
    if (!Hive.isBoxOpen(HiveBoxes.plants)) return;
    final plantBox = Hive.box<PlantModel>(HiveBoxes.plants);
    final uniqueCategories =
        plantBox.values.map((p) => p.category).toSet().length;
    if (uniqueCategories > 0) {
      _updateProgress('variety_lover', setExactCount: uniqueCategories);
    }
  }

  void _checkMasterGardener() {
    final earnedOthers =
        badges.where((b) => b.id != 'master_gardener' && b.isEarned).length;
    _updateProgress('master_gardener', setExactCount: earnedOthers);
  }

  void _addPoints(int p) {
    totalPoints.value += p;
    _settingsBox.put('totalPoints', totalPoints.value);
  }

  void updateStreak() {
    final lastTaskDate = _settingsBox.get('lastTaskDate');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayStr = today.toIso8601String().split('T')[0];

    if (lastTaskDate == null) {
      currentStreak.value = 1;
    } else {
      final last = DateTime.tryParse(lastTaskDate.toString());
      if (last == null) {
        currentStreak.value = 1;
      } else {
        final lastDay = DateTime(last.year, last.month, last.day);
        final diff = today.difference(lastDay).inDays;
        if (diff == 1) {
          currentStreak.value++;
        } else if (diff > 1) {
          currentStreak.value = 1;
        }
      }
    }

    if (currentStreak.value > longestStreak.value) {
      longestStreak.value = currentStreak.value;
      _settingsBox.put('longestStreak', longestStreak.value);
    }

    _settingsBox.put('currentStreak', currentStreak.value);
    _settingsBox.put('lastTaskDate', todayStr);

    if (currentStreak.value >= 7) {
      _updateProgress('streak_7', setExactCount: currentStreak.value);
    }
    if (currentStreak.value >= 30) {
      _updateProgress('persistent_planter', setExactCount: currentStreak.value);
    }
  }

  void _showBadgeOverlay(BadgeModel badge) {
    final context = Get.context;
    if (context == null) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                          const Color(0xFF173826).withValues(alpha: 0.92),
                          const Color(0xFF0C2016).withValues(alpha: 0.95),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.94),
                          const Color(0xFFE7F8EE).withValues(alpha: 0.95),
                        ],
                ),
                border: Border.all(color: AppColors.glassBorder(isDark)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(badge.iconEmoji, style: const TextStyle(fontSize: 72)),
                  const SizedBox(height: 14),
                  Text(
                    'অভিনন্দন! 🎉',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'আপনি "${badge.nameBn}" ব্যাজ অর্জন করেছেন',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    child: const Text('দারুণ! 🌿'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension BadgeExtension on BadgeModel {
  BadgeModel copyWith(
      {int? currentCount, bool? isEarned, DateTime? earnedDate}) {
    return BadgeModel(
      id: id,
      name: name,
      nameBn: nameBn,
      description: description,
      descriptionBn: descriptionBn,
      category: category,
      iconEmoji: iconEmoji,
      iconColor: iconColor,
      requiredCount: requiredCount,
      currentCount: currentCount ?? this.currentCount,
      isEarned: isEarned ?? this.isEarned,
      earnedDate: earnedDate ?? this.earnedDate,
    );
  }
}
