import 'package:get/get.dart';
import '../controllers/garden_controller.dart';
import '../controllers/routine_controller.dart';
import '../controllers/library_controller.dart';
import '../controllers/ai_controller.dart';
import '../controllers/backup_controller.dart';
import '../controllers/weather_controller.dart';
import '../controllers/compost_controller.dart';
import '../controllers/gamification_controller.dart';
import '../controllers/notification_controller.dart';
import '../modules/home/controllers/home_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<GamificationController>(GamificationController(), permanent: true);
    Get.put<NotificationController>(NotificationController(), permanent: true);
    Get.put<RoutineController>(RoutineController(), permanent: true);
    Get.put<GardenController>(GardenController(), permanent: true);
    Get.put<WeatherController>(WeatherController(), permanent: true);
    Get.put<HomeController>(HomeController(), permanent: true);
    Get.put<LibraryController>(LibraryController(), permanent: true);
    Get.put<CompostController>(CompostController(), permanent: true);

    Get.lazyPut<AiController>(() => AiController(), fenix: true);
    Get.lazyPut<BackupController>(() => BackupController(), fenix: true);
  }
}
