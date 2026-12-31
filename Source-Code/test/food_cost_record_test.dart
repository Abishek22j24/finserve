import 'package:flutter_test/flutter_test.dart';

import 'package:finserve/models/food_cost_record.dart';
import 'package:finserve/models/food_cost_result.dart';

void main() {
  group('FoodCostRecord', () {
    final timestamp = DateTime(2026, 12, 31, 12, 50);

    test('converts to and from a SQLite map', () {
      final record = FoodCostRecord(
        id: 7,
        monthlyIncome: 60000,
        groceryExpenses: 9000,
        diningExpenses: 3000,
        totalFoodExpenditure: 12000,
        foodCostRatio: 20.0,
        remainingIncome: 48000,
        calculatedAt: timestamp,
      );

      final map = record.toMap();
      expect(map['id'], 7);
      expect(map['monthly_income'], 60000.0);
      expect(map['grocery_expenses'], 9000.0);
      expect(map['dining_expenses'], 3000.0);
      expect(map['total_food_expenditure'], 12000.0);
      expect(map['food_cost_ratio'], 20.0);
      expect(map['remaining_income'], 48000.0);
      expect(map['calculated_at'], timestamp.toIso8601String());

      final restored = FoodCostRecord.fromMap(map);
      expect(restored.id, 7);
      expect(restored.monthlyIncome, 60000.0);
      expect(restored.groceryExpenses, 9000.0);
      expect(restored.diningExpenses, 3000.0);
      expect(restored.totalFoodExpenditure, 12000.0);
      expect(restored.foodCostRatio, 20.0);
      expect(restored.remainingIncome, 48000.0);
      expect(restored.calculatedAt, timestamp);
    });

    test('omits null id in toMap and handles int numeric values in fromMap', () {
      const result = FoodCostResult(
        monthlyIncome: 50000,
        groceryExpenses: 8000,
        diningExpenses: 4000,
        totalFoodExpenditure: 12000,
        foodCostRatio: 24,
        remainingIncome: 38000,
      );

      final record = FoodCostRecord.fromResult(result, calculatedAt: timestamp);
      final map = record.toMap();
      expect(map.containsKey('id'), isFalse);

      final restored = FoodCostRecord.fromMap({
        'id': 1,
        'monthly_income': 50000,
        'grocery_expenses': 8000,
        'dining_expenses': 4000,
        'total_food_expenditure': 12000,
        'food_cost_ratio': 24,
        'remaining_income': 38000,
        'calculated_at': timestamp.toIso8601String(),
      });

      expect(restored.id, 1);
      expect(restored.monthlyIncome, 50000.0);
      expect(restored.foodCostRatio, 24.0);
    });
  });
}
