import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plantcare_pro/app/data/models/plant_model.dart';
import 'package:plantcare_pro/app/data/services/plant_advisor_service.dart';
import 'package:plantcare_pro/app/theme/app_theme.dart';
import 'package:plantcare_pro/app/utils/bangla_numbers.dart';
import 'package:plantcare_pro/app/utils/date_helpers.dart';
import 'package:plantcare_pro/app/widgets/botanical_background.dart';
import 'package:plantcare_pro/app/widgets/glass_container.dart';

void main() {
  group('Core Utilities & Plant Advisor', () {
    test('BanglaNumbers converts digits properly', () {
      expect(BanglaNumbers.toBangla('2026'), '২০২৬');
      expect(BanglaNumbers.toBangla('85%'), '৮৫%');
    });

    test('DateHelpers formats Bengali date and weekday', () {
      final date = DateTime(2026, 12, 6); // Sunday
      expect(DateHelpers.banglaDate(date), '৬ ডিসেম্বর ২০২৬');
      expect(DateHelpers.getBanglaDay(date), 'রবি');
    });

    test('PlantAdvisorService returns weather-aware advice', () {
      final advisor = PlantAdvisorService();
      expect(
        advisor.getWateringAdvice(temp: 28, humidity: 80, rainProbability: 75),
        contains('দরকার নেই'),
      );
      expect(
        advisor.getRecommendedPlantsToPlant(
          country: 'BD',
          month: 12,
          temp: 22,
          humidity: 60,
        ),
        contains('টমেটো'),
      );
    });

    test('PlantModel copyWith preserves ID and updates fields', () {
      final plant = PlantModel(
        id: 'plant-1',
        name: 'Tulsi',
        nameBn: 'তুলসী',
        nickname: 'Tulsi',
        nicknameBn: 'তুলসী',
        category: 'ভেষজ',
        location: 'বারান্দা',
        datePlanted: DateTime(2026, 1, 1),
        waterFrequency: 'প্রতিদিন',
        sunlightNeed: 'পূর্ণ রোদ',
        healthScore: 80,
      );
      final updated = plant.copyWith(healthScore: 95, location: 'ছাদ');
      expect(updated.id, 'plant-1');
      expect(updated.healthScore, 95);
      expect(updated.location, 'ছাদ');
      expect(updated.healthStatus, 'সুস্থ');
    });
  });

  group('Botanical Glass UI Widgets', () {
    testWidgets('BotanicalGlassBackground and GlassCard render in light & dark',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const BotanicalGlassBackground(
            leafCount: 8,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                child: GlassCard(
                  child: Text('গাছের যত্ন'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('গাছের যত্ন'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const BotanicalGlassBackground(
            leafCount: 8,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                child: GlassCard(
                  child: Text('রাতের বাগান'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('রাতের বাগান'), findsOneWidget);
    });
  });
}
