import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/vehicle_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/expense_provider.dart';
import '../utils/date_utils.dart';
import '../utils/theme.dart';
import '../widgets/summary_card.dart';
import '../widgets/reminder_tile.dart';
import 'vehicles/add_edit_vehicle_screen.dart';
import 'reminders/add_edit_reminder_screen.dart';
import 'expenses/add_expense_screen.dart';
import 'history/add_service_record_screen.dart';
import 'service_centers/service_center_screen.dart';

/// Dashboard screen with summary cards, upcoming reminders, and quick actions.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(vehicleProvider);
    final reminders = ref.watch(reminderProvider);
    final expenses = ref.watch(expenseProvider);

    final upcomingReminders = reminders.where((r) => r.isActive).take(5).toList();
    final overdueCount = reminders.where((r) => r.isActive && r.isOverdue).length;
    final totalExpenses = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final monthlyExpenses = ref.read(expenseProvider.notifier).getCurrentMonthExpenses();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AutoCare'),
            Text(
              'Vehicle Service Tracker',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
        actions: [
          // Service Centers button
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.accentTeal.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: AppTheme.accentTeal,
                size: 20,
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ServiceCenterScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==================== Summary Cards ====================
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                SummaryCard(
                  icon: Icons.directions_car_rounded,
                  title: 'Vehicles',
                  value: '${vehicles.length}',
                  color: AppTheme.primaryPurple,
                ),
                SummaryCard(
                  icon: Icons.notifications_active_rounded,
                  title: 'Active Reminders',
                  value: '${upcomingReminders.length}',
                  color: overdueCount > 0
                      ? AppTheme.errorRed
                      : AppTheme.accentTeal,
                ),
                SummaryCard(
                  icon: Icons.calendar_month_rounded,
                  title: 'This Month',
                  value: AppDateUtils.formatCurrency(monthlyExpenses),
                  color: AppTheme.accentOrange,
                ),
                SummaryCard(
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'Total Spent',
                  value: AppDateUtils.formatCurrency(totalExpenses),
                  color: AppTheme.accentPink,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ==================== Quick Actions ====================
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 90,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildQuickAction(
                    context,
                    icon: Icons.add_rounded,
                    label: 'Add Vehicle',
                    color: AppTheme.primaryPurple,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddEditVehicleScreen(),
                      ),
                    ),
                  ),
                  _buildQuickAction(
                    context,
                    icon: Icons.alarm_add_rounded,
                    label: 'New Reminder',
                    color: AppTheme.accentTeal,
                    onTap: () {
                      if (vehicles.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please add a vehicle first'),
                          ),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddEditReminderScreen(
                            vehicleId: vehicles.first.id,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildQuickAction(
                    context,
                    icon: Icons.build_rounded,
                    label: 'Log Service',
                    color: AppTheme.accentOrange,
                    onTap: () {
                      if (vehicles.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please add a vehicle first'),
                          ),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddServiceRecordScreen(
                            vehicleId: vehicles.first.id,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildQuickAction(
                    context,
                    icon: Icons.receipt_long_rounded,
                    label: 'Add Expense',
                    color: AppTheme.accentPink,
                    onTap: () {
                      if (vehicles.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please add a vehicle first'),
                          ),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddExpenseScreen(
                            vehicleId: vehicles.first.id,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ==================== Upcoming Reminders ====================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Upcoming Reminders',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                if (overdueCount > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.errorRed.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$overdueCount overdue',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.errorRed,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            if (upcomingReminders.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.1),
                  ),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 40,
                        color: AppTheme.successGreen.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No upcoming reminders',
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...upcomingReminders.map((reminder) {
                final vehicle = ref
                    .read(vehicleProvider.notifier)
                    .getVehicleById(reminder.vehicleId);
                return ReminderTile(
                  reminder: reminder,
                  vehicleName: vehicle?.name,
                  onToggle: (value) {
                    ref
                        .read(reminderProvider.notifier)
                        .toggleReminder(reminder.id);
                  },
                );
              }),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 85,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
