import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

class DomainOverviewCard extends StatelessWidget {
  const DomainOverviewCard({
    super.key,
    required this.domain,
    required this.title,
    required this.description,
  });

  final String domain;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(
              avatar: Icon(
                Icons.account_balance_wallet_outlined,
                size: 18,
                color: colors.primary,
              ),
              label: Text(domain),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              description,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
