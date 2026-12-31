import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/section_heading.dart';

/// Placeholder History screen for viewing saved monthly food cost calculations.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: const [
        SectionHeading(
          title: 'Calculation History',
          subtitle: 'Saved monthly food expenditure records',
        ),
        SizedBox(height: AppSpacing.lg),
        EmptyStateWidget(
          icon: Icons.history_outlined,
          title: 'No Saved Records',
          message:
              'Your saved monthly food cost ratio calculations will appear here.',
        ),
      ],
    );
  }
}
