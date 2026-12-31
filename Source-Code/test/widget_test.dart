import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finserve/app.dart';

void main() {
  testWidgets('Navigation shell renders all 4 tabs and switches destinations', (tester) async {
    await tester.pumpWidget(const FinserveApp());
    await tester.pumpAndSettle();

    expect(find.text('finserve'), findsWidgets);
    expect(
      find.text('Household Food Cost Ratio · Finance Dashboard'),
      findsOneWidget,
    );
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Monthly Snapshot'), findsOneWidget);
    expect(find.text('Monthly Household Income'), findsOneWidget);
    expect(find.text('Total Food Expenditure'), findsOneWidget);
    expect(find.text('Food Cost Ratio'), findsOneWidget);
    expect(find.text('Remaining Income'), findsOneWidget);
    expect(find.text('₹0.00'), findsNWidgets(3));
    expect(find.text('0.0%'), findsOneWidget);

    await tester.tap(find.text('Calculate'));
    await tester.pump();
    expect(find.text('Food Cost Calculator'), findsOneWidget);
    expect(find.text('Monthly Household Income'), findsWidgets);
    expect(find.text('Grocery Expenses'), findsOneWidget);
    expect(find.text('Dining Expenses'), findsOneWidget);
    expect(find.text('₹ '), findsNWidgets(3));
    expect(find.text('Reset'), findsOneWidget);

    final calculateButton = find.widgetWithText(FilledButton, 'Calculate');
    await tester.ensureVisible(calculateButton);
    await tester.tap(calculateButton);
    await tester.pump();
    expect(find.text('Monthly household income is required.'), findsOneWidget);
    expect(find.text('Calculation Result'), findsNothing);

    await tester.tap(find.text('History'));
    await tester.pump();
    expect(find.text('Calculation History'), findsOneWidget);

    await tester.tap(find.text('About'));
    await tester.pump();
    expect(find.text('Project Overview'), findsOneWidget);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly Snapshot'), findsOneWidget);
    expect(find.text('Monthly Household Income'), findsOneWidget);
    expect(find.text('Total Food Expenditure'), findsOneWidget);
    expect(find.text('Food Cost Ratio'), findsOneWidget);
    expect(find.text('Remaining Income'), findsOneWidget);
    expect(find.text('₹0.00'), findsNWidgets(3));
    expect(find.text('0.0%'), findsOneWidget);
  });
}
