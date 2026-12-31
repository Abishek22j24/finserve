import 'package:material_ui/material_ui.dart';

import '../models/food_cost_interpretation.dart';
import '../models/food_cost_record.dart';
import '../services/database_service.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/expense_donut_chart_card.dart';
import '../widgets/financial_summary_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/secondary_button.dart';
import '../widgets/section_heading.dart';

/// Dedicated screen displaying the detailed food cost ratio calculation result.
class CalculationResultScreen extends StatefulWidget {
  const CalculationResultScreen({
    super.key,
    required this.monthlyIncome,
    required this.groceryExpenses,
    required this.diningExpenses,
    required this.totalFoodExpenditure,
    required this.foodCostRatio,
    required this.remainingIncome,
    this.onBackToCalculate,
    this.onSaveRecord,
    this.onSaved,
    this.isAlreadySaved = false,
  });

  final double monthlyIncome;
  final double groceryExpenses;
  final double diningExpenses;
  final double totalFoodExpenditure;
  final double foodCostRatio;
  final double remainingIncome;
  final VoidCallback? onBackToCalculate;
  final Future<int> Function(FoodCostRecord record)? onSaveRecord;
  final VoidCallback? onSaved;
  final bool isAlreadySaved;

  @override
  State<CalculationResultScreen> createState() =>
      _CalculationResultScreenState();
}

class _CalculationResultScreenState extends State<CalculationResultScreen> {
  bool _isSaving = false;
  late bool _isSaved = widget.isAlreadySaved;

  String _formatInr(double amount) => '₹${amount.toStringAsFixed(2)}';

  String _formatRatio(double ratio) => '${ratio.toStringAsFixed(1)}%';

  Color _indicatorColor(FoodSpendingLevel level, ColorScheme colors) {
    switch (level) {
      case FoodSpendingLevel.lower:
        return colors.secondary;
      case FoodSpendingLevel.moderate:
        return colors.primary;
      case FoodSpendingLevel.higher:
        return const Color(0xFFB45309);
      case FoodSpendingLevel.veryHigh:
        return colors.error;
    }
  }

  IconData _indicatorIcon(FoodSpendingLevel level) {
    switch (level) {
      case FoodSpendingLevel.lower:
        return Icons.check_circle_outline;
      case FoodSpendingLevel.moderate:
        return Icons.info_outline;
      case FoodSpendingLevel.higher:
        return Icons.trending_up_outlined;
      case FoodSpendingLevel.veryHigh:
        return Icons.warning_amber_rounded;
    }
  }

  Future<void> _handleSave() async {
    if (_isSaving || _isSaved) return;

    setState(() => _isSaving = true);

    final record = FoodCostRecord(
      monthlyIncome: widget.monthlyIncome,
      groceryExpenses: widget.groceryExpenses,
      diningExpenses: widget.diningExpenses,
      totalFoodExpenditure: widget.totalFoodExpenditure,
      foodCostRatio: widget.foodCostRatio,
      remainingIncome: widget.remainingIncome,
      calculatedAt: DateTime.now(),
    );

    final saveFn =
        widget.onSaveRecord ?? DatabaseService.instance.insertCalculation;

    try {
      await saveFn(record);
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _isSaved = true;
      });
      widget.onSaved?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Calculation saved to history.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on AppDatabaseException catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showErrorSnackBar(e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showErrorSnackBar('Unable to save calculation. Please try again.');
    }
  }

  void _showErrorSnackBar(String message) {
    final colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: colors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final clampedProgress = (widget.foodCostRatio / 100).clamp(0.0, 1.0);
    final interpretation = FoodCostInterpretation.fromRatio(
      widget.foodCostRatio,
    );
    final indicatorColor = _indicatorColor(interpretation.level, colors);
    final indicatorIcon = _indicatorIcon(interpretation.level);

    return Scaffold(
      appBar: AppBar(title: const Text('Calculation Result')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: ListView(
              padding: AppSpacing.pagePaddingFor(
                MediaQuery.sizeOf(context).width,
              ),
              children: [
                _PrimaryRatioHeroCard(
                  ratioText: _formatRatio(widget.foodCostRatio),
                  statusLabel: interpretation.category,
                  progress: clampedProgress,
                  totalFoodText: _formatInr(widget.totalFoodExpenditure),
                  incomeText: _formatInr(widget.monthlyIncome),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeading(
                  title: 'Spending Indicator',
                  subtitle: 'Illustrative ratio category',
                ),
                const SizedBox(height: AppSpacing.md),
                _InterpretationCard(
                  interpretation: interpretation,
                  indicatorColor: indicatorColor,
                  indicatorIcon: indicatorIcon,
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeading(
                  title: 'Summary',
                  subtitle: 'Key monthly food spending totals',
                ),
                const SizedBox(height: AppSpacing.md),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 560;
                    final totalCard = FinancialSummaryCard(
                      title: 'Total Food Expenditure',
                      value: _formatInr(widget.totalFoodExpenditure),
                      subtitle: 'Groceries + Dining combined',
                      icon: Icons.restaurant_menu_outlined,
                      accentColor: colors.secondary,
                    );
                    final remainingCard = FinancialSummaryCard(
                      title: 'Remaining Income',
                      value: _formatInr(widget.remainingIncome),
                      subtitle: 'Available after food costs',
                      icon: Icons.savings_outlined,
                      accentColor: widget.remainingIncome >= 0
                          ? colors.primary
                          : colors.error,
                    );

                    if (!isWide) {
                      return Column(
                        children: [
                          totalCard,
                          const SizedBox(height: AppSpacing.md),
                          remainingCard,
                        ],
                      );
                    }

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: totalCard),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: remainingCard),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeading(
                  title: 'Expense Breakdown',
                  subtitle: 'Detailed income and food category values',
                ),
                const SizedBox(height: AppSpacing.md),
                ExpenseDonutChartCard(
                  groceryExpenses: widget.groceryExpenses,
                  diningExpenses: widget.diningExpenses,
                ),
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Padding(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      children: [
                        _BreakdownRow(
                          icon: Icons.account_balance_outlined,
                          label: 'Monthly Income',
                          value: _formatInr(widget.monthlyIncome),
                        ),
                        const Divider(),
                        _BreakdownRow(
                          icon: Icons.local_grocery_store_outlined,
                          label: 'Grocery Expenses',
                          value: _formatInr(widget.groceryExpenses),
                        ),
                        const Divider(),
                        _BreakdownRow(
                          icon: Icons.restaurant_outlined,
                          label: 'Dining Expenses',
                          value: _formatInr(widget.diningExpenses),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: _isSaved ? 'Saved' : 'Save Calculation',
                  icon: _isSaved
                      ? Icons.check_circle_outline
                      : Icons.bookmark_add_outlined,
                  isLoading: _isSaving,
                  onPressed: _isSaved ? null : _handleSave,
                ),
                const SizedBox(height: AppSpacing.sm),
                SecondaryButton(
                  label: 'Back to Calculator',
                  icon: Icons.arrow_back_outlined,
                  isFullWidth: true,
                  onPressed:
                      widget.onBackToCalculate ??
                      () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrimaryRatioHeroCard extends StatelessWidget {
  const _PrimaryRatioHeroCard({
    required this.ratioText,
    required this.statusLabel,
    required this.progress,
    required this.totalFoodText,
    required this.incomeText,
  });

  final String ratioText;
  final String statusLabel;
  final double progress;
  final String totalFoodText;
  final String incomeText;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.deepBlue, AppTheme.teal],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppTheme.deepBlue.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Food Cost Ratio',
                style: textTheme.titleMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Text(
                  statusLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            ratioText,
            style: textTheme.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '$totalFoodText spent out of $incomeText monthly income',
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}

class _InterpretationCard extends StatelessWidget {
  const _InterpretationCard({
    required this.interpretation,
    required this.indicatorColor,
    required this.indicatorIcon,
  });

  final FoodCostInterpretation interpretation;
  final Color indicatorColor;
  final IconData indicatorIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: indicatorColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(indicatorIcon, size: 20, color: indicatorColor),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    interpretation.category,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: indicatorColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(interpretation.explanation, style: theme.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(
              FoodCostInterpretation.disclaimer,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
