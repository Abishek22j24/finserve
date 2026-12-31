import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finserve/models/food_cost_record.dart';
import 'package:finserve/screens/history_screen.dart';
import 'package:finserve/theme/app_theme.dart';

void main() {
  testWidgets('HistoryScreen displays empty state when no records exist',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryScreen(
            onLoadCalculations: () async => const [],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No Saved Records'), findsOneWidget);
  });

  testWidgets('HistoryScreen displays saved records and opens details on tap',
      (tester) async {
    final records = [
      FoodCostRecord(
        id: 2,
        monthlyIncome: 60000,
        groceryExpenses: 9000,
        diningExpenses: 3000,
        totalFoodExpenditure: 12000,
        foodCostRatio: 20.0,
        remainingIncome: 48000,
        calculatedAt: DateTime(2026, 12, 31, 13, 0),
      ),
      FoodCostRecord(
        id: 1,
        monthlyIncome: 40000,
        groceryExpenses: 10000,
        diningExpenses: 5000,
        totalFoodExpenditure: 15000,
        foodCostRatio: 37.5,
        remainingIncome: 25000,
        calculatedAt: DateTime(2026, 12, 30, 10, 15),
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryScreen(
            onLoadCalculations: () async => records,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('31 Dec 2026 · 1:00 PM'), findsOneWidget);
    expect(find.text('20.0%'), findsOneWidget);
    expect(find.text('₹60000.00'), findsOneWidget);
    expect(find.text('₹12000.00'), findsOneWidget);

    expect(find.text('30 Dec 2026 · 10:15 AM'), findsOneWidget);
    expect(find.text('37.5%'), findsOneWidget);

    await tester.tap(find.text('20.0%'));
    await tester.pumpAndSettle();

    expect(find.text('Calculation Result'), findsOneWidget);
    expect(find.text('Moderate Food Spending'), findsNWidgets(2));
  });

  testWidgets('HistoryScreen confirms before deleting individual record',
      (tester) async {
    final store = [
      FoodCostRecord(
        id: 2,
        monthlyIncome: 60000,
        groceryExpenses: 9000,
        diningExpenses: 3000,
        totalFoodExpenditure: 12000,
        foodCostRatio: 20.0,
        remainingIncome: 48000,
        calculatedAt: DateTime(2026, 12, 31, 13, 0),
      ),
      FoodCostRecord(
        id: 1,
        monthlyIncome: 40000,
        groceryExpenses: 10000,
        diningExpenses: 5000,
        totalFoodExpenditure: 15000,
        foodCostRatio: 37.5,
        remainingIncome: 25000,
        calculatedAt: DateTime(2026, 12, 30, 10, 15),
      ),
    ];
    var dashboardNotified = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryScreen(
            onLoadCalculations: () async => List.of(store),
            onDeleteCalculation: (id) async {
              store.removeWhere((r) => r.id == id);
              return 1;
            },
            onHistoryChanged: () => dashboardNotified = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Cancel deletion first: both records remain
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    expect(find.text('Delete Calculation?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.length, 2);
    expect(dashboardNotified, isFalse);

    // Confirm deletion: first record removed and dashboard notified
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(store.length, 1);
    expect(dashboardNotified, isTrue);
    expect(find.text('Calculation deleted.'), findsOneWidget);
    expect(find.text('20.0%'), findsNothing);
    expect(find.text('37.5%'), findsOneWidget);
  });

  testWidgets('HistoryScreen Clear All removes all records after confirmation',
      (tester) async {
    final store = [
      FoodCostRecord(
        id: 1,
        monthlyIncome: 50000,
        groceryExpenses: 8000,
        diningExpenses: 4000,
        totalFoodExpenditure: 12000,
        foodCostRatio: 24.0,
        remainingIncome: 38000,
        calculatedAt: DateTime(2026, 12, 31, 13, 0),
      ),
    ];
    var dashboardNotified = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryScreen(
            onLoadCalculations: () async => List.of(store),
            onClearAll: () async {
              final count = store.length;
              store.clear();
              return count;
            },
            onHistoryChanged: () => dashboardNotified = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clear All'));
    await tester.pumpAndSettle();
    expect(find.text('Clear All History?'), findsOneWidget);

    await tester.tap(find.text('Clear All').last);
    await tester.pumpAndSettle();

    expect(store, isEmpty);
    expect(dashboardNotified, isTrue);
    expect(find.text('All calculation history cleared.'), findsOneWidget);
    expect(find.text('No Saved Records'), findsOneWidget);
  });
}
