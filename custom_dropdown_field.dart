import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/finance_data_service.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/progress_bar_card.dart';

/// A dedicated screen listing every savings goal with its own progress
/// bar, plus a form to create new goals. Reached from the Profile /
/// quick-access menu.
class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _showAddGoalSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('New Savings Goal', style: AppTextStyles.heading2),
              const SizedBox(height: 18),
              CustomTextField(
                label: 'Goal Name',
                hint: 'e.g. New Laptop',
                controller: _nameController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Target Amount (KES)',
                hint: '50000',
                controller: _targetController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 20),
              CustomButton(
                label: 'Create Goal',
                onPressed: () {
                  final name = _nameController.text.trim();
                  final target = double.tryParse(_targetController.text);
                  if (name.isEmpty || target == null || target <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Enter a valid name and target amount')),
                    );
                    return;
                  }
                  context.read<FinanceDataService>().addSavingsGoal(
                        name: name,
                        targetAmount: target,
                      );
                  _nameController.clear();
                  _targetController.clear();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goals = context.watch<FinanceDataService>().savingsGoals;

    return Scaffold(
      backgroundColor: AppColors.mintBackground,
      appBar: AppBar(
        title: const Text('Savings Goals'),
        backgroundColor: AppColors.mintBackground,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView.separated(
          itemCount: goals.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final goal = goals[index];
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(goal.name, style: AppTextStyles.heading3),
                      Text('${goal.progressPercent}%',
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppProgressBar(progress: goal.progress),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${CurrencyFormatter.format(goal.savedAmount)} saved',
                        style: AppTextStyles.bodyMuted,
                      ),
                      Text(
                        'Target: ${CurrencyFormatter.format(goal.targetAmount)}',
                        style: AppTextStyles.bodyMuted,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddGoalSheet,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('New Goal'),
      ),
    );
  }
}
