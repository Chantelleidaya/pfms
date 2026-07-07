import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/finance_data_service.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/progress_bar_card.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import 'transactions_screen.dart';
import 'budgets_screen.dart';
import 'profile_screen.dart';

/// The Home / Dashboard screen: greeting header, current balance card,
/// income/expense summary cards, savings goal progress, quick actions,
/// and a list of recent transactions.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<FinanceDataService>();
    final user = service.currentUser;
    final goal = service.primaryGoal;

    return Scaffold(
      backgroundColor: AppColors.mintBackground,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {},
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Green header with greeting + balance
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 34),
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_greeting()} \u{1F44B}',
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 13),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user?.fullName ?? 'Amara Odhiambo',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const ProfileScreen()),
                            ),
                            child: CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.white.withOpacity(0.25),
                              child: Text(
                                user?.initials ?? 'AO',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Current Balance',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 13)),
                            const SizedBox(height: 6),
                            Text(
                              CurrencyFormatter.format(service.currentBalance),
                              style: AppTextStyles.amountLarge,
                            ),
                            const SizedBox(height: 4),
                            const Text('Updated just now',
                                style: TextStyle(
                                    color: Colors.white60, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Income / Expense summary cards
                      Row(
                        children: [
                          Expanded(
                            child: SummaryCard(
                              label: 'Total Income',
                              amount: service.totalIncome,
                              icon: Icons.arrow_upward_rounded,
                              iconColor: AppColors.income,
                              iconBackground:
                                  AppColors.income.withOpacity(0.12),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: SummaryCard(
                              label: 'Total Expenses',
                              amount: service.totalExpenses,
                              icon: Icons.arrow_downward_rounded,
                              iconColor: AppColors.expense,
                              iconBackground:
                                  AppColors.expense.withOpacity(0.12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      // Savings goal card
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.savings_rounded,
                                        color: AppColors.primary, size: 20),
                                    const SizedBox(width: 8),
                                    const Text('Savings Goal',
                                        style: AppTextStyles.heading3),
                                  ],
                                ),
                                Text(
                                  '${goal.progressPercent}%',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            AppProgressBar(progress: goal.progress),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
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
                      ),
                      const SizedBox(height: 22),
                      const Text('Quick Actions', style: AppTextStyles.heading3),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const TransactionsScreen()),
                              ),
                              icon: const Icon(Icons.add, size: 20),
                              label: const Text('Add Transaction'),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const BudgetsScreen()),
                              ),
                              icon: const Icon(Icons.pie_chart_outline,
                                  size: 20, color: AppColors.primary),
                              label: const Text('Budget Planner'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                foregroundColor: AppColors.primary,
                                side:
                                    const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Recent Transactions',
                              style: AppTextStyles.heading3),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const TransactionsScreen(
                                      initialTabIndex: 2)),
                            ),
                            child: const Text('See all'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (service.recentTransactions.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text('No transactions yet',
                                style: AppTextStyles.bodyMuted),
                          ),
                        )
                      else
                        ...service.recentTransactions
                            .map((t) => TransactionTile(transaction: t)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const TransactionsScreen()),
            );
          } else if (index == 2) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const BudgetsScreen()),
            );
          }
        },
      ),
    );
  }
}
