import 'dart:async';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../data/models/compost_model.dart';
import '../utils/hive_boxes.dart';
import 'notification_controller.dart';
import 'gamification_controller.dart';

class CompostController extends GetxController {
  late Box<CompostModel> _compostBox;
  final _notifController = Get.find<NotificationController>();

  final batches = <CompostModel>[].obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _compostBox = Hive.box<CompostModel>(HiveBoxes.composts);
    reloadBatches();
  }

  @override
  void onReady() {
    super.onReady();
    _checkMaturity();
    _startTimer();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void reloadBatches() {
    batches.assignAll(
      _compostBox.values.toList()
        ..sort((a, b) => b.startDate.compareTo(a.startDate)),
    );
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      batches.refresh();
      _checkMaturity();
    });
  }

  Future<void> addBatch(String type, int daysToMature,
      {List<String> ingredients = const []}) async {
    final now = DateTime.now();
    final batch = CompostModel(
      id: 'compost_${now.millisecondsSinceEpoch}',
      name: type,
      startDate: now,
      estimatedDays: daysToMature,
      ingredients: ingredients,
      isReady: false,
    );
    await _compostBox.put(batch.id, batch);
    reloadBatches();
    _notifController.scheduleCompostReady(batch);
  }

  Future<void> markBatchReady(CompostModel batch) async {
    if (batch.isReady) return;
    final updated = batch.copyWith(isReady: true, readyDate: DateTime.now());
    await _compostBox.put(batch.id, updated);
    reloadBatches();
    if (Get.isRegistered<GamificationController>()) {
      Get.find<GamificationController>().onCompostCompleted();
    }
  }

  Future<void> deleteBatch(String id) async {
    await _compostBox.delete(id);
    await _notifController.cancelNotification(id.hashCode);
    reloadBatches();
  }

  Future<void> _checkMaturity() async {
    final now = DateTime.now();
    for (var i = 0; i < batches.length; i++) {
      final b = batches[i];
      if (!b.isReady && now.isAfter(b.expectedReadyDate)) {
        final updated = b.copyWith(isReady: true, readyDate: now);
        await _compostBox.put(b.id, updated);
        batches[i] = updated;
        if (Get.isRegistered<GamificationController>()) {
          Get.find<GamificationController>().onCompostCompleted();
        }
      }
    }
  }

  double getProgress(CompostModel batch) {
    if (batch.isReady) return 1.0;
    final total = batch.expectedReadyDate.difference(batch.startDate).inSeconds;
    final elapsed = DateTime.now().difference(batch.startDate).inSeconds;
    if (total <= 0) return 1.0;
    return (elapsed / total).clamp(0.05, 1.0);
  }

  int getDaysRemaining(CompostModel batch) {
    if (batch.isReady) return 0;
    final diff = batch.expectedReadyDate.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }
}
