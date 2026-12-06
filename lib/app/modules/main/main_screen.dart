import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/ai_floating_button.dart';
import '../../widgets/botanical_background.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../garden/garden_screen.dart';
import '../home/controllers/home_controller.dart';
import '../home/home_screen.dart';
import '../library/library_screen.dart';
import '../profile/views/profile_view.dart';
import '../routine/views/routine_view.dart';

class MainScreen extends GetView<HomeController> {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BotanicalGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: Stack(
          children: [
            Obx(
              () => IndexedStack(
                index: controller.currentIndex.value,
                children: [
                  const HomeScreen(),
                  Obx(() => controller.activatedTabs.contains(1)
                      ? const GardenScreen()
                      : const SizedBox.shrink()),
                  Obx(() => controller.activatedTabs.contains(2)
                      ? const RoutineView()
                      : const SizedBox.shrink()),
                  Obx(() => controller.activatedTabs.contains(3)
                      ? const LibraryScreen()
                      : const SizedBox.shrink()),
                  Obx(() => controller.activatedTabs.contains(4)
                      ? const ProfileView(embedded: true)
                      : const SizedBox.shrink()),
                ],
              ),
            ),

            // Show floating Leaf AI button cleanly only on tabs without a competing FAB
            Obx(() {
              final idx = controller.currentIndex.value;
              final showAiFab = idx == 0 || idx == 3;
              return AnimatedPositioned(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                bottom: showAiFab
                    ? MediaQuery.of(context).padding.bottom + 94
                    : -80,
                right: 18,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 220),
                  opacity: showAiFab ? 1.0 : 0.0,
                  child: const AiFloatingButton(),
                ),
              );
            }),
          ],
        ),
        bottomNavigationBar: Obx(
          () => CustomBottomNav(
            currentIndex: controller.currentIndex.value,
            onTap: controller.changePage,
          ),
        ),
      ),
    );
  }
}
