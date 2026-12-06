import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/glass_container.dart';
import '../compost/views/compost_view.dart';
import 'tabs/companion_guide_tab.dart';
import 'tabs/organic_recipes_tab.dart';
import 'tabs/plant_encyclopedia_tab.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('তথ্য ভাণ্ডার 📚',
                        style: AppTextStyles.displayMedium(context)),
                    Text(
                      'দেশি গাছ, জৈব রেসিপি, সাথী রোপণ ও কম্পোস্ট গাইড',
                      style: AppTextStyles.labelSmall(context),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassCard(
                  padding: const EdgeInsets.all(4),
                  borderRadius: 22,
                  child: TabBar(
                    isScrollable: false,
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                    tabs: const [
                      Tab(text: 'গাছপালা'),
                      Tab(text: 'জৈব রেসিপি'),
                      Tab(text: 'সাথী রোপণ'),
                      Tab(text: 'কম্পোস্ট'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Expanded(
                child: TabBarView(
                  children: [
                    PlantEncyclopediaTab(),
                    OrganicRecipesTab(),
                    CompanionGuideTab(),
                    CompostView(embedded: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
