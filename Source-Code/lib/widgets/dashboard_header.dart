import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Responsive gradient header for the Dashboard screen.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    this.title = AppConstants.appName,
    this.subtitle = 'Household Food Cost Ratio · Finance Dashboard',
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 520;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(isWide ? AppSpacing.xl : AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppTheme.deepBlue, AppTheme.teal],
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.2),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: isWide
              ? _WideHeaderContent(title: title, subtitle: subtitle)
              : _CompactHeaderContent(title: title, subtitle: subtitle),
        );
      },
    );
  }
}

class _WideHeaderContent extends StatelessWidget {
  const _WideHeaderContent({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const _FinanceIconBadge(size: 56, iconSize: 28),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: _HeaderTextColumn(title: title, subtitle: subtitle),
        ),
        const SizedBox(width: AppSpacing.md),
        const _DomainPill(),
      ],
    );
  }
}

class _CompactHeaderContent extends StatelessWidget {
  const _CompactHeaderContent({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _FinanceIconBadge(size: 46, iconSize: 24),
            _DomainPill(),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _HeaderTextColumn(title: title, subtitle: subtitle),
      ],
    );
  }
}

class _HeaderTextColumn extends StatelessWidget {
  const _HeaderTextColumn({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: textTheme.bodyMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.88),
          ),
        ),
      ],
    );
  }
}

class _FinanceIconBadge extends StatelessWidget {
  const _FinanceIconBadge({required this.size, required this.iconSize});

  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Icon(
        Icons.account_balance_wallet_rounded,
        color: Colors.white,
        size: iconSize,
      ),
    );
  }
}

class _DomainPill extends StatelessWidget {
  const _DomainPill();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        AppConstants.domain.toUpperCase(),
        style: textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
