import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction_model.dart';
import '../services/finance_data_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../utils/validators.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_dropdown_field.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/segmented_tab_bar.dart';
import '../widgets/transaction_tile.dart';
import 'dashboard_screen.dart';
import 'budgets_screen.dart';

/// The Transactions screen with three tabs: Add Income, Add Expense,
/// and History (matches the mockup's green "Income / Expense / History"
/// segmented control).
class TransactionsScreen extends StatefulWidget {
  final int initialTabIndex;

  const TransactionsScreen({super.key, this.initialTabIndex = 0});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  late int _tabIndex = widget.initialTabIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mintBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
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
                  const Text('Transactions', style: AppTextStyles.heading1),
                  const SizedBox(height: 16),
                  SegmentedTabBar(
                    tabs: const ['Income', 'Expense', 'History'],
                    selectedIndex: _tabIndex,
                    onChanged: (index) => setState(() => _tabIndex = index),
                  ),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _tabIndex,
                children: const [
                  _AddIncomeForm(),
                  _AddExpenseForm(),
                  _HistoryList(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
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

/// --------------------------------------------------------------------
/// Add Income tab (matches mockup Image 1 exactly)
/// --------------------------------------------------------------------
class _AddIncomeForm extends StatefulWidget {
  const _AddIncomeForm();

  @override
  State<_AddIncomeForm> createState() => _AddIncomeFormState();
}

class _AddIncomeFormState extends State<_AddIncomeForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String? _source;
  DateTime _date = DateTime.now();
  String? _linkedGoal;
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate() || _source == null) {
      if (_source == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a source')),
        );
      }
      return;
    }
    setState(() => _isSaving = true);
    final service = context.read<FinanceDataService>();
    await Future.delayed(const Duration(milliseconds: 400));
    service.addIncome(
      amount: double.parse(_amountController.text),
      source: _source!,
      date: _date,
      linkedSavingsGoal: _linkedGoal,
    );
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _amountController.clear();
      _source = null;
      _linkedGoal = null;
      _date = DateTime.now();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Income saved successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goalNames = context.watch<FinanceDataService>().savingsGoals.map((g) => g.name).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.trending_up_rounded, color: AppColors.primary),
                SizedBox(width: 8),
                Text('Add Income', style: AppTextStyles.heading2),
              ],
            ),
            const SizedBox(height: 20),
            CustomTextField(
              label: 'Amount (KES)',
              hint: '0.00',
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: Validators.amount,
            ),
            const SizedBox(height: 18),
            CustomDropdownField(
              label: 'Source',
              hint: 'Select source',
              value: _source,
              items: FinanceDataService.incomeSources,
              onChanged: (v) => setState(() => _source = v),
            ),
            const SizedBox(height: 18),
            CustomTextField(
              label: 'Date',
              hint: 'mm/dd/yyyy',
              controller: TextEditingController(
                  text: DateFormatterUtil.toInputFormat(_date)),
              readOnly: true,
              onTap: _pickDate,
              suffixIcon: const Icon(Icons.calendar_today_outlined,
                  size: 18, color: AppColors.textMuted),
            ),
            const SizedBox(height: 18),
            CustomDropdownField(
              label: 'Linked Savings Goal (optional)',
              hint: 'e.g. Emergency Fund',
              value: _linkedGoal,
              items: goalNames,
              onChanged: (v) => setState(() => _linkedGoal = v),
            ),
            const SizedBox(height: 26),
            CustomButton(
              label: 'Save Income',
              isLoading: _isSaving,
              onPressed: _handleSave,
            ),
          ],
        ),
      ),
    );
  }
}

/// --------------------------------------------------------------------
/// Add Expense tab
/// --------------------------------------------------------------------
class _AddExpenseForm extends StatefulWidget {
  const _AddExpenseForm();

  @override
  State<_AddExpenseForm> createState() => _AddExpenseFormState();
}

class _AddExpenseFormState extends State<_AddExpenseForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String? _category;
  DateTime _date = DateTime.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate() || _category == null) {
      if (_category == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a category')),
        );
      }
      return;
    }
    setState(() => _isSaving = true);
    final service = context.read<FinanceDataService>();
    await Future.delayed(const Duration(milliseconds: 400));
    service.addExpense(
      amount: double.parse(_amountController.text),
      category: _category!,
      date: _date,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _amountController.clear();
      _noteController.clear();
      _category = null;
      _date = DateTime.now();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Expense saved successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.trending_down_rounded, color: AppColors.expense),
                SizedBox(width: 8),
                Text('Add Expense', style: AppTextStyles.heading2),
              ],
            ),
            const SizedBox(height: 20),
            CustomTextField(
              label: 'Amount (KES)',
              hint: '0.00',
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: Validators.amount,
            ),
            const SizedBox(height: 18),
            CustomDropdownField(
              label: 'Category',
              hint: 'Select category',
              value: _category,
              items: FinanceDataService.expenseCategories,
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 18),
            CustomTextField(
              label: 'Date',
              hint: 'mm/dd/yyyy',
              controller: TextEditingController(
                  text: DateFormatterUtil.toInputFormat(_date)),
              readOnly: true,
              onTap: _pickDate,
              suffixIcon: const Icon(Icons.calendar_today_outlined,
                  size: 18, color: AppColors.textMuted),
            ),
            const SizedBox(height: 18),
            CustomTextField(
              label: 'Note (optional)',
              hint: 'e.g. Weekly groceries',
              controller: _noteController,
            ),
            const SizedBox(height: 26),
            CustomButton(
              label: 'Save Expense',
              isLoading: _isSaving,
              onPressed: _handleSave,
            ),
          ],
        ),
      ),
    );
  }
}

/// --------------------------------------------------------------------
/// History tab - full list of past transactions
/// --------------------------------------------------------------------
class _HistoryList extends StatelessWidget {
  const _HistoryList();

  @override
  Widget build(BuildContext context) {
    final service = context.watch<FinanceDataService>();
    final transactions = service.transactions;

    if (transactions.isEmpty) {
      return const Center(
        child: Text('No transactions yet', style: AppTextStyles.bodyMuted),
      );
    }

    // Group by year-month for section headers.
    final Map<String, List<TransactionModel>> grouped = {};
    for (final tx in transactions) {
      final key = DateFormatterUtil.toMonthYear(tx.date);
      grouped.putIfAbsent(key, () => []).add(tx);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      children: grouped.entries.expand((entry) {
        return [
          Padding(
            padding: const EdgeInsets.only(bottom: 10, top: 6),
            child: Text(entry.key, style: AppTextStyles.label),
          ),
          ...entry.value.map((tx) => TransactionTile(transaction: tx)),
        ];
      }).toList(),
    );
  }
}
