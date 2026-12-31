import 'package:flutter_test/flutter_test.dart';

import 'package:household_food_cost_ratio/app.dart';

void main() {
  testWidgets('Home screen renders app title and domain', (tester) async {
    await tester.pumpWidget(const HouseholdFoodCostRatioApp());

    expect(find.text('Household Food Cost Ratio'), findsWidgets);
    expect(find.text('Finance'), findsOneWidget);
  });
}
