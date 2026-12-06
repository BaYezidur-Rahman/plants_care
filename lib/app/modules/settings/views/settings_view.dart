import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../../controllers/language_controller.dart';
import '../../../controllers/notification_controller.dart';
import '../../../controllers/theme_controller.dart';
import '../../../controllers/weather_controller.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/hive_boxes.dart';
import '../../../widgets/botanical_background.dart';
import '../../../widgets/glass_container.dart';
import '../../home/controllers/home_controller.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _box = Hive.box(HiveBoxes.settings);
  late final TextEditingController _nameController;
  late final TextEditingController _cityController;
  bool _morningDigestEnabled = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: _box.get('userName', defaultValue: 'বাগানি').toString(),
    );
    _cityController = TextEditingController(
      text: _box.get('userCity', defaultValue: 'ঢাকা').toString(),
    );
    _morningDigestEnabled =
        _box.get('morningDigestEnabled', defaultValue: true) == true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim().isEmpty
        ? 'বাগানি'
        : _nameController.text.trim();
    final city = _cityController.text.trim().isEmpty
        ? 'ঢাকা'
        : _cityController.text.trim();

    await _box.put('userName', name);
    await _box.put('userCity', city);

    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().refreshProfile();
    }
    if (Get.isRegistered<WeatherController>()) {
      Get.find<WeatherController>().updateCity(city);
    }

    Get.snackbar('সংরক্ষিত হয়েছে 🌿', 'প্রোফাইল ও আবহাওয়ার শহর আপডেট হয়েছে');
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final langController = Get.find<LanguageController>();
    final notifController = Get.find<NotificationController>();

    return BotanicalGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('অ্যাপ সেটিংস ⚙️')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Card
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('বাগানির তথ্য 🌿',
                        style: AppTextStyles.titleLarge(context)),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'আপনার নাম',
                        prefixIcon: Icon(IconsaxPlusLinear.user),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _cityController,
                      decoration: const InputDecoration(
                        labelText: 'আপনার শহর (আবহাওয়ার জন্য)',
                        prefixIcon: Icon(IconsaxPlusLinear.location),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _saveProfile,
                      child: const Text('তথ্য সংরক্ষণ করুন'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Theme Mode Card
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('গ্লাস থিম 🎨',
                        style: AppTextStyles.titleLarge(context)),
                    const SizedBox(height: 12),
                    Obx(
                      () => Row(
                        children: [
                          _themeChoice(
                            context,
                            'সিস্টেম',
                            ThemeMode.system,
                            themeController,
                          ),
                          const SizedBox(width: 8),
                          _themeChoice(
                            context,
                            '☀️ লাইট',
                            ThemeMode.light,
                            themeController,
                          ),
                          const SizedBox(width: 8),
                          _themeChoice(
                            context,
                            '🌙 ডার্ক',
                            ThemeMode.dark,
                            themeController,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Language Card
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ভাষা 🌐', style: AppTextStyles.titleLarge(context)),
                    const SizedBox(height: 12),
                    Obx(
                      () => Row(
                        children: [
                          Expanded(
                            child: GlassPill(
                              selected: langController.locale.value == 'bn',
                              onTap: () => langController.setLanguage('bn'),
                              child: Center(
                                child: Text(
                                  '🇧🇩 বাংলা',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: langController.locale.value == 'bn'
                                        ? Colors.white
                                        : AppColors.textPrimaryFor(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GlassPill(
                              selected: langController.locale.value == 'en',
                              onTap: () => langController.setLanguage('en'),
                              child: Center(
                                child: Text(
                                  '🇬🇧 English',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: langController.locale.value == 'en'
                                        ? Colors.white
                                        : AppColors.textPrimaryFor(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Notifications Card
              GlassCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _morningDigestEnabled,
                  activeTrackColor: AppColors.primary,
                  title: Text('সকালের যত্ন রিমাইন্ডার 🔔',
                      style: AppTextStyles.titleMedium(context)),
                  subtitle: Text(
                    'প্রতিদিন সকাল ৭টায় বাগানের কাজের রিমাইন্ডার',
                    style: AppTextStyles.labelSmall(context),
                  ),
                  onChanged: (val) async {
                    setState(() => _morningDigestEnabled = val);
                    await _box.put('morningDigestEnabled', val);
                    if (val) {
                      await notifController.scheduleMorningDigest();
                    } else {
                      await notifController.cancelNotification(999);
                    }
                  },
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _themeChoice(
    BuildContext context,
    String label,
    ThemeMode mode,
    ThemeController controller,
  ) {
    final isSel = controller.themeMode.value == mode;
    return Expanded(
      child: GlassPill(
        selected: isSel,
        onTap: () => controller.setTheme(mode),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isSel ? Colors.white : AppColors.textPrimaryFor(context),
            ),
          ),
        ),
      ),
    );
  }
}
