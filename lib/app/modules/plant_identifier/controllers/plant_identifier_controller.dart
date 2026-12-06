import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import '../../../controllers/gamification_controller.dart';
import '../../../controllers/garden_controller.dart';
import '../../../data/models/plant_model.dart';
import '../../../data/services/gemini_service.dart';
import '../../../utils/hive_boxes.dart';

enum IdentifierState { idle, loading, success, error, notPlant }

class PlantIdentifierController extends GetxController {
  final GeminiService _geminiService = GeminiService();
  final _historyBox = Hive.box(HiveBoxes.settings);

  final state = IdentifierState.idle.obs;
  final result = Rx<Map<String, dynamic>?>(null);
  final selectedImageBytes = Rx<Uint8List?>(null);
  final selectedImagePath = Rx<String?>(null);
  final history = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadHistory();
  }

  void _loadHistory() {
    final list = _historyBox.get('id_history', defaultValue: []);
    if (list is List) {
      history.assignAll(
        list.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
      );
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: source, imageQuality: 70);
      if (image != null) {
        final bytes = await image.readAsBytes();
        selectedImageBytes.value = bytes;
        selectedImagePath.value = image.path;
        await identify();
      }
    } catch (_) {
      Get.snackbar('ত্রুটি', 'ছবি সংগ্রহ করা যায়নি');
    }
  }

  Future<void> runQuickDemoScan() async {
    // Lets users preview the identifier even without a camera (e.g., on desktop/web)
    selectedImageBytes.value = Uint8List.fromList(
      List<int>.generate(64, (i) => (i * 13 + DateTime.now().second) % 256),
    );
    selectedImagePath.value = null;
    await identify();
  }

  Future<void> identify() async {
    final bytes = selectedImageBytes.value;
    if (bytes == null) return;

    state.value = IdentifierState.loading;
    try {
      final data = await _geminiService.identifyPlant(bytes);

      if (data['isPlant'] == false || ((data['confidence'] as num?) ?? 0) < 30) {
        state.value = IdentifierState.notPlant;
      } else {
        result.value = data;
        state.value = IdentifierState.success;
        _addToHistory(data);
        if (Get.isRegistered<GamificationController>()) {
          Get.find<GamificationController>().onPlantIdentified();
        }
      }
    } catch (_) {
      state.value = IdentifierState.error;
    }
  }

  Future<void> addIdentifiedToGarden() async {
    final data = result.value;
    if (data == null) return;
    final care = (data['careBasics'] as Map?) ?? {};
    final plant = PlantModel(
      name: (data['plantName'] ?? 'Plant').toString(),
      nameBn: (data['plantNameBn'] ?? 'নতুন গাছ').toString(),
      nickname: (data['plantNameBn'] ?? 'নতুন গাছ').toString(),
      nicknameBn: (data['plantNameBn'] ?? 'নতুন গাছ').toString(),
      category: 'অন্যান্য',
      location: 'বারান্দা',
      datePlanted: DateTime.now(),
      waterFrequency: (care['water'] ?? '২দিনে').toString(),
      sunlightNeed: (care['sunlight'] ?? 'আংশিক ছায়া').toString(),
      photoPath: selectedImagePath.value,
      notes: (data['description'] ?? '').toString(),
      healthScore: 95,
    );

    await Get.find<GardenController>().addPlant(plant);
    Get.snackbar(
      'বাগানে যুক্ত হয়েছে! 🌱',
      '"${plant.nameBn}" আপনার বাগানে সংরক্ষণ করা হয়েছে',
    );
  }

  void _addToHistory(Map<String, dynamic> data) {
    final newItem = {
      'name': (data['plantNameBn'] ?? 'গাছ').toString(),
      'english': (data['plantName'] ?? '').toString(),
      'date': DateTime.now().toIso8601String(),
    };

    final currentList = List<Map<String, dynamic>>.from(history);
    currentList.insert(0, newItem);
    if (currentList.length > 10) currentList.removeLast();

    history.assignAll(currentList);
    _historyBox.put('id_history', currentList);
  }

  void reset() {
    state.value = IdentifierState.idle;
    selectedImageBytes.value = null;
    selectedImagePath.value = null;
    result.value = null;
  }
}
