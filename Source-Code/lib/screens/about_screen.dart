import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../theme/app_spacing.dart';
import '../widgets/domain_overview_card.dart';
import '../widgets/section_heading.dart';

/// About screen presenting project details, formula, usage steps, and tech stack.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        const DomainOverviewCard(
          domain: AppConstants.domain,
          title: '${AppConstants.appName} — ${AppConstants.appSubtitle}',
          description:
              'A personal finance dashboard built to measure and monitor monthly household food spending relative to income.',
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeading(
          title: 'Project Overview',
          subtitle: 'Problem statement and expected outcome',
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoBlock(
                  icon: Icons.help_outline,
                  label: 'Problem Statement',
                  text:
                      'Calculate the percentage of monthly household income spent on food, including groceries and dining expenses.',
                ),
                const Divider(),
                _InfoBlock(
                  icon: Icons.check_circle_outline,
                  label: 'Expected Outcome',
                  text:
                      'Display total food expenditure, food cost ratio, remaining income, and a visual expense breakdown.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeading(
          title: 'Formula',
          subtitle: 'Core financial calculations used by finserve',
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Food Expenditure = Grocery Expenses + Dining Expenses',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Food Cost Ratio (%) = (Total Food Expenditure / Monthly Income) × 100',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Remaining Income = Monthly Income − Total Food Expenditure',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeading(
          title: 'How to Use',
          subtitle: 'Step-by-step guide',
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: const Column(
              children: [
                _StepRow(
                  step: '1',
                  text:
                      'Open the Calculate tab and enter monthly income, grocery expenses, and dining expenses.',
                ),
                Divider(),
                _StepRow(
                  step: '2',
                  text:
                      'Tap Calculate to view your food cost ratio, spending indicator, and expense breakdown.',
                ),
                Divider(),
                _StepRow(
                  step: '3',
                  text:
                      'Tap Save Calculation to store the record locally in SQLite.',
                ),
                Divider(),
                _StepRow(
                  step: '4',
                  text:
                      'Review your latest summary on Dashboard or inspect and manage past entries in History.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeading(
          title: 'Technologies Used',
          subtitle: 'Core stack powering finserve',
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: const [
                Chip(
                  avatar: Icon(Icons.flutter_dash, size: 18),
                  label: Text('Flutter'),
                ),
                Chip(
                  avatar: Icon(Icons.code_outlined, size: 18),
                  label: Text('Dart'),
                ),
                Chip(
                  avatar: Icon(Icons.palette_outlined, size: 18),
                  label: Text('Material 3'),
                ),
                Chip(
                  avatar: Icon(Icons.storage_outlined, size: 18),
                  label: Text('SQLite (sqflite)'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    required this.icon,
    required this.label,
    required this.text,
  });

  final IconData icon;
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(text, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.text});

  final String step;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: colors.primary.withValues(alpha: 0.12),
          child: Text(
            step,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(text, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }
}
