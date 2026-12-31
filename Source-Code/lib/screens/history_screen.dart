import 'package:material_ui/material_ui.dart';

import '../models/food_cost_interpretation.dart';
import '../models/food_cost_record.dart';
import '../services/database_service.dart';
import '../theme/app_spacing.dart';
import '../widgets/confirmation_dialog.dart';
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
    this.onDeleteCalculation,
    this.onClearAll,
    this.onHistoryChanged,
  });

  final int refreshTrigger;
  final Future<List<FoodCostRecord>> Function()? onLoadCalculations;
  final Future<int> Function(int id)? onDeleteCalculation;
  final Future<int> Function()? onClearAll;
  final VoidCallback? onHistoryChanged;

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

  Future<void> _handleDeleteRecord(FoodCostRecord record) async {
    final id = record.id;
    if (id == null) return;

    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete Calculation?',
      message:
          'This will permanently remove this saved food cost calculation.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final deleteFn =
        widget.onDeleteCalculation ?? DatabaseService.instance.deleteCalculation;

    try {
      await deleteFn(id);
      if (!mounted) return;
      await _loadHistory();
      if (!mounted) return;
      widget.onHistoryChanged?.call();
      _showSnackBar('Calculation deleted.');
    } on AppDatabaseException catch (e) {
      if (!mounted) return;
      _showSnackBar(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Failed to delete calculation.', isError: true);
    }
  }

  Future<void> _handleClearAll() async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Clear All History?',
      message:
          'This will permanently delete all saved food cost calculations.',
      confirmLabel: 'Clear All',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final clearFn =
        widget.onClearAll ?? DatabaseService.instance.deleteAllCalculations;

    try {
      await clearFn();
      if (!mounted) return;
      await _loadHistory();
      if (!mounted) return;
      widget.onHistoryChanged?.call();
      _showSnackBar('All calculation history cleared.');
    } on AppDatabaseException catch (e) {
      if (!mounted) return;
      _showSnackBar(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Failed to clear calculation history.', isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    final colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colors.error : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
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
    final colors = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: _loadHistory,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: [
          SectionHeading(
            title: 'Calculation History',
            subtitle: 'Saved monthly food expenditure records (newest first)',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_records.isNotEmpty && !_isLoading)
                  TextButton.icon(
                    onPressed: _handleClearAll,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.error,
                    ),
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    label: const Text('Clear All'),
                  ),
                IconButton(
                  tooltip: 'Refresh history',
                  onPressed: _isLoading ? null : _loadHistory,
                  icon: const Icon(Icons.refresh_outlined),
                ),
              ],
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
                onDelete: _records[i].id != null
                    ? () => _handleDeleteRecord(_records[i])
                    : null,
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
    this.onDelete,
  });

  final FoodCostRecord record;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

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
                  if (onDelete != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    IconButton(
                      tooltip: 'Delete record',
                      visualDensity: VisualDensity.compact,
                      onPressed: onDelete,
                      icon: Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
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
