/// Illustrative food cost spending tier.
enum FoodSpendingLevel {
  lower,
  moderate,
  higher,
  veryHigh,
}

/// Neutral, illustrative interpretation of a household's food cost ratio.
class FoodCostInterpretation {
  const FoodCostInterpretation._({
    required this.level,
    required this.category,
    required this.explanation,
  });

  final FoodSpendingLevel level;
  final String category;
  final String explanation;

  static const String disclaimer =
      'Illustrative spending indicator only — not a universal financial recommendation.';

  /// Maps a [ratio] percentage to its illustrative spending category.
  factory FoodCostInterpretation.fromRatio(double ratio) {
    if (ratio < 20) {
      return const FoodCostInterpretation._(
        level: FoodSpendingLevel.lower,
        category: 'Lower Food Spending',
        explanation:
            'Food expenses represent a smaller share of monthly household income.',
      );
    }
    if (ratio < 35) {
      return const FoodCostInterpretation._(
        level: FoodSpendingLevel.moderate,
        category: 'Moderate Food Spending',
        explanation:
            'Food expenses represent a moderate share of monthly household income.',
      );
    }
    if (ratio < 50) {
      return const FoodCostInterpretation._(
        level: FoodSpendingLevel.higher,
        category: 'Higher Food Spending',
        explanation:
            'Food expenses represent a substantial share of monthly household income.',
      );
    }
    return const FoodCostInterpretation._(
      level: FoodSpendingLevel.veryHigh,
      category: 'Very High Food Spending',
      explanation:
          'Food expenses account for half or more of monthly household income.',
    );
  }
}
