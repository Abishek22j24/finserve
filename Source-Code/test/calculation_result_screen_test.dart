import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finserve/screens/calculation_result_screen.dart';
import 'package:finserve/theme/app_theme.dart';

void main() {
  testWidgets('CalculationResultScreen displays all metrics and handles return',
      (tester) async {
    var returned = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: CalculationResultScreen(
          monthlyIncome: 50000,
          groceryExpenses: 8000,
          diningExpenses: 4000,
          totalFoodExpenditure: 12000,
          foodCostRatio: 24.0,
          remainingIncome: 38000,
          onBackToCalculate: () => returned = true,
        ),
      ),
    );

    expect(find.text('Calculation Result'), findsOneWidget);
    expect(find.text('Food Cost Ratio'), findsOneWidget);
    expect(find.text('24.0%'), findsOneWidget);
    expect(find.text('Moderate Food Spending'), findsNWidgets(2));
    expect(
      find.text(
        'Illustrative spending indicator only — not a universal financial recommendation.',
      ),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Total Food Expenditure'),
      200,
      scrollable: find.byType(Scrollable),
    );
    await tester.pump();

    expect(find.text('Total Food Expenditure'), findsOneWidget);
    expect(find.text('₹12000.00'), findsOneWidget);

    expect(find.text('Remaining Income'), findsOneWidget);
    expect(find.text('₹38000.00'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Back to Calculator'),
      200,
      scrollable: find.byType(Scrollable),
    );
    await tester.pump();

    expect(find.text('Monthly Income'), findsOneWidget);
    expect(find.text('₹50000.00'), findsOneWidget);

    expect(find.text('Grocery Expenses'), findsOneWidget);
    expect(find.text('₹8000.00'), findsOneWidget);

    expect(find.text('Dining Expenses'), findsOneWidget);
    expect(find.text('₹4000.00'), findsOneWidget);

    await tester.tap(find.text('Back to Calculator'));
    expect(returned, isTrue);
  });
}
