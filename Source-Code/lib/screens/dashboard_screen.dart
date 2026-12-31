import 'package:material_ui/material_ui.dart';

import '../models/food_cost_record.dart';
import '../services/database_service.dart';
import '../theme/app_spacing.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/financial_summary_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_heading.dart';

/// Dashboard screen displaying the latest saved household food cost summary.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onStartCalculate,
    this.refreshTrigger = 0,
    this.onLoadLatest,
  });

  final VoidCallback onStartCalculate;
  final int refreshTrigger;
  final Future<FoodCostRecord?> Function()? onLoadLatest;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  FoodCostRecord? _latestRecord;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLatest();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      _loadLatest();
    }
  }

  Future<void> _loadLatest() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final loader =
        widget.onLoadLatest ?? DatabaseService.instance.getLatestCalculation;

    try {
      final record = await loader();
      if (!mounted) return;
      setState(() {
        _latestRecord = record;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load the latest saved calculation.';
        _isLoading = false;
      });
    }
  }

  String _formatInr(double amount) => '₹${amount.toStringAsFixed(2)}';

  String _formatPercent(double ratio) => '${ratio.toStringAsFixed(1)}%';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final record = _latestRecord;

    final monthlyIncome = record?.monthlyIncome ?? 0;
    final totalFoodExpenditure = record?.totalFoodExpenditure ?? 0;
    final foodCostRatio = record?.foodCostRatio ?? 0;
    final remainingIncome = record?.remainingIncome ?? 0;

    final summaryCards = [
      FinancialSummaryCard(
        title: 'Monthly Household Income',
        value: _formatInr(monthlyIncome),
        subtitle: 'Total monthly budget',
        icon: Icons.account_balance_outlined,
        accentColor: colors.primary,
      ),
      FinancialSummaryCard(
        title: 'Total Food Expenditure',
        value: _formatInr(totalFoodExpenditure),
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
        value: _formatInr(remainingIncome),
        subtitle: 'Available after food costs',
        icon: Icons.savings_outlined,
        accentColor: remainingIncome >= 0 ? colors.secondary : colors.error,
      ),
    ];

    return RefreshIndicator(
      onRefresh: _loadLatest,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.pagePaddingFor(MediaQuery.sizeOf(context).width),
        children: [
          const DashboardHeader(),
          const SizedBox(height: AppSpacing.lg),
          SectionHeading(
            title: 'Monthly Snapshot',
            subtitle: record == null
                ? 'No saved calculation yet'
                : 'Latest saved household food spending',
          ),
          const SizedBox(height: AppSpacing.md),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorMessage != null)
            EmptyStateWidget(
              icon: Icons.error_outline,
              title: 'Unable to Load Dashboard',
              message: _errorMessage!,
              actionLabel: 'Try Again',
              onAction: _loadLatest,
            )
          else if (record == null)
            EmptyStateWidget(
              icon: Icons.calculate_outlined,
              title: 'No Saved Calculations Yet',
              message: 'Calculate your monthly groceries and dining spend to populate your dashboard.',
              actionLabel: 'Calculate Food Cost',
              onAction: widget.onStartCalculate,
            )
          else ...[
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
              label: 'Calculate Food Cost',
              icon: Icons.calculate_outlined,
              onPressed: widget.onStartCalculate,
            ),
          ],
        ],
      ),
    );
  }
}
