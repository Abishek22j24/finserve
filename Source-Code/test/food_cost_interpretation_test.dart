import 'package:flutter_test/flutter_test.dart';

import 'package:finserve/models/food_cost_interpretation.dart';

void main() {
  group('FoodCostInterpretation.fromRatio', () {
    test('returns Lower Food Spending below 20%', () {
      final result = FoodCostInterpretation.fromRatio(19.9);
      expect(result.level, FoodSpendingLevel.lower);
      expect(result.category, 'Lower Food Spending');
    });

    test('returns Moderate Food Spending from 20% to below 35%', () {
      expect(
        FoodCostInterpretation.fromRatio(20.0).category,
        'Moderate Food Spending',
      );
      expect(
        FoodCostInterpretation.fromRatio(34.9).category,
        'Moderate Food Spending',
      );
    });

    test('returns Higher Food Spending from 35% to below 50%', () {
      expect(
        FoodCostInterpretation.fromRatio(35.0).category,
        'Higher Food Spending',
      );
      expect(
        FoodCostInterpretation.fromRatio(49.9).category,
        'Higher Food Spending',
      );
    });

    test('returns Very High Food Spending at 50% and above', () {
      expect(
        FoodCostInterpretation.fromRatio(50.0).category,
        'Very High Food Spending',
      );
      expect(
        FoodCostInterpretation.fromRatio(72.5).category,
        'Very High Food Spending',
      );
    });
  });
}
