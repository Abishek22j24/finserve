import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Primary call-to-action button used across finserve screens.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;

    final Widget child = isLoading
        ? Semantics(
            label: 'Loading $label',
            child: const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            ),
          )
        : Text(label);

    final ButtonStyle style = FilledButton.styleFrom(
      minimumSize: Size(isFullWidth ? double.infinity : 0, 48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      elevation: 1,
    );

    if (icon != null && !isLoading) {
      return FilledButton.icon(
        onPressed: effectiveOnPressed,
        style: style,
        icon: Icon(icon, size: 18),
        label: child,
      );
    }

    return FilledButton(
      onPressed: effectiveOnPressed,
      style: style,
      child: child,
    );
  }
}
