import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/financial_summary_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_heading.dart';

/// Dashboard screen showing the responsive finance header and quick overview.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onStartCalculate,
  });

  final VoidCallback onStartCalculate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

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
        FinancialSummaryCard(
          title: 'Food Cost Ratio',
          value: '--%',
          subtitle: 'Run a calculation to see your monthly ratio',
          icon: Icons.pie_chart_outline,
          accentColor: colors.secondary,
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
