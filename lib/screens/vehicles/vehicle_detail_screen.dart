import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/vehicle.dart';
import '../../providers/vehicle_provider.dart';
import '../../providers/service_history_provider.dart';
import '../../providers/reminder_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/date_utils.dart';
import '../../utils/theme.dart';
import '../../widgets/service_record_tile.dart';
import '../../widgets/reminder_tile.dart';
import '../../widgets/expense_tile.dart';
import 'add_edit_vehicle_screen.dart';
import '../reminders/add_edit_reminder_screen.dart';
import '../history/add_service_record_screen.dart';
import '../expenses/add_expense_screen.dart';

/// Detailed view for a single vehicle with its service history,
/// reminders, and expenses.
class VehicleDetailScreen extends ConsumerWidget {
  final String vehicleId;

  const VehicleDetailScreen({super.key, required this.vehicleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicle = ref.watch(vehicleProvider).firstWhere(
          (v) => v.id == vehicleId,
          orElse: () => Vehicle(
            id: '',
            name: 'Unknown',
            model: '',
            numberPlate: '',
            fuelType: '',
          ),
        );

    if (vehicle.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Vehicle Not Found')),
        body: const Center(child: Text('This vehicle was deleted.')),
      );
    }

    final records = ref
        .watch(serviceHistoryProvider)
        .where((r) => r.vehicleId == vehicleId)
        .toList();
    final reminders = ref
        .watch(reminderProvider)
        .where((r) => r.vehicleId == vehicleId)
        .toList();
    final expenses = ref
        .watch(expenseProvider)
        .where((e) => e.vehicleId == vehicleId)
        .toList();
    final totalExpense = expenses.fold(0.0, (sum, e) => sum + e.amount);

    final color = Color(vehicle.colorValue);

    return Scaffold(
      appBar: AppBar(
        title: Text(vehicle.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddEditVehicleScreen(vehicle: vehicle),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _showDeleteDialog(context, ref, vehicle),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vehicle header card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: 0.2),
                    color.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: color.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, color.withValues(alpha: 0.6)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.directions_car_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vehicle.model,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          vehicle.numberPlate,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _infoChip(context, '⛽ ${vehicle.fuelType}', color),
                            const SizedBox(width: 8),
                            _infoChip(
                              context,
                              '💰 ${AppDateUtils.formatCurrency(totalExpense)}',
                              AppTheme.accentOrange,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Quick add buttons
            Row(
              children: [
                Expanded(
                  child: _actionButton(
                    context,
                    icon: Icons.alarm_add_rounded,
                    label: 'Reminder',
                    color: AppTheme.accentTeal,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddEditReminderScreen(vehicleId: vehicleId),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _actionButton(
                    context,
                    icon: Icons.build_rounded,
                    label: 'Service',
                    color: AppTheme.accentOrange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddServiceRecordScreen(vehicleId: vehicleId),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _actionButton(
                    context,
                    icon: Icons.receipt_long_rounded,
                    label: 'Expense',
                    color: AppTheme.accentPink,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddExpenseScreen(vehicleId: vehicleId),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Reminders section
            if (reminders.isNotEmpty) ...[
              _sectionHeader(context, 'Reminders', '${reminders.length}'),
              const SizedBox(height: 8),
              ...reminders.take(3).map((r) => ReminderTile(
                    reminder: r,
                    onToggle: (value) {
                      ref.read(reminderProvider.notifier).toggleReminder(r.id);
                    },
                  )),
              const SizedBox(height: 16),
            ],

            // Service History section
            if (records.isNotEmpty) ...[
              _sectionHeader(context, 'Service History', '${records.length}'),
              const SizedBox(height: 8),
              ...records.take(3).map((r) => ServiceRecordTile(record: r)),
              const SizedBox(height: 16),
            ],

            // Expenses section
            if (expenses.isNotEmpty) ...[
              _sectionHeader(context, 'Recent Expenses', '${expenses.length}'),
              const SizedBox(height: 8),
              ...expenses.take(3).map((e) => ExpenseTile(expense: e)),
            ],

            if (records.isEmpty && reminders.isEmpty && expenses.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 40,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No records yet for this vehicle.\nUse the buttons above to add data.',
                      textAlign: TextAlign.center,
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

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title, String count) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .primary
                .withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            count,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(
      BuildContext context, WidgetRef ref, Vehicle vehicle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Vehicle'),
        content: Text(
          'Are you sure you want to delete "${vehicle.name}"? All associated records, reminders, and expenses will also be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(vehicleProvider.notifier).deleteVehicle(vehicle.id);
              Navigator.pop(ctx);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Vehicle deleted')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
