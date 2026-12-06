import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../data/models/care_log_model.dart';
import '../data/models/journal_entry_model.dart';
import '../data/models/plant_model.dart';
import '../data/repositories/plant_repository.dart';
import '../utils/hive_boxes.dart';
import 'gamification_controller.dart';

class GardenController extends GetxController {
  final PlantRepository _repository = PlantRepository();
  late Box<PlantModel> _plantBox;
  late Box<CareLogModel> _careLogBox;
  late Box<JournalEntryModel> _journalBox;

  final plants = <PlantModel>[].obs;
  final careLogs = <CareLogModel>[].obs;
  final journals = <JournalEntryModel>[].obs;
  final isLoading = false.obs;

  // Filter & Search
  final filterCategory = 'সব'.obs;
  final sortBy = 'urgent'.obs; // urgent, name, health, date
  final searchQuery = ''.obs;
  final isGridView = true.obs;

  @override
  void onInit() {
    super.onInit();
    _plantBox = Hive.box<PlantModel>(HiveBoxes.plants);
    _careLogBox = Hive.box<CareLogModel>(HiveBoxes.careLogs);
    _journalBox = Hive.box<JournalEntryModel>(HiveBoxes.journals);
    _repository.init().then((_) => loadAll());
  }

  void loadAll() {
    loadPlants();
    loadCareLogs();
    loadJournals();
  }

  void loadPlants() {
    plants.assignAll(_plantBox.values.toList());
  }

  void loadCareLogs() {
    final list = _careLogBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    careLogs.assignAll(list);
  }

  void loadJournals() {
    final list = _journalBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    journals.assignAll(list);
  }

  List<PlantModel> get filteredPlants {
    var list = plants.toList();

    if (filterCategory.value.isNotEmpty && filterCategory.value != 'সব') {
      list = list.where((p) => p.category == filterCategory.value).toList();
    }

    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      list = list
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.nameBn.toLowerCase().contains(q) ||
              p.nickname.toLowerCase().contains(q) ||
              p.nicknameBn.toLowerCase().contains(q))
          .toList();
    }

    switch (sortBy.value) {
      case 'name':
        list.sort((a, b) => a.nameBn.compareTo(b.nameBn));
        break;
      case 'health':
        list.sort((a, b) => b.healthScore.compareTo(a.healthScore));
        break;
      case 'date':
        list.sort((a, b) => b.datePlanted.compareTo(a.datePlanted));
        break;
      case 'urgent':
      default:
        list.sort((a, b) => a.healthScore.compareTo(b.healthScore));
        break;
    }

    return list;
  }

  Map<String, int> get stats {
    final total = plants.length;
    final needCare = plants.where((p) => p.healthScore < 70).length;
    final healthy = plants.where((p) => p.healthScore >= 80).length;
    return {'total': total, 'needCare': needCare, 'healthy': healthy};
  }

  PlantModel? getPlantById(String id) {
    return _plantBox.get(id);
  }

  Future<void> addPlant(PlantModel plant, {bool notifyGamification = true}) async {
    await _repository.addPlant(plant);
    loadPlants();
    if (notifyGamification && Get.isRegistered<GamificationController>()) {
      Get.find<GamificationController>().onPlantAdded();
    }
  }

  Future<void> updatePlant(PlantModel plant) async {
    await _repository.updatePlant(plant);
    loadPlants();
  }

  Future<void> deletePlant(String id) async {
    await _repository.deletePlant(id);
    loadPlants();
  }

  Future<void> logCareAction({
    required PlantModel plant,
    required String logType,
    String? notes,
  }) async {
    final now = DateTime.now();
    final log = CareLogModel(
      plantId: plant.id,
      plantName: plant.nameBn,
      logType: logType,
      date: now,
      notes: notes,
    );
    await _careLogBox.put(log.id, log);
    loadCareLogs();

    // Boost health score & update last care timestamps
    final boostedScore = (plant.healthScore + 8).clamp(0, 100);
    final updated = plant.copyWith(
      healthScore: boostedScore,
      lastWatered: logType == 'water' ? now : plant.lastWatered,
      lastFertilized: logType == 'fertilize' ? now : plant.lastFertilized,
      lastPruned: logType == 'prune' ? now : plant.lastPruned,
    );
    await updatePlant(updated);

    if (Get.isRegistered<GamificationController>()) {
      Get.find<GamificationController>().onTaskComplete();
    }
  }

  List<CareLogModel> getCareLogsForPlant(String plantId) {
    return careLogs.where((l) => l.plantId == plantId).toList();
  }

  Future<void> addJournalEntry({
    required PlantModel plant,
    required String note,
    required String mood,
  }) async {
    final entry = JournalEntryModel(
      plantId: plant.id,
      plantName: plant.nameBn,
      date: DateTime.now(),
      note: note,
      mood: mood,
    );
    await _journalBox.put(entry.id, entry);
    loadJournals();
  }

  Future<void> deleteJournalEntry(String entryId) async {
    await _journalBox.delete(entryId);
    loadJournals();
  }

  List<JournalEntryModel> getJournalsForPlant(String plantId) {
    return journals.where((j) => j.plantId == plantId).toList();
  }

  String calculateAge(DateTime datePlanted) {
    final now = DateTime.now();
    final difference = now.difference(datePlanted);
    final days = difference.inDays < 0 ? 0 : difference.inDays;

    if (days == 0) {
      return 'আজ লাগানো';
    } else if (days < 30) {
      return '$days দিন';
    } else if (days < 365) {
      final months = (days / 30).floor();
      final remainingDays = days % 30;
      return remainingDays > 0
          ? '$months মাস $remainingDays দিন'
          : '$months মাস';
    } else {
      final years = (days / 365).floor();
      final months = ((days % 365) / 30).floor();
      return months > 0 ? '$years বছর $months মাস' : '$years বছর';
    }
  }

  String getUrgencyLabel(PlantModel plant) {
    if (plant.healthScore < 45) return '⚠️ আজই যত্ন নিন';
    if (plant.healthScore < 75) return '💧 পানি দিন';
    return '✨ সতেজ আছে';
  }
}
