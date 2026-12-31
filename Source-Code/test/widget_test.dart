import 'package:flutter_test/flutter_test.dart';

import 'package:finserve/app.dart';

void main() {
  testWidgets('Navigation shell renders all 4 tabs and switches destinations', (tester) async {
    await tester.pumpWidget(const FinserveApp());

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

    await tester.tap(find.text('Calculate'));
    await tester.pump();
    expect(find.text('Food Cost Calculator'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pump();
    expect(find.text('Calculation History'), findsOneWidget);

    await tester.tap(find.text('About'));
    await tester.pump();
    expect(find.text('Formula'), findsOneWidget);

    await tester.tap(find.text('Dashboard'));
    await tester.pump();
    expect(find.text('Monthly Snapshot'), findsOneWidget);
  });
}
