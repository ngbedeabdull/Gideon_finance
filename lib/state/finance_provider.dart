import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/finance_models.dart';

enum TransactionFilterType {
  all,
  expenses,
  income,
}

class FinanceState {
  const FinanceState({
    required this.transactions,
    required this.categories,
    required this.budgets,
    required this.monthlySummaries,
    required this.settings,
    this.searchQuery = '',
    this.filterType = TransactionFilterType.all,
    this.selectedMonthKey = '2026-12',
    this.insightsMonthLabel = 'December',
  });

  final List<TransactionItem> transactions;
  final List<CategoryItem> categories;
  final List<CategoryBudget> budgets;
  final List<MonthlySummaryBar> monthlySummaries;
  final UserSettings settings;
  final String searchQuery;
  final TransactionFilterType filterType;
  final String selectedMonthKey;
  final String insightsMonthLabel;

  double get totalIncome => transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpenses => transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalBalance => totalIncome - totalExpenses;

  double get monthlyBudgetLimit => 150000;

  double get monthlyBudgetSpent => totalExpenses;

  double get monthlyBudgetRemaining => monthlyBudgetLimit - monthlyBudgetSpent;

  double get monthlyBudgetUsedRatio => monthlyBudgetLimit <= 0
      ? 0
      : (monthlyBudgetSpent / monthlyBudgetLimit).clamp(0.0, 1.5);

  List<TransactionItem> get filteredTransactions {
    return transactions.where((item) {
      final matchesType = switch (filterType) {
        TransactionFilterType.all => true,
        TransactionFilterType.expenses => item.type == TransactionType.expense,
        TransactionFilterType.income => item.type == TransactionType.income,
      };

      final matchesMonth = selectedMonthKey == 'ALL' ||
          DateFormat('yyyy-MM').format(item.dateTime) == selectedMonthKey;

      final query = searchQuery.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.categoryName.toLowerCase().contains(query) ||
          (item.note?.toLowerCase().contains(query) ?? false);

      return matchesType && matchesMonth && matchesQuery;
    }).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  FinanceState copyWith({
    List<TransactionItem>? transactions,
    List<CategoryItem>? categories,
    List<CategoryBudget>? budgets,
    List<MonthlySummaryBar>? monthlySummaries,
    UserSettings? settings,
    String? searchQuery,
    TransactionFilterType? filterType,
    String? selectedMonthKey,
    String? insightsMonthLabel,
  }) {
    return FinanceState(
      transactions: transactions ?? this.transactions,
      categories: categories ?? this.categories,
      budgets: budgets ?? this.budgets,
      monthlySummaries: monthlySummaries ?? this.monthlySummaries,
      settings: settings ?? this.settings,
      searchQuery: searchQuery ?? this.searchQuery,
      filterType: filterType ?? this.filterType,
      selectedMonthKey: selectedMonthKey ?? this.selectedMonthKey,
      insightsMonthLabel: insightsMonthLabel ?? this.insightsMonthLabel,
    );
  }
}

class FinanceNotifier extends Notifier<FinanceState> {
  @override
  FinanceState build() {
    return FinanceState(
      transactions: _seedTransactions(),
      categories: DefaultCategories.initial,
      budgets: _seedBudgets(),
      monthlySummaries: _seedMonthlySummaries(),
      settings: const UserSettings(userName: 'Gideon'),
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilterType(TransactionFilterType filterType) {
    state = state.copyWith(filterType: filterType);
  }

  void setSelectedMonthKey(String monthKey) {
    state = state.copyWith(selectedMonthKey: monthKey);
  }

  void setInsightsMonthLabel(String label) {
    state = state.copyWith(insightsMonthLabel: label);
  }

  void addTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required CategoryItem category,
    required DateTime dateTime,
    String? note,
  }) {
    final item = TransactionItem(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      amount: amount,
      type: type,
      categoryName: category.name,
      categoryColor: category.color,
      categoryIcon: category.icon,
      dateTime: dateTime,
      note: (note == null || note.trim().isEmpty) ? null : note.trim(),
    );
    state = state.copyWith(transactions: [item, ...state.transactions]);
  }

  void updateTransaction(TransactionItem updated) {
    state = state.copyWith(
      transactions: state.transactions
          .map((t) => t.id == updated.id ? updated : t)
          .toList(),
    );
  }

  void deleteTransaction(String id) {
    state = state.copyWith(
      transactions: state.transactions.where((t) => t.id != id).toList(),
    );
  }

  void addCategory({
    required String name,
    required TransactionType type,
    required Color color,
    required IconData icon,
  }) {
    final newCat = CategoryItem(
      id: 'cat_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      type: type,
      color: color,
      icon: icon,
      isCustom: true,
    );
    state = state.copyWith(categories: [...state.categories, newCat]);
  }

  void updateBudgetLimit(String categoryName, double newLimit) {
    state = state.copyWith(
      budgets: state.budgets
          .map((b) => b.categoryName == categoryName
              ? b.copyWith(limitAmount: newLimit)
              : b)
          .toList(),
    );
  }

  void updateThemePreference(AppThemePreference preference) {
    state = state.copyWith(
      settings: state.settings.copyWith(themePreference: preference),
    );
  }

  void updateWeekStartDay(WeekStartDay day) {
    state = state.copyWith(
      settings: state.settings.copyWith(weekStartsOn: day),
    );
  }

  void updateUserName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    state = state.copyWith(
      settings: state.settings.copyWith(userName: trimmed),
    );
  }

  static List<TransactionItem> _seedTransactions() {
    return [
      TransactionItem(
        id: 'tx_1',
        title: 'Weekly groceries',
        amount: 12500,
        type: TransactionType.expense,
        categoryName: 'Food',
        categoryColor: const Color(0xFFF97316),
        categoryIcon: Icons.fastfood_outlined,
        dateTime: DateTime(2026, 12, 2, 10, 24),
        note: 'Rice, vegetables and cooking oil for the week.',
      ),
      TransactionItem(
        id: 'tx_2',
        title: 'Ride to office',
        amount: 4800,
        type: TransactionType.expense,
        categoryName: 'Transport',
        categoryColor: const Color(0xFF3B82F6),
        categoryIcon: Icons.directions_car_outlined,
        dateTime: DateTime(2026, 12, 2, 8, 10),
      ),
      TransactionItem(
        id: 'tx_3',
        title: 'December salary',
        amount: 310000,
        type: TransactionType.income,
        categoryName: 'Salary',
        categoryColor: AppColors.income,
        categoryIcon: Icons.payments_outlined,
        dateTime: DateTime(2026, 12, 1, 17, 45),
      ),
      TransactionItem(
        id: 'tx_4',
        title: 'Internet subscription',
        amount: 25000,
        type: TransactionType.expense,
        categoryName: 'Bills',
        categoryColor: const Color(0xFF8B5CF6),
        categoryIcon: Icons.receipt_long_outlined,
        dateTime: DateTime(2026, 12, 1, 12, 30),
      ),
      TransactionItem(
        id: 'tx_5',
        title: 'Electricity token',
        amount: 15000,
        type: TransactionType.expense,
        categoryName: 'Bills',
        categoryColor: const Color(0xFF8B5CF6),
        categoryIcon: Icons.receipt_long_outlined,
        dateTime: DateTime(2026, 12, 1, 9, 5),
      ),
      TransactionItem(
        id: 'tx_6',
        title: 'Movie night',
        amount: 7700,
        type: TransactionType.expense,
        categoryName: 'Entertainment',
        categoryColor: const Color(0xFFEAB308),
        categoryIcon: Icons.movie_outlined,
        dateTime: DateTime(2026, 12, 1, 20, 15),
      ),
    ];
  }

  static List<CategoryBudget> _seedBudgets() {
    return const [
      CategoryBudget(
        categoryName: 'Bills',
        limitAmount: 45000,
        color: Color(0xFF8B5CF6),
        icon: Icons.receipt_long_outlined,
      ),
      CategoryBudget(
        categoryName: 'Food',
        limitAmount: 50000,
        color: Color(0xFFF97316),
        icon: Icons.fastfood_outlined,
      ),
      CategoryBudget(
        categoryName: 'Transport',
        limitAmount: 20000,
        color: Color(0xFF3B82F6),
        icon: Icons.directions_car_outlined,
      ),
      CategoryBudget(
        categoryName: 'Entertainment',
        limitAmount: 5000,
        color: Color(0xFFEAB308),
        icon: Icons.movie_outlined,
      ),
    ];
  }

  static List<MonthlySummaryBar> _seedMonthlySummaries() {
    return const [
      MonthlySummaryBar(
          monthLabel: 'Jul', incomeThousands: 280, expensesThousands: 165),
      MonthlySummaryBar(
          monthLabel: 'Aug', incomeThousands: 305, expensesThousands: 195),
      MonthlySummaryBar(
          monthLabel: 'Sep', incomeThousands: 295, expensesThousands: 225),
      MonthlySummaryBar(
          monthLabel: 'Oct', incomeThousands: 315, expensesThousands: 185),
      MonthlySummaryBar(
          monthLabel: 'Nov', incomeThousands: 310, expensesThousands: 215),
      MonthlySummaryBar(
          monthLabel: 'Dec', incomeThousands: 310, expensesThousands: 65),
    ];
  }
}

final financeProvider = NotifierProvider<FinanceNotifier, FinanceState>(
  FinanceNotifier.new,
);

String formatNaira(double amount,
    {String symbol = '₦', bool showDecimals = false}) {
  final formatter = NumberFormat(showDecimals ? '#,##0.00' : '#,##0');
  return '$symbol${formatter.format(amount.abs())}';
}
