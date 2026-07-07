import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/savings_goal_model.dart';
import '../models/user_model.dart';

/// In-memory data layer for the whole app.
///
/// This is a lightweight mock "backend" implemented with [ChangeNotifier]
/// so all screens (Dashboard, Transactions, Budget, Savings, Analytics)
/// stay in sync automatically whenever new data is added. In a production
/// app this would be swapped out for real API calls / local persistence
/// (e.g. via a repository pattern) without changing the UI layer.
class FinanceDataService extends ChangeNotifier {
  final _uuid = const Uuid();

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  BudgetModel _budget = BudgetModel(monthlyBudget: 80000, monthLabel: 'June 2026');
  BudgetModel get budget => _budget;

  final List<SavingsGoalModel> _savingsGoals = [
    SavingsGoalModel(
      id: 'goal-1',
      name: 'Emergency Fund',
      targetAmount: 20000,
      savedAmount: 20000,
    ),
  ];
  List<SavingsGoalModel> get savingsGoals => List.unmodifiable(_savingsGoals);

  /// The primary savings goal shown on the Dashboard / Budget screens.
  SavingsGoalModel get primaryGoal => _savingsGoals.first;

  final List<TransactionModel> _transactions = [
    TransactionModel(
      id: 'tx-1',
      type: TransactionType.income,
      amount: 65000,
      source: 'Salary',
      date: DateTime(2026, 6, 1),
    ),
    TransactionModel(
      id: 'tx-2',
      type: TransactionType.income,
      amount: 12000,
      source: 'Freelance',
      date: DateTime(2026, 6, 12),
    ),
    TransactionModel(
      id: 'tx-3',
      type: TransactionType.expense,
      amount: 8500,
      category: 'Groceries',
      date: DateTime(2026, 6, 3),
    ),
    TransactionModel(
      id: 'tx-4',
      type: TransactionType.expense,
      amount: 16150,
      category: 'Rent Contribution',
      date: DateTime(2026, 6, 5),
    ),
  ];

  List<TransactionModel> get transactions {
    final list = List<TransactionModel>.from(_transactions);
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<TransactionModel> get recentTransactions => transactions.take(5).toList();

  double get totalIncome => _transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpenses => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get currentBalance => totalIncome - totalExpenses;

  double get budgetUsedPercent => _budget.monthlyBudget <= 0
      ? 0
      : (totalExpenses / _budget.monthlyBudget).clamp(0, 1) * 100;

  double get budgetRemaining =>
      (_budget.monthlyBudget - totalExpenses).clamp(0, double.infinity);

  // ---------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------

  /// Mock sign up - in a real app this would call a backend API.
  Future<void> signUp({required String fullName, required String email}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _currentUser = UserModel(fullName: fullName, email: email);
    notifyListeners();
  }

  /// Mock login - accepts any non-empty credentials.
  Future<void> login({required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _currentUser = UserModel(
      fullName: _currentUser?.fullName ?? 'Amara Odhiambo',
      email: email,
    );
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Transactions
  // ---------------------------------------------------------------------

  void addIncome({
    required double amount,
    required String source,
    required DateTime date,
    String? linkedSavingsGoal,
  }) {
    _transactions.add(
      TransactionModel(
        id: _uuid.v4(),
        type: TransactionType.income,
        amount: amount,
        source: source,
        date: date,
        linkedSavingsGoal: linkedSavingsGoal,
      ),
    );
    if (linkedSavingsGoal != null) {
      _contributeToGoal(linkedSavingsGoal, amount);
    }
    notifyListeners();
  }

  void addExpense({
    required double amount,
    required String category,
    required DateTime date,
    String? note,
  }) {
    _transactions.add(
      TransactionModel(
        id: _uuid.v4(),
        type: TransactionType.expense,
        amount: amount,
        source: '',
        category: category,
        date: date,
        note: note,
      ),
    );
    notifyListeners();
  }

  void _contributeToGoal(String goalName, double amount) {
    final index = _savingsGoals.indexWhere((g) => g.name == goalName);
    if (index != -1) {
      _savingsGoals[index] = _savingsGoals[index].copyWith(
        savedAmount: _savingsGoals[index].savedAmount + amount,
      );
    }
  }

  // ---------------------------------------------------------------------
  // Budget & Savings
  // ---------------------------------------------------------------------

  void updateMonthlyBudget(double amount) {
    _budget = _budget.copyWith(monthlyBudget: amount);
    notifyListeners();
  }

  void updateSavingsTarget(String goalId, double target) {
    final index = _savingsGoals.indexWhere((g) => g.id == goalId);
    if (index != -1) {
      _savingsGoals[index] = _savingsGoals[index].copyWith(targetAmount: target);
      notifyListeners();
    }
  }

  void addSavingsGoal({required String name, required double targetAmount}) {
    _savingsGoals.add(
      SavingsGoalModel(
        id: _uuid.v4(),
        name: name,
        targetAmount: targetAmount,
        savedAmount: 0,
      ),
    );
    notifyListeners();
  }

  /// Categories available when logging an expense.
  static const List<String> expenseCategories = [
    'Groceries',
    'Rent Contribution',
    'Transport',
    'Utilities',
    'Entertainment',
    'Health',
    'Education',
    'Other',
  ];

  /// Sources available when logging income.
  static const List<String> incomeSources = [
    'Salary',
    'Freelance',
    'Business',
    'Investment',
    'Gift',
    'Other',
  ];
}
