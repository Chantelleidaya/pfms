/// The type of a financial transaction.
enum TransactionType { income, expense }

/// Represents a single income or expense transaction.
class TransactionModel {
  final String id;
  final TransactionType type;
  final double amount;
  final String source; // e.g. "Salary", "Freelance" for income
  final String category; // e.g. "Food", "Transport" for expense
  final DateTime date;
  final String? linkedSavingsGoal;
  final String? note;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.source,
    this.category = '',
    required this.date,
    this.linkedSavingsGoal,
    this.note,
  });

  /// A human readable label for lists (source for income, category for expense).
  String get label => type == TransactionType.income ? source : category;

  bool get isIncome => type == TransactionType.income;

  TransactionModel copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    String? source,
    String? category,
    DateTime? date,
    String? linkedSavingsGoal,
    String? note,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      source: source ?? this.source,
      category: category ?? this.category,
      date: date ?? this.date,
      linkedSavingsGoal: linkedSavingsGoal ?? this.linkedSavingsGoal,
      note: note ?? this.note,
    );
  }
}
