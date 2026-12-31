import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/food_cost_calculator_service.dart';
import '../theme/app_spacing.dart';
import '../utils/input_validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/secondary_button.dart';
import '../widgets/section_heading.dart';
import 'calculation_result_screen.dart';

/// Main food cost calculation form screen.
class CalculateScreen extends StatefulWidget {
  const CalculateScreen({super.key, this.onCalculationSaved});

  final VoidCallback? onCalculationSaved;

  @override
  State<CalculateScreen> createState() => _CalculateScreenState();
}

class _CalculateScreenState extends State<CalculateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _incomeController = TextEditingController();
  final _groceriesController = TextEditingController();
  final _diningController = TextEditingController();

  final _incomeFocus = FocusNode();
  final _groceriesFocus = FocusNode();
  final _diningFocus = FocusNode();
  final _calculatorService = const FoodCostCalculatorService();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  static final List<TextInputFormatter> _currencyFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
  ];

  @override
  void dispose() {
    _incomeController.dispose();
    _groceriesController.dispose();
    _diningController.dispose();
    _incomeFocus.dispose();
    _groceriesFocus.dispose();
    _diningFocus.dispose();
    super.dispose();
  }

  void _handleReset() {
    FocusScope.of(context).unfocus();
    _incomeController.clear();
    _groceriesController.clear();
    _diningController.clear();
    _formKey.currentState?.reset();
    setState(() {
      _autovalidateMode = AutovalidateMode.disabled;
    });
  }

  void _handleCalculate() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    final result = _calculatorService.calculate(
      monthlyIncome: InputValidators.parseAmount(_incomeController.text),
      groceryExpenses: InputValidators.parseAmount(_groceriesController.text),
      diningExpenses: InputValidators.parseAmount(_diningController.text),
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CalculationResultScreen(
          monthlyIncome: result.monthlyIncome,
          groceryExpenses: result.groceryExpenses,
          diningExpenses: result.diningExpenses,
          totalFoodExpenditure: result.totalFoodExpenditure,
          foodCostRatio: result.foodCostRatio,
          remainingIncome: result.remainingIncome,
          onSaved: widget.onCalculationSaved,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView(
        padding: AppSpacing.pagePaddingFor(MediaQuery.sizeOf(context).width),
        children: [
          const SectionHeading(
            title: 'Food Cost Calculator',
            subtitle: 'Enter your monthly household income and food expenses to calculate your ratio',
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Form(
                key: _formKey,
                autovalidateMode: _autovalidateMode,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: _incomeController,
                      focusNode: _incomeFocus,
                      label: 'Monthly Household Income',
                      hint: 'e.g. 75000.00',
                      helperText: 'Total net monthly income for your household',
                      prefixText: '₹ ',
                      prefixIcon: Icons.account_balance_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: _currencyFormatters,
                      validator: InputValidators.validateMonthlyIncome,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_groceriesFocus),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: _groceriesController,
                      focusNode: _groceriesFocus,
                      label: 'Grocery Expenses',
                      hint: 'e.g. 12000.00',
                      helperText:
                          'Supermarkets, produce, and household food supplies',
                      prefixText: '₹ ',
                      prefixIcon: Icons.local_grocery_store_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: _currencyFormatters,
                      validator: (value) => InputValidators.validateExpense(
                        value,
                        fieldName: 'Grocery expenses',
                      ),
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_diningFocus),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: _diningController,
                      focusNode: _diningFocus,
                      label: 'Dining Expenses',
                      hint: 'e.g. 4500.00',
                      helperText: 'Restaurants, takeout, cafes, and delivery',
                      prefixText: '₹ ',
                      prefixIcon: Icons.restaurant_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: _currencyFormatters,
                      validator: (value) => InputValidators.validateExpense(
                        value,
                        fieldName: 'Dining expenses',
                      ),
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => FocusScope.of(context).unfocus(),
                    ),
                    const SizedBox(height: AppSpacing.xl),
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
                                  onPressed: _handleCalculate,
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
                              onPressed: _handleCalculate,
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
      ),
    );
  }
}
