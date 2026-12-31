import 'package:flutter_test/flutter_test.dart';

import 'package:finserve/services/food_cost_calculator_service.dart';

void main() {
  const service = FoodCostCalculatorService();

  group('FoodCostCalculatorService', () {
    test('calculates total food expenditure, ratio, and remaining income', () {
      final result = service.calculate(
        monthlyIncome: 50000,
        groceryExpenses: 8000,
        diningExpenses: 4000,
      );

      expect(result.monthlyIncome, 50000);
      expect(result.groceryExpenses, 8000);
      expect(result.diningExpenses, 4000);
      expect(result.totalFoodExpenditure, 12000);
      expect(result.foodCostRatio, closeTo(24.0, 0.001));
      expect(result.remainingIncome, 38000);
    });

    test('supports decimal inputs accurately', () {
      final result = service.calculate(
        monthlyIncome: 75500.50,
        groceryExpenses: 12345.25,
        diningExpenses: 4567.75,
      );

      expect(result.totalFoodExpenditure, closeTo(16913.0, 0.001));
      expect(result.foodCostRatio, closeTo(22.40117, 0.001));
      expect(result.remainingIncome, closeTo(58587.50, 0.001));
    });

    test('handles zero income safely without NaN or Infinity', () {
      final result = service.calculate(
        monthlyIncome: 0,
        groceryExpenses: 1500,
        diningExpenses: 500,
      );

      expect(result.totalFoodExpenditure, 2000);
      expect(result.foodCostRatio, 0.0);
      expect(result.foodCostRatio.isFinite, isTrue);
      expect(result.remainingIncome, -2000);
    });

    test('handles zero food expenses', () {
      final result = service.calculate(
        monthlyIncome: 40000,
        groceryExpenses: 0,
        diningExpenses: 0,
      );

      expect(result.totalFoodExpenditure, 0);
      expect(result.foodCostRatio, 0);
      expect(result.remainingIncome, 40000);
    });
  });
}
