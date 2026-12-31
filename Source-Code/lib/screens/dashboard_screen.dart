import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/financial_summary_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_heading.dart';

/// Dashboard screen showing the finance header and responsive summary cards.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onStartCalculate,
    this.monthlyIncome = 0,
    this.totalFoodExpenditure = 0,
    this.foodCostRatio = 0,
    this.remainingIncome = 0,
  });

  final VoidCallback onStartCalculate;
  final double monthlyIncome;
  final double totalFoodExpenditure;
  final double foodCostRatio;
  final double remainingIncome;

  String _formatCurrency(double amount) => '\$${amount.toStringAsFixed(2)}';

  String _formatPercent(double ratio) => '${ratio.toStringAsFixed(1)}%';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final summaryCards = [
      FinancialSummaryCard(
        title: 'Monthly Household Income',
        value: _formatCurrency(monthlyIncome),
        subtitle: 'Total monthly budget',
        icon: Icons.account_balance_outlined,
        accentColor: colors.primary,
      ),
      FinancialSummaryCard(
        title: 'Total Food Expenditure',
        value: _formatCurrency(totalFoodExpenditure),
        subtitle: 'Groceries & dining',
        icon: Icons.restaurant_outlined,
        accentColor: colors.secondary,
      ),
      FinancialSummaryCard(
        title: 'Food Cost Ratio',
        value: _formatPercent(foodCostRatio),
        subtitle: 'Share of income spent on food',
        icon: Icons.pie_chart_outline,
        accentColor: colors.tertiary,
      ),
      FinancialSummaryCard(
        title: 'Remaining Income',
        value: _formatCurrency(remainingIncome),
        subtitle: 'Available after food costs',
        icon: Icons.savings_outlined,
        accentColor: colors.secondary,
      ),
    ];

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        const DashboardHeader(),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeading(
          title: 'Monthly Snapshot',
          subtitle: 'Overview of your household food spending',
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final isTwoColumn = constraints.maxWidth >= 560;

            if (!isTwoColumn) {
              return Column(
                children: [
                  for (var i = 0; i < summaryCards.length; i++) ...[
                    summaryCards[i],
                    if (i < summaryCards.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
                ],
              );
            }

            return Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: summaryCards[0]),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: summaryCards[1]),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: summaryCards[2]),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: summaryCards[3]),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Calculate Food Ratio',
          icon: Icons.calculate_outlined,
          onPressed: onStartCalculate,
        ),
      ],
    );
  }
}
