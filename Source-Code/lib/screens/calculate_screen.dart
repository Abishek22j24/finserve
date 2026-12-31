import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/section_heading.dart';

/// Placeholder Calculate screen for entering monthly income, groceries, and dining expenses.
class CalculateScreen extends StatelessWidget {
  const CalculateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: const [
        SectionHeading(
          title: 'Food Cost Calculator',
          subtitle: 'Enter household income, groceries, and dining expenses',
        ),
        SizedBox(height: AppSpacing.lg),
        EmptyStateWidget(
          icon: Icons.calculate_outlined,
          title: 'Calculator Ready',
          message:
              'Income, grocery, and dining input fields will appear here in the next step.',
        ),
      ],
    );
  }
}
