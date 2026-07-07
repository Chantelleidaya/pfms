import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/transaction_model.dart';
import '../services/finance_data_service.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/progress_bar_card.dart';

/// Analytics screen: an income-vs-expense donut chart plus a
/// category-by-category expense breakdown.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  static const List<Color> _palette = [
    AppColors.primary,
    AppColors.warning,
    AppColors.expense,
    Color(0xFF4A90D9),
    Color(0xFF9B59B6),
    Color(0xFF16A085),
  ];

  Map<String, double> _expensesByCategory(List<TransactionModel> txs) {
    final map = <String, double>{};
    for (final tx in txs.where((t) => t.type == TransactionType.expense)) {
      map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<FinanceDataService>();
    final byCategory = _expensesByCategory(service.transactions);
    final categories = byCategory.keys.toList();

    return Scaffold(
      backgroundColor: AppColors.mintBackground,
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: AppColors.mintBackground,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Income vs Expenses', style: AppTextStyles.heading3),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 180,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 3,
                      centerSpaceRadius: 46,
                      sections: [
                        PieChartSectionData(
                          value: service.totalIncome,
                          color: AppColors.income,
                          title: '',
                          radius: 42,
                        ),
                        PieChartSectionData(
                          value: service.totalExpenses,
                          color: AppColors.expense,
                          title: '',
                          radius: 42,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _LegendDot(
                        color: AppColors.income,
                        label: 'Income',
                        value: CurrencyFormatter.format(service.totalIncome)),
                    _LegendDot(
                        color: AppColors.expense,
                        label: 'Expenses',
                        value: CurrencyFormatter.format(service.totalExpenses)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Spending by Category', style: AppTextStyles.heading3),
                const SizedBox(height: 16),
                if (categories.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                        child: Text('No expenses yet', style: AppTextStyles.bodyMuted)),
                  )
                else
                  ...categories.asMap().entries.map((entry) {
                    final index = entry.key;
                    final category = entry.value;
                    final amount = byCategory[category]!;
                    final percent = service.totalExpenses <= 0
                        ? 0.0
                        : amount / service.totalExpenses;
                    final color = _palette[index % _palette.length];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(category, style: AppTextStyles.body),
                                ],
                              ),
                              Text(
                                CurrencyFormatter.format(amount),
                                style: AppTextStyles.heading3,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          AppProgressBar(progress: percent, color: color, height: 6),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _LegendDot({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(label, style: AppTextStyles.bodyMuted),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.heading3),
      ],
    );
  }
}
