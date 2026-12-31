import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finserve/app.dart';

void main() {
  testWidgets('Calculate flow validates, computes, and displays real results',
      (tester) async {
    await tester.pumpWidget(const FinserveApp());

    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(3));

    await tester.enterText(fields.at(0), '50000');
    await tester.enterText(fields.at(1), '8000');
    await tester.enterText(fields.at(2), '4000');

    final calculateButton = find.widgetWithText(FilledButton, 'Calculate');
    await tester.ensureVisible(calculateButton);
    await tester.tap(calculateButton);
    await tester.pumpAndSettle();

    expect(find.text('Calculation Result'), findsOneWidget);
    expect(find.text('24.0%'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('₹12000.00'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pump();

    expect(find.text('₹12000.00'), findsOneWidget);
    expect(find.text('₹38000.00'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Back to Calculator'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pump();

    expect(find.text('₹50000.00'), findsOneWidget);
    expect(find.text('₹8000.00'), findsOneWidget);
    expect(find.text('₹4000.00'), findsOneWidget);

    await tester.tap(find.text('Back to Calculator'));
    await tester.pumpAndSettle();

    expect(find.text('Food Cost Calculator'), findsOneWidget);
  });

  testWidgets('Reset button clears fields and removes validation messages',
      (tester) async {
    await tester.pumpWidget(const FinserveApp());

    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), '3500');
    await tester.enterText(fields.at(2), '1200');

    final calculateButton = find.widgetWithText(FilledButton, 'Calculate');
    await tester.ensureVisible(calculateButton);
    await tester.tap(calculateButton);
    await tester.pump();

    expect(find.text('Monthly household income is required.'), findsOneWidget);

    final resetButton = find.widgetWithText(OutlinedButton, 'Reset');
    await tester.ensureVisible(resetButton);
    await tester.tap(resetButton);
    await tester.pump();

    expect(find.text('Monthly household income is required.'), findsNothing);
    expect(find.text('3500'), findsNothing);
    expect(find.text('1200'), findsNothing);
  });
}
