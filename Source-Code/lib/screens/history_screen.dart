import 'package:material_ui/material_ui.dart';

import '../models/food_cost_interpretation.dart';
import '../models/food_cost_record.dart';
import '../services/database_service.dart';
import '../theme/app_spacing.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/secondary_button.dart';
import '../widgets/section_heading.dart';
import 'calculation_result_screen.dart';

/// Displays saved monthly household food cost calculations from SQLite.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    this.refreshTrigger = 0,
    this.onLoadCalculations,
  });

  final int refreshTrigger;
  final Future<List<FoodCostRecord>> Function()? onLoadCalculations;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<FoodCostRecord> _records = const [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void didUpdateWidget(covariant HistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      _loadHistory();
    }
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final loader =
        widget.onLoadCalculations ?? DatabaseService.instance.getAllCalculations;

    try {
      final records = await loader();
      if (!mounted) return;
      setState(() {
        _records = records;
        _isLoading = false;
      });
    } on AppDatabaseException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load saved calculations.';
        _isLoading = false;
      });
    }
  }

  void _openRecordDetails(FoodCostRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CalculationResultScreen(
          monthlyIncome: record.monthlyIncome,
          groceryExpenses: record.groceryExpenses,
          diningExpenses: record.diningExpenses,
          totalFoodExpenditure: record.totalFoodExpenditure,
          foodCostRatio: record.foodCostRatio,
          remainingIncome: record.remainingIncome,
          isAlreadySaved: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadHistory,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: [
          SectionHeading(
            title: 'Calculation History',
            subtitle: 'Saved monthly food expenditure records (newest first)',
            trailing: IconButton(
              tooltip: 'Refresh history',
              onPressed: _isLoading ? null : _loadHistory,
              icon: const Icon(Icons.refresh_outlined),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorMessage != null)
            _ErrorStateCard(
              message: _errorMessage!,
              onRetry: _loadHistory,
            )
          else if (_records.isEmpty)
            const EmptyStateWidget(
              icon: Icons.history_outlined,
              title: 'No Saved Records',
              message:
                  'Calculate your monthly food cost ratio and tap Save Calculation to view your history here.',
            )
          else
            for (var i = 0; i < _records.length; i++) ...[
              _HistoryRecordCard(
                record: _records[i],
                onTap: () => _openRecordDetails(_records[i]),
              ),
              if (i < _records.length - 1) const SizedBox(height: AppSpacing.md),
            ],
        ],
      ),
    );
  }
}

class _HistoryRecordCard extends StatelessWidget {
  const _HistoryRecordCard({
    required this.record,
    required this.onTap,
  });

  final FoodCostRecord record;
  final VoidCallback onTap;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDate(DateTime date) {
    final month = _months[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$day $month ${date.year} · $hour:$minute $period';
  }

  String _formatInr(double amount) => '₹${amount.toStringAsFixed(2)}';

  Color _ratioColor(FoodSpendingLevel level, ColorScheme colors) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final interpretation =
        FoodCostInterpretation.fromRatio(record.foodCostRatio);
    final badgeColor = _ratioColor(interpretation.level, colors);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _formatDate(record.calculatedAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm + 2,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Text(
                      '${record.foodCostRatio.toStringAsFixed(1)}%',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: badgeColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _MetricColumn(
                      label: 'Monthly Income',
                      value: _formatInr(record.monthlyIncome),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _MetricColumn(
                      label: 'Total Food Expenditure',
                      value: _formatInr(record.totalFoodExpenditure),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: AppSpacing.xs),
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

class _ErrorStateCard extends StatelessWidget {
  const _ErrorStateCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 32, color: colors.error),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              label: 'Retry',
              icon: Icons.refresh_outlined,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
