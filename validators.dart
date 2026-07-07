/// Represents the monthly budget configuration for the user.
class BudgetModel {
  final double monthlyBudget;
  final String monthLabel; // e.g. "June 2026"

  BudgetModel({
    required this.monthlyBudget,
    required this.monthLabel,
  });

  BudgetModel copyWith({
    double? monthlyBudget,
    String? monthLabel,
  }) {
    return BudgetModel(
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      monthLabel: monthLabel ?? this.monthLabel,
    );
  }
}
