import 'package:flutter_test/flutter_test.dart';

import 'package:finserve/utils/input_validators.dart';

void main() {
  group('InputValidators.validateMonthlyIncome', () {
    test('rejects empty income', () {
      expect(InputValidators.validateMonthlyIncome(''), isNotNull);
      expect(InputValidators.validateMonthlyIncome('   '), isNotNull);
      expect(InputValidators.validateMonthlyIncome(null), isNotNull);
    });

    test('rejects non-numeric income', () {
      expect(InputValidators.validateMonthlyIncome('abc'), isNotNull);
      expect(InputValidators.validateMonthlyIncome('12.34.56'), isNotNull);
    });

    test('rejects zero or negative income', () {
      expect(InputValidators.validateMonthlyIncome('0'), isNotNull);
      expect(InputValidators.validateMonthlyIncome('-100'), isNotNull);
    });

    test('accepts positive numeric income', () {
      expect(InputValidators.validateMonthlyIncome('50000'), isNull);
      expect(InputValidators.validateMonthlyIncome('75000.50'), isNull);
    });
  });

  group('InputValidators.validateExpense', () {
    test('allows empty expense (defaults to 0)', () {
      expect(InputValidators.validateExpense(''), isNull);
      expect(InputValidators.validateExpense(null), isNull);
    });

    test('rejects non-numeric expense', () {
      expect(InputValidators.validateExpense('xyz'), isNotNull);
    });

    test('rejects negative expense', () {
      expect(
        InputValidators.validateExpense('-50', fieldName: 'Grocery expenses'),
        'Grocery expenses cannot be negative.',
      );
    });

    test('accepts zero or positive expense', () {
      expect(InputValidators.validateExpense('0'), isNull);
      expect(InputValidators.validateExpense('1250.75'), isNull);
    });
  });
}
