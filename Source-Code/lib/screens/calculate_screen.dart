import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/secondary_button.dart';
import '../widgets/section_heading.dart';

/// Main food cost calculation form screen.
class CalculateScreen extends StatefulWidget {
  const CalculateScreen({super.key});

  @override
  State<CalculateScreen> createState() => _CalculateScreenState();
}

class _CalculateScreenState extends State<CalculateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _incomeController = TextEditingController();
  final _groceriesController = TextEditingController();
  final _diningController = TextEditingController();

  @override
  void dispose() {
    _incomeController.dispose();
    _groceriesController.dispose();
    _diningController.dispose();
    super.dispose();
  }

  void _handleReset() {
    _formKey.currentState?.reset();
    _incomeController.clear();
    _groceriesController.clear();
    _diningController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        const SectionHeading(
          title: 'Food Cost Calculator',
          subtitle:
              'Enter your monthly household income and food expenses to calculate your ratio',
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    controller: _incomeController,
                    label: 'Monthly Household Income',
                    hint: '0.00',
                    helperText: 'Total net monthly income for your household',
                    prefixText: r'$ ',
                    prefixIcon: Icons.account_balance_outlined,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _groceriesController,
                    label: 'Grocery Expenses',
                    hint: '0.00',
                    helperText:
                        'Supermarkets, produce, and household food supplies',
                    prefixText: r'$ ',
                    prefixIcon: Icons.local_grocery_store_outlined,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _diningController,
                    label: 'Dining Expenses',
                    hint: '0.00',
                    helperText: 'Restaurants, takeout, cafes, and delivery',
                    prefixText: r'$ ',
                    prefixIcon: Icons.restaurant_outlined,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 420;
                      if (isWide) {
                        return Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: PrimaryButton(
                                label: 'Calculate',
                                icon: Icons.calculate_outlined,
                                onPressed: () {},
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: SecondaryButton(
                                label: 'Reset',
                                icon: Icons.refresh_outlined,
                                isFullWidth: true,
                                onPressed: _handleReset,
                              ),
                            ),
                          ],
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PrimaryButton(
                            label: 'Calculate',
                            icon: Icons.calculate_outlined,
                            onPressed: () {},
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SecondaryButton(
                            label: 'Reset',
                            icon: Icons.refresh_outlined,
                            isFullWidth: true,
                            onPressed: _handleReset,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
