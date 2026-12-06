import 'package:get/get.dart';
import '../../../controllers/gamification_controller.dart';
import '../../../controllers/garden_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<GamificationController>()) {
      Get.lazyPut<GamificationController>(() => GamificationController());
    }
    if (!Get.isRegistered<GardenController>()) {
      Get.lazyPut<GardenController>(() => GardenController());
    }
  }
}
