import 'package:flutter_test/flutter_test.dart';

import 'package:finserve/app.dart';

void main() {
  testWidgets('Home screen renders finserve app title and domain', (tester) async {
    await tester.pumpWidget(const FinserveApp());

    expect(find.text('finserve'), findsOneWidget);
    expect(find.text('Household Food Cost Ratio'), findsOneWidget);
    expect(find.text('Finance'), findsOneWidget);
  });
}
