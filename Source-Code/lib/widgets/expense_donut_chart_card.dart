import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Card displaying a donut chart and legend comparing Grocery vs Dining expenses.
class ExpenseDonutChartCard extends StatelessWidget {
  const ExpenseDonutChartCard({
    super.key,
    required this.groceryExpenses,
    required this.diningExpenses,
  });

  final double groceryExpenses;
  final double diningExpenses;

  String _formatInr(double amount) => '₹${amount.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final total = groceryExpenses + diningExpenses;
    final hasExpenses = total > 0;

    final groceryPercent = hasExpenses ? (groceryExpenses / total) * 100 : 0.0;
    final diningPercent = hasExpenses ? (diningExpenses / total) * 100 : 0.0;

    const groceryColor = AppTheme.deepBlue;
    const diningColor = AppTheme.teal;

    final chartWidget = SizedBox(
      width: 156,
      height: 156,
      child: CustomPaint(
        painter: _DonutChartPainter(
          groceryShare: hasExpenses ? groceryExpenses / total : 0,
          diningShare: hasExpenses ? diningExpenses / total : 0,
          groceryColor: groceryColor,
          diningColor: diningColor,
          emptyTrackColor: colors.outlineVariant,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  hasExpenses ? 'Total Food' : 'No Expenses',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatInr(total),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final legendWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LegendRow(
          color: groceryColor,
          label: 'Grocery Expenses',
          amountText: _formatInr(groceryExpenses),
          percentText: '${groceryPercent.toStringAsFixed(1)}%',
        ),
        const SizedBox(height: AppSpacing.md),
        _LegendRow(
          color: diningColor,
          label: 'Dining Expenses',
          amountText: _formatInr(diningExpenses),
          percentText: '${diningPercent.toStringAsFixed(1)}%',
        ),
      ],
    );

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 420;
            if (isWide) {
              return Row(
                children: [
                  chartWidget,
                  const SizedBox(width: AppSpacing.xl),
                  Expanded(child: legendWidget),
                ],
              );
            }

            return Column(
              children: [
                chartWidget,
                const SizedBox(height: AppSpacing.lg),
                legendWidget,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.amountText,
    required this.percentText,
  });

  final Color color;
  final String label;
  final String amountText;
  final String percentText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                amountText,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Text(
            percentText,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  const _DonutChartPainter({
    required this.groceryShare,
    required this.diningShare,
    required this.groceryColor,
    required this.diningColor,
    required this.emptyTrackColor,
  });

  final double groceryShare;
  final double diningShare;
  final Color groceryColor;
  final Color diningColor;
  final Color emptyTrackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 20.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    if (groceryShare <= 0 && diningShare <= 0) {
      canvas.drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        basePaint..color = emptyTrackColor,
      );
      return;
    }

    const startAngle = -math.pi / 2;
    final grocerySweep = (math.pi * 2) * groceryShare;
    final diningSweep = (math.pi * 2) * diningShare;

    if (grocerySweep > 0) {
      canvas.drawArc(
        rect,
        startAngle,
        grocerySweep,
        false,
        basePaint..color = groceryColor,
      );
    }

    if (diningSweep > 0) {
      canvas.drawArc(
        rect,
        startAngle + grocerySweep,
        diningSweep,
        false,
        basePaint..color = diningColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.groceryShare != groceryShare ||
        oldDelegate.diningShare != diningShare ||
        oldDelegate.groceryColor != groceryColor ||
        oldDelegate.diningColor != diningColor ||
        oldDelegate.emptyTrackColor != emptyTrackColor;
  }
}
