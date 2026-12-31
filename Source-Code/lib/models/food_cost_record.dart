import 'food_cost_result.dart';

/// SQLite-compatible model representing a saved household food cost calculation.
class FoodCostRecord {
  const FoodCostRecord({
    this.id,
    required this.monthlyIncome,
    required this.groceryExpenses,
    required this.diningExpenses,
    required this.totalFoodExpenditure,
    required this.foodCostRatio,
    required this.remainingIncome,
    required this.calculatedAt,
  });

  /// Creates a [FoodCostRecord] from a [FoodCostResult].
  factory FoodCostRecord.fromResult(
    FoodCostResult result, {
    int? id,
    DateTime? calculatedAt,
  }) {
    return FoodCostRecord(
      id: id,
      monthlyIncome: result.monthlyIncome,
      groceryExpenses: result.groceryExpenses,
      diningExpenses: result.diningExpenses,
      totalFoodExpenditure: result.totalFoodExpenditure,
      foodCostRatio: result.foodCostRatio,
      remainingIncome: result.remainingIncome,
      calculatedAt: calculatedAt ?? DateTime.now(),
    );
  }

  /// Creates a [FoodCostRecord] from a SQLite row map.
  factory FoodCostRecord.fromMap(Map<String, Object?> map) {
    return FoodCostRecord(
      id: map['id'] as int?,
      monthlyIncome: (map['monthly_income'] as num).toDouble(),
      groceryExpenses: (map['grocery_expenses'] as num).toDouble(),
      diningExpenses: (map['dining_expenses'] as num).toDouble(),
      totalFoodExpenditure: (map['total_food_expenditure'] as num).toDouble(),
      foodCostRatio: (map['food_cost_ratio'] as num).toDouble(),
      remainingIncome: (map['remaining_income'] as num).toDouble(),
      calculatedAt: DateTime.parse(map['calculated_at'] as String),
    );
  }

  final int? id;
  final double monthlyIncome;
  final double groceryExpenses;
  final double diningExpenses;
  final double totalFoodExpenditure;
  final double foodCostRatio;
  final double remainingIncome;
  final DateTime calculatedAt;

  /// Converts this record to a SQLite-compatible map.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'monthly_income': monthlyIncome,
      'grocery_expenses': groceryExpenses,
      'dining_expenses': diningExpenses,
      'total_food_expenditure': totalFoodExpenditure,
      'food_cost_ratio': foodCostRatio,
      'remaining_income': remainingIncome,
      'calculated_at': calculatedAt.toIso8601String(),
    };
  }

  FoodCostRecord copyWith({
    int? id,
    double? monthlyIncome,
    double? groceryExpenses,
    double? diningExpenses,
    double? totalFoodExpenditure,
    double? foodCostRatio,
    double? remainingIncome,
    DateTime? calculatedAt,
  }) {
    return FoodCostRecord(
      id: id ?? this.id,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      groceryExpenses: groceryExpenses ?? this.groceryExpenses,
      diningExpenses: diningExpenses ?? this.diningExpenses,
      totalFoodExpenditure: totalFoodExpenditure ?? this.totalFoodExpenditure,
      foodCostRatio: foodCostRatio ?? this.foodCostRatio,
      remainingIncome: remainingIncome ?? this.remainingIncome,
      calculatedAt: calculatedAt ?? this.calculatedAt,
    );
  }
}
