import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app/bindings/initial_binding.dart';
import 'app/controllers/language_controller.dart';
import 'app/controllers/theme_controller.dart';
import 'app/data/models/badge_model.dart';
import 'app/data/models/care_log_model.dart';
import 'app/data/models/chat_message_model.dart';
import 'app/data/models/compost_model.dart';
import 'app/data/models/journal_entry_model.dart';
import 'app/data/models/plant_model.dart';
import 'app/data/models/task_model.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_colors.dart';
import 'app/theme/app_theme.dart';
import 'app/utils/app_transitions.dart';
import 'app/utils/app_translations.dart';
import 'app/utils/hive_boxes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      debugPrint('Flutter Error: ${details.exception}');
    }
  };

  // Initialize date formatting locales (fixes bn DateFormat crashes) & timezones
  await Future.wait([
    initializeDateFormatting('bn', null),
    initializeDateFormatting('en', null),
  ]);
  tz.initializeTimeZones();

  // Initialize Hive & register all adapters safely
  await Hive.initFlutter();
  _registerAdapters();

  // Open all boxes once at startup
  await Future.wait([
    Hive.openBox(HiveBoxes.settings),
    Hive.openBox<PlantModel>(HiveBoxes.plants),
    Hive.openBox<TaskModel>(HiveBoxes.tasks),
    Hive.openBox<CareLogModel>(HiveBoxes.careLogs),
    Hive.openBox<JournalEntryModel>(HiveBoxes.journals),
    Hive.openBox<ChatMessageModel>(HiveBoxes.chats),
    Hive.openBox<CompostModel>(HiveBoxes.composts),
    Hive.openBox<BadgeModel>(HiveBoxes.badges),
    Hive.openBox(HiveBoxes.library),
    Hive.openBox(HiveBoxes.bookmarks),
  ]);

  // Essential app-wide controllers
  Get.put(ThemeController(), permanent: true);
  Get.put(LanguageController(), permanent: true);

  runApp(const MyApp());
}

void _registerAdapters() {
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(PlantModelAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(TaskModelAdapter());
  if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(CareLogModelAdapter());
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(JournalEntryModelAdapter());
  }
  if (!Hive.isAdapterRegistered(4)) {
    Hive.registerAdapter(ChatMessageModelAdapter());
  }
  if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(CompostModelAdapter());
  if (!Hive.isAdapterRegistered(6)) Hive.registerAdapter(BadgeModelAdapter());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final languageController = Get.find<LanguageController>();

    return Obx(
      () => GetMaterialApp(
        title: 'গাছের যত্ন • PlantCare Pro',
        debugShowCheckedModeBanner: false,
        translations: AppTranslations(),
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeController.themeMode.value,
        locale: Locale(languageController.locale.value),
        fallbackLocale: const Locale('bn'),
        supportedLocales: const [
          Locale('bn'),
          Locale('en'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialRoute: AppRoutes.splash,
        getPages: AppPages.routes,
        initialBinding: InitialBinding(),
        defaultTransition: Transition.fade,
        customTransition: CustomFadeScaleTransition(),
        transitionDuration: const Duration(milliseconds: 350),
        builder: (context, child) {
          ErrorWidget.builder = (details) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return Scaffold(
              backgroundColor:
                  isDark ? AppColors.darkBackground : AppColors.background,
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🌿', style: TextStyle(fontSize: 48)),
                      const SizedBox(height: 12),
                      Text(
                        'কিছু একটা সমস্যা হয়েছে!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          };
          return child ?? const SizedBox.shrink();
        },
      ),
    );
  }
}
