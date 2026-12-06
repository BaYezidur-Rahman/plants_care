import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../../controllers/garden_controller.dart';
import '../../../controllers/routine_controller.dart';
import '../../../data/models/plant_model.dart';
import '../../../data/models/task_model.dart';
import '../../../utils/hive_boxes.dart';
import '../../../data/services/plant_advisor_service.dart';

class HomeController extends GetxController {
  late Box _settingsBox;

  final currentIndex = 0.obs;
  final userName = 'বাগানি'.obs;
  final userCity = 'ঢাকা'.obs;
  final gardenerType = '🌿 শখের বাগানি'.obs;
  final greeting = 'সুপ্রভাত'.obs;
  final dailyTip = ''.obs;

  final activatedTabs = <int>[0].obs;
  final advisor = PlantAdvisorService();

  @override
  void onInit() {
    super.onInit();
    _settingsBox = Hive.box(HiveBoxes.settings);
    refreshProfile();
    _updateGreeting();
    _loadDailyTip();
  }

  void refreshProfile() {
    final name = _settingsBox.get('userName', defaultValue: 'বাগানি').toString();
    final city = _settingsBox.get('userCity', defaultValue: 'ঢাকা').toString();
    final gType = _settingsBox
        .get('gardenerType', defaultValue: '🌿 শখের বাগানি')
        .toString();

    userName.value = name.trim().isEmpty ? 'বাগানি' : name.trim();
    userCity.value = city.trim().isEmpty ? 'ঢাকা' : city.trim();
    gardenerType.value = gType.trim().isEmpty ? '🌿 শখের বাগানি' : gType.trim();
  }

  List<TaskModel> get todayTasks {
    if (!Get.isRegistered<RoutineController>()) return const [];
    return Get.find<RoutineController>().todayPendingTasks;
  }

  List<PlantModel> get recentPlants {
    if (!Get.isRegistered<GardenController>()) return const [];
    final all = Get.find<GardenController>().plants.toList();
    all.sort((a, b) => a.healthScore.compareTo(b.healthScore));
    return all.take(6).toList();
  }

  void _updateGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      greeting.value = 'সুপ্রভাত';
    } else if (hour < 17) {
      greeting.value = 'শুভ অপরাহ্ন';
    } else {
      greeting.value = 'শুভ সন্ধ্যা';
    }
  }

  void _loadDailyTip() {
    final tips = [
      'গাছের পাতায় সকালের দিকে হালকা জল স্প্রে করলে ধুলো দূর হয় ও সালোকসংশ্লেষণ ভালো হয়।',
      'আঙুল দিয়ে ১ ইঞ্চি মাটি শুকনো মনে হলে তবেই পানি দিন — অতিরিক্ত পানি শিকড়ের ক্ষতি করে।',
      'সকালের নরম রোদ (৭টা-১০টা) অধিকাংশ ছাদ ও বারান্দার গাছের জন্য সবচেয়ে উপকারী।',
      'প্রতি ১৫ দিনে একবার কলার খোসা ভেজানো পানি বা ভার্মি কম্পোস্ট দিন।',
      'হলুদ ও শুকনো পাতা নিয়মিত ছাঁটাই করলে নতুন কুঁড়ি দ্রুত বের হয়।',
    ];
    final dayOfYear =
        DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    dailyTip.value = tips[dayOfYear % tips.length];
  }

  void changeTabIndex(int index) {
    currentIndex.value = index;
    if (!activatedTabs.contains(index)) {
      activatedTabs.add(index);
    }
  }

  void changePage(int index) => changeTabIndex(index);

  Future<void> completeTask(String taskId) async {
    await Get.find<RoutineController>().completeTask(taskId);
  }
}
