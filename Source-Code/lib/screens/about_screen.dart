import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../theme/app_spacing.dart';
import '../widgets/domain_overview_card.dart';
import '../widgets/section_heading.dart';

/// Placeholder About screen describing finserve and the Household Food Cost Ratio formula.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        const DomainOverviewCard(
          domain: AppConstants.domain,
          title: AppConstants.appName,
          description: AppConstants.appDescription,
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeading(
          title: 'Formula',
          subtitle: 'How Household Food Cost Ratio is calculated',
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Text(
              'Food Cost Ratio (%) = ((Groceries + Dining) / Monthly Household Income) × 100',
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
      ],
    );
  }
}
