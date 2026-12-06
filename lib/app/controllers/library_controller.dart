import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../utils/constants.dart';

class LibraryController extends GetxController {
  final encyclopedia = <dynamic>[].obs;
  final recipes = <dynamic>[].obs;
  final companions = <dynamic>[].obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadAllData();
  }

  Future<void> loadAllData() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        rootBundle.loadString(AppConstants.plantsDataAsset),
        rootBundle.loadString(AppConstants.recipesDataAsset),
        rootBundle.loadString(AppConstants.companionsDataAsset),
      ]);

      encyclopedia.assignAll(json.decode(results[0]) as List<dynamic>);
      recipes.assignAll(json.decode(results[1]) as List<dynamic>);
      companions.assignAll(json.decode(results[2]) as List<dynamic>);
    } catch (_) {
      // Keep existing data if reload fails
    } finally {
      isLoading.value = false;
    }
  }
}
