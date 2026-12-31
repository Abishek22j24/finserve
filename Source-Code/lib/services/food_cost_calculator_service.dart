import '../models/food_cost_result.dart';

/// Pure Dart service for calculating household food expenditure and cost ratio.
class FoodCostCalculatorService {
  const FoodCostCalculatorService();

  /// Calculates total food expenditure, food cost ratio (%), and remaining income.
  ///
  /// Returns a `0.0` ratio when [monthlyIncome] is zero or less to avoid division by zero.
  FoodCostResult calculate({
    required double monthlyIncome,
    required double groceryExpenses,
    required double diningExpenses,
  }) {
    final totalFoodExpenditure = groceryExpenses + diningExpenses;
    final foodCostRatio = monthlyIncome <= 0
        ? 0.0
        : (totalFoodExpenditure / monthlyIncome) * 100;
    final remainingIncome = monthlyIncome - totalFoodExpenditure;

    return FoodCostResult(
      monthlyIncome: monthlyIncome,
      groceryExpenses: groceryExpenses,
      diningExpenses: diningExpenses,
      totalFoodExpenditure: totalFoodExpenditure,
      foodCostRatio: foodCostRatio,
      remainingIncome: remainingIncome,
    );
  }
}
