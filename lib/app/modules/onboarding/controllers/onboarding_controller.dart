import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../../controllers/garden_controller.dart';
import '../../../controllers/routine_controller.dart';
import '../../../controllers/weather_controller.dart';
import '../../../data/models/plant_model.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/hive_boxes.dart';
import '../../home/controllers/home_controller.dart';

class OnboardingController extends GetxController {
  final _box = Hive.box(HiveBoxes.settings);
  final pageController = PageController();

  final currentPage = 0.obs;
  final nameController = TextEditingController();
  final cityController = TextEditingController(text: 'ঢাকা');
  final selectedGardenerType = '🌿 শখের বাগানি'.obs;
  final selectedPlantTypes = <String>['🌸 ফুলের গাছ', '🥬 সবজি'].obs;
  final seedStarterPlants = true.obs;
  final isFinishing = false.obs;

  @override
  void onClose() {
    pageController.dispose();
    nameController.dispose();
    cityController.dispose();
    super.onClose();
  }

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void next() {
    if (currentPage.value < 4) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void previous() {
    if (currentPage.value > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void skip() {
    pageController.animateToPage(
      4,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> finishOnboarding() async {
    if (isFinishing.value) return;

    final name = nameController.text.trim().isEmpty
        ? 'বাগানি'
        : nameController.text.trim();
    final city =
        cityController.text.trim().isEmpty ? 'ঢাকা' : cityController.text.trim();

    isFinishing.value = true;
    FocusManager.instance.primaryFocus?.unfocus();

    try {
      await _box.put('userName', name);
      await _box.put('userCity', city);
      await _box.put('gardenerType', selectedGardenerType.value);
      await _box.put('plantTypes', selectedPlantTypes.toList());
      await _box.put('onboardingDone', true);

      // Optionally seed 3 charming Bangladeshi starter plants if garden is empty
      if (seedStarterPlants.value &&
          Hive.box<PlantModel>(HiveBoxes.plants).isEmpty) {
        final garden = Get.find<GardenController>();
        final now = DateTime.now();
        await garden.addPlant(
          PlantModel(
            name: 'Tulsi (Holy Basil)',
            nameBn: 'তুলসী',
            nickname: 'তুলসী পাতা',
            nicknameBn: 'তুলসী পাতা',
            category: 'ভেষজ',
            location: 'বারান্দা',
            datePlanted: now.subtract(const Duration(days: 45)),
            waterFrequency: 'প্রতিদিন',
            sunlightNeed: 'পূর্ণ রোদ',
            healthScore: 92,
            notes: 'সকালের রোদে রাখলে পাতা খুব সুন্দর সতেজ থাকে।',
          ),
          notifyGamification: false,
        );
        await garden.addPlant(
          PlantModel(
            name: 'Jasmine (Beli)',
            nameBn: 'বেলী ফুল',
            nickname: 'সাদা বেলী',
            nicknameBn: 'সাদা বেলী',
            category: 'ফুলের গাছ',
            location: 'ছাদ',
            datePlanted: now.subtract(const Duration(days: 90)),
            waterFrequency: '২দিনে',
            sunlightNeed: 'পূর্ণ রোদ',
            healthScore: 72,
            notes: 'ফুল ফোটা শেষ হলে হালকা ডাল ছাঁটাই করতে হবে।',
          ),
          notifyGamification: false,
        );
        await garden.addPlant(
          PlantModel(
            name: 'Tomato',
            nameBn: 'টমেটো',
            nickname: 'টবের টমেটো',
            nicknameBn: 'টবের টমেটো',
            category: 'সবজি',
            location: 'ছাদ',
            datePlanted: now.subtract(const Duration(days: 22)),
            waterFrequency: 'প্রতিদিন',
            sunlightNeed: 'পূর্ণ রোদ',
            healthScore: 86,
            notes: 'প্রতি সপ্তাহে কলার খোসার তরল সার দিলে ফলন বাড়ে।',
          ),
          notifyGamification: false,
        );

        await Get.find<RoutineController>().generateAiRoutine();
      }

      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().refreshProfile();
      }
      if (Get.isRegistered<WeatherController>()) {
        Get.find<WeatherController>().updateCity(city);
      }

      Get.offAllNamed(AppRoutes.main);
    } catch (_) {
      isFinishing.value = false;
      Get.snackbar('ত্রুটি', 'তথ্য সংরক্ষণ করতে সমস্যা হয়েছে');
    }
  }
}
