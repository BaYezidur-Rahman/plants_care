import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../../controllers/garden_controller.dart';
import '../../../controllers/routine_controller.dart';
import '../../../data/models/task_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/bangla_numbers.dart';
import '../../../utils/date_helpers.dart';
import '../../../widgets/glass_container.dart';

class RoutineView extends GetView<RoutineController> {
  const RoutineView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            _buildCalendarStrip(context),
            const SizedBox(height: 14),
            Expanded(child: _buildTaskList(context)),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 84),
        child: FloatingActionButton.extended(
          heroTag: 'routine_add_fab',
          onPressed: () => _showAddTaskSheet(context),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(IconsaxPlusBold.add),
          label: const Text('কাজ যোগ করুন',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('যত্নের রুটিন 📅',
                    style: AppTextStyles.displayMedium(context)),
                Obx(
                  () => Text(
                    DateHelpers.banglaDate(controller.selectedDate.value),
                    style: AppTextStyles.labelSmall(context),
                  ),
                ),
              ],
            ),
          ),
          Obx(
            () => GlassPill(
              selected: true,
              onTap: controller.isGenerating.value
                  ? null
                  : () => controller.generateAiRoutine(),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: controller.isGenerating.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(IconsaxPlusBold.magic_star,
                            color: Colors.white, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'AI রুটিন',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarStrip(BuildContext context) {
    return SizedBox(
      height: 88,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 21,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        itemBuilder: (context, index) {
          final date = DateTime.now().add(Duration(days: index - 2));

          return Obx(() {
            final sel = controller.selectedDate.value;
            final isSelected = sel.year == date.year &&
                sel.month == date.month &&
                sel.day == date.day;
            final now = DateTime.now();
            final isToday = now.year == date.year &&
                now.month == date.month &&
                now.day == date.day;
            final hasTasks = controller.getTasksForDate(date).isNotEmpty;

            return GestureDetector(
              onTap: () => controller.selectedDate.value = date,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                width: 60,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.primaryGradient : null,
                  color: isSelected
                      ? null
                      : AppColors.glassFillTop(
                          Theme.of(context).brightness == Brightness.dark),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.accent.withValues(alpha: 0.7)
                        : (isToday
                            ? AppColors.primaryFor(context)
                            : AppColors.glassBorder(
                                Theme.of(context).brightness ==
                                    Brightness.dark)),
                    width: isToday && !isSelected ? 1.6 : 1.1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateHelpers.getBanglaDay(date),
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white70
                            : AppColors.textSecondaryFor(context),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      BanglaNumbers.toBangla(date.day.toString()),
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimaryFor(context),
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasTasks
                            ? (isSelected
                                ? Colors.white
                                : AppColors.primaryFor(context))
                            : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildTaskList(BuildContext context) {
    return Obx(() {
      final tasks = controller.getTasksForDate(controller.selectedDate.value);

      if (tasks.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 120),
            child: GlassCard(
              padding: const EdgeInsets.all(26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🌿✨', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text('এই দিনে কোনো কাজ নেই!',
                      style: AppTextStyles.titleLarge(context)),
                  const SizedBox(height: 6),
                  Text(
                    'উপরের "AI রুটিন" বা নিচের "কাজ যোগ করুন" বাটনে ট্যাপ করে পরিকল্পনা সাজান',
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
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 150),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          final color = _getTaskColor(task.taskType);

          return Dismissible(
            key: ValueKey(task.id),
            direction: DismissDirection.endToStart,
            background: Container(
              margin: const EdgeInsets.only(bottom: 12),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 22),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(IconsaxPlusBold.trash, color: Colors.white),
            ),
            onDismissed: (_) => controller.deleteTask(task.id),
            child: GlassCard(
              margin: const EdgeInsets.only(bottom: 12),
              tintColor: task.isCompleted ? AppColors.success : color,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.18),
                    child: Icon(_getTaskIcon(task.taskType),
                        color: color, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.titleBn,
                          style: AppTextStyles.titleMedium(context).copyWith(
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: task.isCompleted
                                ? AppColors.textHintFor(context)
                                : AppColors.textPrimaryFor(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${task.plantNameBn} • ${task.scheduledTime}',
                          style: AppTextStyles.labelSmall(context),
                        ),
                      ],
                    ),
                  ),
                  Checkbox(
                    value: task.isCompleted,
                    onChanged: (_) => controller.toggleTask(task.id),
                    activeColor: AppColors.primary,
                    shape: const CircleBorder(),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: (index * 45).ms).slideY(begin: 0.06);
        },
      );
    });
  }

  void _showAddTaskSheet(BuildContext context) {
    final garden = Get.find<GardenController>();
    final titleCtrl = TextEditingController();
    final selectedType = 'water'.obs;
    final selectedSlot = 'morning'.obs;
    final selectedPlantName = (garden.plants.isNotEmpty
            ? garden.plants.first.nameBn
            : 'সাধারণ বাগান')
        .obs;
    final selectedPlantId =
        (garden.plants.isNotEmpty ? garden.plants.first.id : 'general').obs;

    final typeLabels = {
      'water': '💧 পানি দিন',
      'fertilize': '🌿 সার দিন',
      'prune': '✂️ ছাঁটাই',
      'pesticide': '🛡️ স্প্রে',
    };
    final slotLabels = {
      'morning': '🌅 সকাল ০৮:০০',
      'afternoon': '☀️ দুপুর ০২:০০',
      'evening': '🌇 বিকেল ০৫:০০',
    };

    Get.bottomSheet(
      GlassBottomSheet(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('নতুন যত্নের কাজ যোগ করুন 🌿',
                  style: AppTextStyles.titleLarge(context)),
              const SizedBox(height: 16),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  hintText: 'কাজের নাম (যেমন: তুলসী গাছে পানি দিন)',
                  prefixIcon: Icon(IconsaxPlusLinear.task_square),
                ),
              ),
              const SizedBox(height: 16),
              if (garden.plants.isNotEmpty) ...[
                Text('গাছ নির্বাচন করুন',
                    style: AppTextStyles.titleMedium(context)),
                const SizedBox(height: 8),
                Obx(
                  () => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: garden.plants.map((p) {
                      final isSel = selectedPlantId.value == p.id;
                      return GlassPill(
                        selected: isSel,
                        onTap: () {
                          selectedPlantId.value = p.id;
                          selectedPlantName.value = p.nameBn;
                        },
                        child: Text(
                          p.nameBn,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSel
                                ? Colors.white
                                : AppColors.textPrimaryFor(context),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text('কাজের ধরন', style: AppTextStyles.titleMedium(context)),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: typeLabels.entries.map((e) {
                    final isSel = selectedType.value == e.key;
                    return GlassPill(
                      selected: isSel,
                      onTap: () => selectedType.value = e.key,
                      child: Text(
                        e.value,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isSel
                              ? Colors.white
                              : AppColors.textPrimaryFor(context),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              Text('সময়', style: AppTextStyles.titleMedium(context)),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: slotLabels.entries.map((e) {
                    final isSel = selectedSlot.value == e.key;
                    return GlassPill(
                      selected: isSel,
                      onTap: () => selectedSlot.value = e.key,
                      child: Text(
                        e.value,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isSel
                              ? Colors.white
                              : AppColors.textPrimaryFor(context),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () async {
                  final rawTitle = titleCtrl.text.trim();
                  final title = rawTitle.isEmpty
                      ? '${selectedPlantName.value} — ${typeLabels[selectedType.value]}'
                      : rawTitle;
                  final task = TaskModel(
                    plantId: selectedPlantId.value,
                    plantName: selectedPlantName.value,
                    plantNameBn: selectedPlantName.value,
                    title: title,
                    titleBn: title,
                    taskType: selectedType.value,
                    scheduledDate: controller.selectedDate.value,
                    scheduledTime: slotLabels[selectedSlot.value] ?? 'সকাল ০৮:০০',
                    timeSlot: selectedSlot.value,
                    repeatType: 'once',
                    priority: 'medium',
                  );
                  await controller.addTask(task);
                  Get.back();
                  Get.snackbar('কাজ যুক্ত হয়েছে ✨', title);
                },
                child: const Text('রুটিনে সংরক্ষণ করুন'),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  IconData _getTaskIcon(String type) {
    switch (type) {
      case 'water':
        return IconsaxPlusBold.drop;
      case 'fertilize':
        return IconsaxPlusBold.element_plus;
      case 'prune':
        return IconsaxPlusBold.scissor_1;
      case 'pesticide':
        return IconsaxPlusBold.shield_tick;
      default:
        return IconsaxPlusBold.task_square;
    }
  }

  Color _getTaskColor(String type) {
    switch (type) {
      case 'water':
        return AppColors.water;
      case 'fertilize':
        return AppColors.soil;
      case 'prune':
        return AppColors.leafEmerald;
      case 'pesticide':
        return AppColors.error;
      default:
        return AppColors.success;
    }
  }
}
