import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/finance_data_service.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/progress_bar_card.dart';
import 'dashboard_screen.dart';
import 'transactions_screen.dart';

/// Budget Planner screen matching mockup Image 2: monthly budget input,
/// spending overview with a progress bar and three stat tiles, and a
/// savings goal card with its own progress bar.
class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  late TextEditingController _budgetController;
  late TextEditingController _targetController;

  @override
  void initState() {
    super.initState();
    final service = context.read<FinanceDataService>();
    _budgetController = TextEditingController(
        text: service.budget.monthlyBudget.toStringAsFixed(0));
    _targetController = TextEditingController(
        text: service.primaryGoal.targetAmount.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _budgetController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<FinanceDataService>();
    final goal = service.primaryGoal;
    final usedPercent = service.budgetUsedPercent;

    return Scaffold(
      backgroundColor: AppColors.mintBackground,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Budget Planner', style: AppTextStyles.heading2),
                const SizedBox(height: 2),
                Text(service.budget.monthLabel, style: AppTextStyles.bodyMuted),
                const SizedBox(height: 20),

                // Monthly Budget input card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Monthly Budget', style: AppTextStyles.heading3),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Monthly Budget (KES)',
                        hint: '80000',
                        controller: _budgetController,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (value) {
                          final parsed = double.tryParse(value);
                          if (parsed != null) {
                            service.updateMonthlyBudget(parsed);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Spending overview card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Spending Overview',
                              style: AppTextStyles.heading3),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.accentMint,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${usedPercent.toStringAsFixed(0)}% used',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AppProgressBar(
                        progress: usedPercent / 100,
                        color: usedPercent > 90
                            ? AppColors.expense
                            : AppColors.primary,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: 'Monthly Budget',
                              value: CurrencyFormatter.format(
                                  service.budget.monthlyBudget),
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'Current Spending',
                              value: CurrencyFormatter.format(
                                  service.totalExpenses),
                              color: AppColors.expense,
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'Remaining',
                              value: CurrencyFormatter.format(
                                  service.budgetRemaining),
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Savings goal card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.savings_rounded,
                              color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(goal.name, style: AppTextStyles.heading3),
                        ],
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Target Amount (KES)',
                        hint: '20000',
                        controller: _targetController,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (value) {
                          final parsed = double.tryParse(value);
                          if (parsed != null) {
                            service.updateSavingsTarget(goal.id, parsed);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      AppProgressBar(progress: goal.progress),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${CurrencyFormatter.format(goal.savedAmount)} saved',
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13),
                          ),
                          Text(
                            '${goal.progressPercent}% of ${CurrencyFormatter.format(goal.targetAmount)}',
                            style: AppTextStyles.bodyMuted,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                CustomButton(
                  label: 'Add Transaction',
                  icon: Icons.add,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const TransactionsScreen()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
            );
          } else if (index == 1) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const TransactionsScreen()),
            );
          }
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: color,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodyMuted.copyWith(fontSize: 11),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
