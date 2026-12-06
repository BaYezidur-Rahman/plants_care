import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../../controllers/backup_controller.dart';
import '../../../data/models/compost_model.dart';
import '../../../data/models/journal_entry_model.dart';
import '../../../data/models/plant_model.dart';
import '../../../data/models/task_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/bangla_numbers.dart';
import '../../../utils/date_helpers.dart';
import '../../../utils/hive_boxes.dart';
import '../../../widgets/botanical_background.dart';
import '../../../widgets/glass_container.dart';

class BackupView extends StatefulWidget {
  const BackupView({super.key});

  @override
  State<BackupView> createState() => _BackupViewState();
}

class _BackupViewState extends State<BackupView> {
  final controller = Get.find<BackupController>();
  final _restoreTextController = TextEditingController();

  @override
  void dispose() {
    _restoreTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plantCount = Hive.box<PlantModel>(HiveBoxes.plants).length;
    final taskCount = Hive.box<TaskModel>(HiveBoxes.tasks).length;
    final journalCount = Hive.box<JournalEntryModel>(HiveBoxes.journals).length;
    final compostCount = Hive.box<CompostModel>(HiveBoxes.composts).length;

    return BotanicalGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('ব্যাকআপ ও রিস্টোর ☁️')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassCard(
                tintColor: AppColors.water,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('📦', style: TextStyle(fontSize: 34)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('বর্তমান বাগানের ডাটা',
                                  style: AppTextStyles.titleLarge(context)),
                              Obx(
                                () => Text(
                                  controller.lastBackupDate.value != null
                                      ? 'সর্বশেষ ব্যাকআপ: ${DateHelpers.banglaDate(controller.lastBackupDate.value!)}'
                                      : 'এখনো কোনো ব্যাকআপ নেওয়া হয়নি',
                                  style: AppTextStyles.labelSmall(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _countChip(context, '🌿 গাছ', plantCount),
                        _countChip(context, '📅 কাজ', taskCount),
                        _countChip(context, '📝 ডায়েরি', journalCount),
                        _countChip(context, '♻️ কম্পোস্ট', compostCount),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Obx(
                      () => ElevatedButton.icon(
                        onPressed: controller.isLoading.value
                            ? null
                            : controller.exportBackupToClipboard,
                        icon: const Icon(IconsaxPlusBold.copy, size: 18),
                        label: const Text('JSON ব্যাকআপ কপি করুন'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ব্যাকআপ রিস্টোর করুন 🔄',
                        style: AppTextStyles.titleLarge(context)),
                    const SizedBox(height: 6),
                    Text(
                      'পূর্বে সংরক্ষিত JSON ব্যাকআপ নিচে পেস্ট করে আপনার সমস্ত গাছ, রুটিন ও ডায়েরি ফিরিয়ে আনুন।',
                      style: AppTextStyles.bodyMedium(context),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _restoreTextController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: '{"app": "plantcare_pro", ...}',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(
                      () => OutlinedButton.icon(
                        onPressed: controller.isLoading.value
                            ? null
                            : () async {
                                final ok = await controller.restoreFromJson(
                                  _restoreTextController.text.trim(),
                                );
                                if (ok) {
                                  _restoreTextController.clear();
                                  setState(() {});
                                }
                              },
                        icon: Icon(IconsaxPlusBold.import_1,
                            color: AppColors.primaryFor(context)),
                        label: Text(
                          'ডাটা রিস্টোর করুন',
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countChip(BuildContext context, String label, int count) {
    return GlassPill(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        '$label: ${BanglaNumbers.toBangla(count.toString())}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimaryFor(context),
        ),
      ),
    );
  }
}
