import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../../routes/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/hive_boxes.dart';
import '../../../widgets/botanical_background.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _startNavigation();
  }

  Future<void> _startNavigation() async {
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    final box = Hive.box(HiveBoxes.settings);
    final bool onboardingDone = box.get('onboardingDone', defaultValue: false);

    if (onboardingDone) {
      Get.offAllNamed(AppRoutes.main);
    } else {
      Get.offAllNamed(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BotanicalGlassBackground(
        leafCount: 16,
        intense: true,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(36),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 38, vertical: 44),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(36),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.glassFillTop(isDark),
                        AppColors.glassFillBottom(isDark),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: AppColors.glassBorder(isDark),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.16),
                        blurRadius: 36,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.leafGlowGradient,
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppColors.leafSprout.withValues(alpha: 0.45),
                              blurRadius: 26,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text('🌿', style: TextStyle(fontSize: 52)),
                        ),
                      )
                          .animate()
                          .scale(
                            begin: const Offset(0.5, 0.5),
                            end: const Offset(1, 1),
                            duration: 650.ms,
                            curve: Curves.elasticOut,
                          )
                          .fadeIn(),
                      const SizedBox(height: 24),
                      Text(
                        'গাছের যত্ন',
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimaryFor(context),
                            ),
                      ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.15),
                      const SizedBox(height: 6),
                      Text(
                        'PlantCare Pro',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.primaryFor(context),
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                      ).animate().fadeIn(delay: 450.ms),
                      const SizedBox(height: 18),
                      Text(
                        'প্রকৃতির সাথে জীবন্ত যত্নের পরিবেশ 🌱',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondaryFor(context),
                            ),
                      ).animate().fadeIn(delay: 650.ms),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
