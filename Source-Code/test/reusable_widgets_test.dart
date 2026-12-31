import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finserve/theme/app_theme.dart';
import 'package:finserve/widgets/app_text_field.dart';
import 'package:finserve/widgets/confirmation_dialog.dart';
import 'package:finserve/widgets/empty_state_widget.dart';
import 'package:finserve/widgets/financial_summary_card.dart';
import 'package:finserve/widgets/primary_button.dart';
import 'package:finserve/widgets/secondary_button.dart';
import 'package:finserve/widgets/section_heading.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('Reusable UI components render and respond to taps', (
    tester,
  ) async {
    var primaryTapped = false;
    var secondaryTapped = false;
    var emptyActionTapped = false;

    await tester.pumpWidget(
      _wrap(
        Column(
          children: [
            const SectionHeading(
              title: 'Monthly Overview',
              subtitle: 'Food budget summary',
            ),
            FinancialSummaryCard(
              title: 'Food Cost Ratio',
              value: '24.5%',
              subtitle: 'Within target',
              badgeText: 'Healthy',
              icon: Icons.pie_chart_outline,
            ),
            const AppTextField(
              label: 'Monthly Income',
              hint: '5000',
              prefixText: r'$ ',
            ),
            PrimaryButton(
              label: 'Calculate',
              onPressed: () => primaryTapped = true,
            ),
            SecondaryButton(
              label: 'Reset',
              onPressed: () => secondaryTapped = true,
            ),
            EmptyStateWidget(
              icon: Icons.receipt_long_outlined,
              title: 'No expenses yet',
              message: 'Add your groceries and dining expenses to begin.',
              actionLabel: 'Add Expense',
              onAction: () => emptyActionTapped = true,
            ),
          ],
        ),
      ),
    );

    expect(find.text('Monthly Overview'), findsOneWidget);
    expect(find.text('24.5%'), findsOneWidget);
    expect(find.text('Healthy'), findsOneWidget);
    expect(find.text('Monthly Income'), findsOneWidget);

    await tester.tap(find.text('Calculate'));
    await tester.tap(find.text('Reset'));
    await tester.tap(find.text('Add Expense'));
    expect(primaryTapped, isTrue);
    expect(secondaryTapped, isTrue);
    expect(emptyActionTapped, isTrue);
  });

  testWidgets(
    'Section heading moves trailing actions below on narrow screens',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 280,
            child: SectionHeading(
              title: 'Calculation History',
              subtitle: 'Saved monthly records',
              trailing: IconButton(
                tooltip: 'Refresh history',
                onPressed: () {},
                icon: const Icon(Icons.refresh_outlined),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Calculation History'), findsOneWidget);
      expect(find.byTooltip('Refresh history'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byTooltip('Refresh history')).dy,
        greaterThan(
          tester.getBottomLeft(find.text('Saved monthly records')).dy,
        ),
      );
    },
  );

  testWidgets('ConfirmationDialog returns true on confirm', (tester) async {
    bool? dialogResult;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: PrimaryButton(
              label: 'Open Dialog',
              onPressed: () async {
                dialogResult = await ConfirmationDialog.show(
                  context,
                  title: 'Clear Data?',
                  message: 'This removes saved entries.',
                  confirmLabel: 'Clear',
                  isDestructive: true,
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Clear Data?'), findsOneWidget);
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    expect(dialogResult, isTrue);
  });
}
