/// Reusable form validators for financial input fields.
abstract final class InputValidators {
  static String? validateMonthlyIncome(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Monthly household income is required.';
    }

    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid numeric income amount.';
    }

    if (parsed <= 0) {
      return 'Monthly income must be greater than zero.';
    }

    return null;
  }

  static String? validateExpense(
    String? value, {
    String fieldName = 'Expense',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }

    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid numeric amount.';
    }

    if (parsed < 0) {
      return '$fieldName cannot be negative.';
    }

    return null;
  }

  static double parseAmount(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 0.0;
    return double.tryParse(trimmed) ?? 0.0;
  }
}
