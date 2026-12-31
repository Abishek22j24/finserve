import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finserve/models/food_cost_record.dart';
import 'package:finserve/screens/dashboard_screen.dart';
import 'package:finserve/theme/app_theme.dart';

void main() {
  testWidgets('DashboardScreen displays zero values and empty state when no record exists',
      (tester) async {
    var calculateTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: DashboardScreen(
            onStartCalculate: () => calculateTapped = true,
            onLoadLatest: () async => null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Monthly Household Income'), findsOneWidget);
    expect(find.text('Total Food Expenditure'), findsOneWidget);
    expect(find.text('Food Cost Ratio'), findsOneWidget);
    expect(find.text('Remaining Income'), findsOneWidget);
    expect(find.text('₹0.00'), findsNWidgets(3));
    expect(find.text('0.0%'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Calculate Food Cost'),
      200,
      scrollable: find.byType(Scrollable),
    );
    await tester.ensureVisible(find.text('Calculate Food Cost'));
    await tester.pumpAndSettle();
    expect(find.text('No Saved Calculations Yet'), findsOneWidget);
    await tester.tap(find.text('Calculate Food Cost'));
    expect(calculateTapped, isTrue);
  });

  testWidgets('DashboardScreen displays latest saved calculation values',
      (tester) async {
    final latest = FoodCostRecord(
      id: 3,
      monthlyIncome: 80000,
      groceryExpenses: 12000,
      diningExpenses: 4000,
      totalFoodExpenditure: 16000,
      foodCostRatio: 20.0,
      remainingIncome: 64000,
      calculatedAt: DateTime(2026, 12, 31, 13, 5),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: DashboardScreen(
            onStartCalculate: () {},
            onLoadLatest: () async => latest,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Latest saved household food spending'), findsOneWidget);
    expect(find.text('₹80000.00'), findsOneWidget);
    expect(find.text('₹16000.00'), findsOneWidget);
    expect(find.text('20.0%'), findsOneWidget);
    expect(find.text('₹64000.00'), findsOneWidget);
    expect(find.text('No Saved Calculations Yet'), findsNothing);
  });
}
