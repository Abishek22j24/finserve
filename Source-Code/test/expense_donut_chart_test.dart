import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finserve/theme/app_theme.dart';
import 'package:finserve/widgets/expense_donut_chart_card.dart';

void main() {
  testWidgets('ExpenseDonutChartCard displays percentages and currency legend',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: ExpenseDonutChartCard(
            groceryExpenses: 8000,
            diningExpenses: 4000,
          ),
        ),
      ),
    );

    expect(find.text('Total Food'), findsOneWidget);
    expect(find.text('₹12000.00'), findsOneWidget);
    expect(find.text('Grocery Expenses'), findsOneWidget);
    expect(find.text('₹8000.00'), findsOneWidget);
    expect(find.text('66.7%'), findsOneWidget);
    expect(find.text('Dining Expenses'), findsOneWidget);
    expect(find.text('₹4000.00'), findsOneWidget);
    expect(find.text('33.3%'), findsOneWidget);
  });

  testWidgets('ExpenseDonutChartCard handles zero total expenditure safely',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: ExpenseDonutChartCard(
            groceryExpenses: 0,
            diningExpenses: 0,
          ),
        ),
      ),
    );

    expect(find.text('No Expenses'), findsOneWidget);
    expect(find.text('₹0.00'), findsNWidgets(3));
    expect(find.text('0.0%'), findsNWidgets(2));
  });
}
