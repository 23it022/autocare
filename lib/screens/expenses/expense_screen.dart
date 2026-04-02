import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/expense_provider.dart';
import '../../providers/vehicle_provider.dart';
import '../../utils/date_utils.dart';
import '../../utils/theme.dart';
import '../../widgets/expense_tile.dart';
import '../../widgets/empty_state.dart';
import 'add_expense_screen.dart';

/// Screen for displaying expenses with summary.
class ExpenseScreen extends ConsumerStatefulWidget {
  const ExpenseScreen({super.key});

  @override
  ConsumerState<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends ConsumerState<ExpenseScreen> {
  String? _selectedVehicleId;

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(expenseProvider);
    final vehicles = ref.watch(vehicleProvider);

    var filteredExpenses = expenses;
    if (_selectedVehicleId != null) {
      filteredExpenses = filteredExpenses
          .where((e) => e.vehicleId == _selectedVehicleId)
          .toList();
    }

    final totalExpense =
        filteredExpenses.fold(0.0, (sum, e) => sum + e.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
      ),
      body: Column(
        children: [
          // Total summary
          if (expenses.isNotEmpty)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.accentPink.withValues(alpha: 0.2),
                    AppTheme.primaryPurple.withValues(alpha: 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.accentPink.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Expenses',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppDateUtils.formatCurrency(totalExpense),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.accentPink,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.accentPink.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: AppTheme.accentPink,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),

          // Vehicle filter
          if (vehicles.length > 1 && expenses.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: _selectedVehicleId == null,
                        onSelected: (_) =>
                            setState(() => _selectedVehicleId = null),
                      ),
                    ),
                    ...vehicles.map((v) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(v.name),
                            selected: _selectedVehicleId == v.id,
                            onSelected: (_) =>
                                setState(() => _selectedVehicleId = v.id),
                          ),
                        )),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 8),

          // Expenses list
          Expanded(
            child: filteredExpenses.isEmpty
                ? EmptyState(
                    icon: Icons.receipt_long_rounded,
                    title: 'No expenses recorded',
                    subtitle: 'Track your vehicle maintenance costs',
                    actionLabel: vehicles.isNotEmpty ? 'Add Expense' : null,
                    onAction: vehicles.isNotEmpty
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddExpenseScreen(
                                  vehicleId: vehicles.first.id,
                                ),
                              ),
                            )
                        : null,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredExpenses.length,
                    itemBuilder: (context, index) {
                      final expense = filteredExpenses[index];
                      final vehicle = ref
                          .read(vehicleProvider.notifier)
                          .getVehicleById(expense.vehicleId);
                      return ExpenseTile(
                        expense: expense,
                        vehicleName: vehicle?.name,
                        onDelete: () {
                          ref
                              .read(expenseProvider.notifier)
                              .deleteExpense(expense.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Expense deleted')),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: vehicles.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddExpenseScreen(
                    vehicleId: vehicles.first.id,
                  ),
                ),
              ),
              child: const Icon(Icons.add_rounded),
            )
          : null,
    );
  }
}
