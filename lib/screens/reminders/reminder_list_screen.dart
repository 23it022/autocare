import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/reminder_provider.dart';
import '../../providers/vehicle_provider.dart';
import '../../widgets/reminder_tile.dart';
import '../../widgets/empty_state.dart';
import 'add_edit_reminder_screen.dart';

/// Screen for listing all reminders grouped by vehicle.
class ReminderListScreen extends ConsumerWidget {
  const ReminderListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(reminderProvider);
    final vehicles = ref.watch(vehicleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
      ),
      body: reminders.isEmpty
          ? EmptyState(
              icon: Icons.alarm_rounded,
              title: 'No reminders yet',
              subtitle: 'Set up reminders for your vehicles',
              actionLabel: vehicles.isNotEmpty ? 'Add Reminder' : null,
              onAction: vehicles.isNotEmpty
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddEditReminderScreen(
                            vehicleId: vehicles.first.id,
                          ),
                        ),
                      )
                  : null,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reminders.length,
              itemBuilder: (context, index) {
                final reminder = reminders[index];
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
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditReminderScreen(
                        vehicleId: reminder.vehicleId,
                        reminder: reminder,
                      ),
                    ),
                  ),
                  onDelete: () {
                    ref
                        .read(reminderProvider.notifier)
                        .deleteReminder(reminder.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Reminder deleted')),
                    );
                  },
                );
              },
            ),
      floatingActionButton: vehicles.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditReminderScreen(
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
