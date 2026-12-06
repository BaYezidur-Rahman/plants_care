import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../data/models/task_model.dart';
import '../data/models/plant_model.dart';
import '../utils/hive_boxes.dart';
import 'gamification_controller.dart';
import 'notification_controller.dart';

class RoutineController extends GetxController {
  late Box<TaskModel> _taskBox;
  late Box<PlantModel> _plantBox;
  final _notifController = Get.find<NotificationController>();

  final tasks = <TaskModel>[].obs;
  final selectedDate = DateTime.now().obs;
  final isGenerating = false.obs;

  @override
  void onInit() {
    super.onInit();
    _taskBox = Hive.box<TaskModel>(HiveBoxes.tasks);
    _plantBox = Hive.box<PlantModel>(HiveBoxes.plants);
    _loadTasks();
  }

  void _loadTasks() {
    tasks.assignAll(
      _taskBox.values.toList()
        ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate)),
    );
  }

  List<TaskModel> getTasksForDate(DateTime date) {
    return tasks.where((task) {
      return task.scheduledDate.year == date.year &&
          task.scheduledDate.month == date.month &&
          task.scheduledDate.day == date.day;
    }).toList();
  }

  List<TaskModel> get todayPendingTasks {
    final now = DateTime.now();
    return getTasksForDate(now).where((t) => !t.isCompleted).toList();
  }

  Future<void> generateAiRoutine() async {
    final plants = _plantBox.values.toList();
    if (plants.isEmpty) {
      Get.snackbar(
        'বাগান খালি 🌱',
        'রুটিন তৈরি করতে আগে অন্তত একটি গাছ যোগ করুন!',
      );
      return;
    }

    isGenerating.value = true;
    try {
      final now = DateTime.now();
      final existingToday = getTasksForDate(now);
      int createdCount = 0;

      for (final plant in plants) {
        final alreadyHasWater = existingToday.any(
          (t) => t.plantId == plant.id && t.taskType == 'water',
        );
        if (!alreadyHasWater) {
          final task = TaskModel(
            id: 'task_${plant.id}_water_${now.year}${now.month}${now.day}',
            plantId: plant.id,
            plantName: plant.name,
            plantNameBn: plant.nameBn,
            title: 'Water ${plant.name}',
            titleBn: '${plant.nameBn} গাছে পানি দিন',
            taskType: 'water',
            scheduledDate: now,
            scheduledTime: 'সকাল ০৮:০০',
            timeSlot: 'morning',
            isCompleted: false,
            isAIGenerated: true,
            repeatType: plant.waterFrequency == 'প্রতিদিন' ? 'daily' : 'weekly',
            priority: plant.healthScore < 60 ? 'high' : 'medium',
          );
          await addTask(task);
          createdCount++;
        }

        // Also add a care check or fertilizer task for tomorrow if none exists
        final tomorrow = now.add(const Duration(days: 1));
        final alreadyHasCheck = getTasksForDate(tomorrow).any(
          (t) => t.plantId == plant.id && t.taskType == 'fertilize',
        );
        if (!alreadyHasCheck && plant.healthScore < 85) {
          final fertTask = TaskModel(
            id: 'task_${plant.id}_fert_${tomorrow.year}${tomorrow.month}${tomorrow.day}',
            plantId: plant.id,
            plantName: plant.name,
            plantNameBn: plant.nameBn,
            title: 'Check & feed ${plant.name}',
            titleBn: '${plant.nameBn} গাছে জৈব সার ও পাতা পরীক্ষা',
            taskType: 'fertilize',
            scheduledDate: tomorrow,
            scheduledTime: 'বিকেল ০৫:০০',
            timeSlot: 'evening',
            isCompleted: false,
            isAIGenerated: true,
            repeatType: 'weekly',
            priority: 'medium',
          );
          await addTask(fertTask);
          createdCount++;
        }
      }

      if (createdCount > 0) {
        Get.snackbar(
          'স্মার্ট রুটিন প্রস্তুত! ✨',
          'আপনার গাছগুলোর জন্য $createdCountটি নতুন কাজ যোগ করা হয়েছে',
        );
      } else {
        Get.snackbar(
          'রুটিন আপডেটেড 🌿',
          'আজকের সব গাছের জন্য রুটিন ইতিমধ্যে তৈরি আছে',
        );
      }
    } catch (_) {
      Get.snackbar('ত্রুটি', 'রুটিন তৈরি করতে সমস্যা হয়েছে');
    } finally {
      isGenerating.value = false;
    }
  }

  Future<void> addTask(TaskModel task) async {
    await _taskBox.put(task.id, task);
    await _notifController.scheduleTaskReminder(task);
    _loadTasks();
  }

  Future<void> deleteTask(String taskId) async {
    await _taskBox.delete(taskId);
    await _notifController.cancelNotification(taskId.hashCode);
    _loadTasks();
  }

  Future<void> toggleTask(String taskId) async {
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = tasks[index];
      final nowCompleted = !task.isCompleted;
      final updatedTask = task.copyWith(
        isCompleted: nowCompleted,
        completedAt: nowCompleted ? DateTime.now() : null,
      );
      await _taskBox.put(task.id, updatedTask);
      _loadTasks();

      if (nowCompleted && Get.isRegistered<GamificationController>()) {
        Get.find<GamificationController>().onTaskComplete();
      }
    }
  }

  Future<void> completeTask(String taskId) async {
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = tasks[index];
      if (!task.isCompleted) {
        final updatedTask = task.copyWith(
          isCompleted: true,
          completedAt: DateTime.now(),
        );
        await _taskBox.put(task.id, updatedTask);
        _loadTasks();

        if (Get.isRegistered<GamificationController>()) {
          Get.find<GamificationController>().onTaskComplete();
        }
      }
    }
  }

  Future<void> postponeWateringTasks() async {
    final today = DateTime.now();
    final todayTasks = getTasksForDate(today);
    bool postponedAny = false;

    for (final task in todayTasks) {
      if (task.taskType == 'water' && !task.isCompleted) {
        final tomorrow = today.add(const Duration(days: 1));
        final updatedTask = task.copyWith(scheduledDate: tomorrow);
        await _taskBox.put(task.id, updatedTask);
        postponedAny = true;
      }
    }

    if (postponedAny) {
      _loadTasks();
      if (Get.isRegistered<GamificationController>()) {
        Get.find<GamificationController>().onWeatherWise();
      }
    }
  }
}
