import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../theme/app_spacing.dart';
import '../widgets/domain_overview_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: const Padding(
              padding: AppSpacing.pagePadding,
              child: DomainOverviewCard(
                domain: AppConstants.domain,
                title: AppConstants.appSubtitle,
                description: AppConstants.appDescription,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
