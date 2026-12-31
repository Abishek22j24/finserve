/// Structured result of a monthly household food cost ratio calculation.
class FoodCostResult {
  const FoodCostResult({
    required this.monthlyIncome,
    required this.groceryExpenses,
    required this.diningExpenses,
    required this.totalFoodExpenditure,
    required this.foodCostRatio,
    required this.remainingIncome,
  });

  final double monthlyIncome;
  final double groceryExpenses;
  final double diningExpenses;
  final double totalFoodExpenditure;
  final double foodCostRatio;
  final double remainingIncome;
}
