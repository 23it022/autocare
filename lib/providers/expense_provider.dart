import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_helper.dart';
import '../models/expense.dart';
import 'vehicle_provider.dart';

/// State notifier for expense tracking
class ExpenseNotifier extends StateNotifier<List<Expense>> {
  final DatabaseHelper _db;

  ExpenseNotifier(this._db) : super([]) {
    loadExpenses();
  }

  /// Load all expenses from database
  void loadExpenses() {
    state = _db.getExpenses()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Add a new expense
  Future<void> addExpense(Expense expense) async {
    await _db.addExpense(expense);
    loadExpenses();
  }

  /// Update an existing expense
  Future<void> updateExpense(Expense expense) async {
    await _db.updateExpense(expense);
    loadExpenses();
  }

  /// Delete an expense
  Future<void> deleteExpense(String id) async {
    await _db.deleteExpense(id);
    loadExpenses();
  }

  /// Get total expenses
  double getTotalExpenses() {
    return state.fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Get expenses for a specific vehicle
  List<Expense> getExpensesByVehicle(String vehicleId) {
    return state.where((e) => e.vehicleId == vehicleId).toList();
  }

  /// Get monthly expenses for a given year
  Map<int, double> getMonthlyExpenses(int year) {
    final Map<int, double> monthly = {};
    for (int i = 1; i <= 12; i++) {
      monthly[i] = 0;
    }
    for (final expense in state) {
      if (expense.date.year == year) {
        monthly[expense.date.month] =
            (monthly[expense.date.month] ?? 0) + expense.amount;
      }
    }
    return monthly;
  }

  /// Get expenses grouped by category
  Map<ExpenseCategory, double> getExpensesByCategory() {
    final Map<ExpenseCategory, double> categoryMap = {};
    for (final expense in state) {
      categoryMap[expense.category] =
          (categoryMap[expense.category] ?? 0) + expense.amount;
    }
    return categoryMap;
  }

  /// Get expenses for current month
  double getCurrentMonthExpenses() {
    final now = DateTime.now();
    return state
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }
}

/// Provider for expense notifier
final expenseProvider =
    StateNotifierProvider<ExpenseNotifier, List<Expense>>((ref) {
  final db = ref.watch(databaseProvider);
  return ExpenseNotifier(db);
});
