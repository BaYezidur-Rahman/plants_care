import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../data/models/care_log_model.dart';
import '../data/models/compost_model.dart';
import '../data/models/journal_entry_model.dart';
import '../data/models/plant_model.dart';
import '../data/models/task_model.dart';
import '../utils/hive_boxes.dart';
import 'compost_controller.dart';
import 'gamification_controller.dart';
import 'garden_controller.dart';
import 'routine_controller.dart';

class BackupController extends GetxController {
  late Box _settingsBox;
  final isLoading = false.obs;
  final lastBackupDate = Rx<DateTime?>(null);
  final lastExportJson = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _settingsBox = Hive.box(HiveBoxes.settings);
    final saved = _settingsBox.get('lastBackupDate');
    if (saved != null) {
      lastBackupDate.value = DateTime.tryParse(saved.toString());
    }
  }

  String buildBackupJson() {
    final plants = Hive.box<PlantModel>(HiveBoxes.plants)
        .values
        .map((e) => e.toJson())
        .toList();
    final tasks = Hive.box<TaskModel>(HiveBoxes.tasks)
        .values
        .map((e) => e.toJson())
        .toList();
    final careLogs = Hive.box<CareLogModel>(HiveBoxes.careLogs)
        .values
        .map((e) => e.toJson())
        .toList();
    final journals = Hive.box<JournalEntryModel>(HiveBoxes.journals)
        .values
        .map((e) => e.toJson())
        .toList();
    final composts = Hive.box<CompostModel>(HiveBoxes.composts)
        .values
        .map((e) => e.toJson())
        .toList();

    final payload = {
      'app': 'plantcare_pro',
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': {
        'userName': _settingsBox.get('userName', defaultValue: 'বাগানি'),
        'userCity': _settingsBox.get('userCity', defaultValue: 'ঢাকা'),
        'gardenerType': _settingsBox.get('gardenerType', defaultValue: ''),
      },
      'plants': plants,
      'tasks': tasks,
      'careLogs': careLogs,
      'journals': journals,
      'composts': composts,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<void> exportBackupToClipboard() async {
    isLoading.value = true;
    try {
      final jsonStr = buildBackupJson();
      lastExportJson.value = jsonStr;
      await Clipboard.setData(ClipboardData(text: jsonStr));

      final now = DateTime.now();
      lastBackupDate.value = now;
      await _settingsBox.put('lastBackupDate', now.toIso8601String());

      if (Get.isRegistered<GamificationController>()) {
        Get.find<GamificationController>().onBackupCreated();
      }

      Get.snackbar(
        'ব্যাকআপ তৈরি হয়েছে! ✨',
        'সম্পূর্ণ JSON ব্যাকআপ ক্লিপবোর্ডে কপি করা হয়েছে',
      );
    } catch (e) {
      Get.snackbar('ত্রুটি', 'ব্যাকআপ তৈরি করতে সমস্যা হয়েছে');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> restoreFromJson(String rawJson) async {
    isLoading.value = true;
    try {
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      if (decoded['app'] != 'plantcare_pro') {
        Get.snackbar('ভুল ফরম্যাট', 'এটি গাছের যত্ন অ্যাপের সঠিক ব্যাকআপ নয়');
        return false;
      }

      final plantBox = Hive.box<PlantModel>(HiveBoxes.plants);
      final taskBox = Hive.box<TaskModel>(HiveBoxes.tasks);
      final careLogBox = Hive.box<CareLogModel>(HiveBoxes.careLogs);
      final journalBox = Hive.box<JournalEntryModel>(HiveBoxes.journals);
      final compostBox = Hive.box<CompostModel>(HiveBoxes.composts);

      for (final item in (decoded['plants'] as List<dynamic>? ?? [])) {
        final p = PlantModel.fromJson(Map<String, dynamic>.from(item));
        await plantBox.put(p.id, p);
      }
      for (final item in (decoded['tasks'] as List<dynamic>? ?? [])) {
        final t = TaskModel.fromJson(Map<String, dynamic>.from(item));
        await taskBox.put(t.id, t);
      }
      for (final item in (decoded['careLogs'] as List<dynamic>? ?? [])) {
        final c = CareLogModel.fromJson(Map<String, dynamic>.from(item));
        await careLogBox.put(c.id, c);
      }
      for (final item in (decoded['journals'] as List<dynamic>? ?? [])) {
        final j = JournalEntryModel.fromJson(Map<String, dynamic>.from(item));
        await journalBox.put(j.id, j);
      }
      for (final item in (decoded['composts'] as List<dynamic>? ?? [])) {
        final cp = CompostModel.fromJson(Map<String, dynamic>.from(item));
        await compostBox.put(cp.id, cp);
      }

      if (Get.isRegistered<GardenController>()) {
        Get.find<GardenController>().loadAll();
      }
      if (Get.isRegistered<RoutineController>()) {
        Get.find<RoutineController>().onInit();
      }
      if (Get.isRegistered<CompostController>()) {
        Get.find<CompostController>().reloadBatches();
      }

      Get.snackbar('রিস্টোর সফল! 🌿', 'আপনার বাগানের সমস্ত তথ্য পুনরুদ্ধার হয়েছে');
      return true;
    } catch (_) {
      Get.snackbar('ত্রুটি', 'সঠিক JSON ব্যাকআপ পেস্ট করুন');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
