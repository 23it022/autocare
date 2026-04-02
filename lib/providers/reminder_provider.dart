import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_helper.dart';
import '../models/reminder.dart';
import 'vehicle_provider.dart';

/// State notifier for reminder management
class ReminderNotifier extends StateNotifier<List<Reminder>> {
  final DatabaseHelper _db;

  ReminderNotifier(this._db) : super([]) {
    loadReminders();
  }

  /// Load all reminders from database
  void loadReminders() {
    state = _db.getReminders()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  /// Add a new reminder
  Future<void> addReminder(Reminder reminder) async {
    await _db.addReminder(reminder);
    loadReminders();
  }

  /// Update an existing reminder
  Future<void> updateReminder(Reminder reminder) async {
    await _db.updateReminder(reminder);
    loadReminders();
  }

  /// Delete a reminder
  Future<void> deleteReminder(String id) async {
    await _db.deleteReminder(id);
    loadReminders();
  }

  /// Toggle a reminder's active state
  Future<void> toggleReminder(String id) async {
    final reminder = state.firstWhere((r) => r.id == id);
    await _db.updateReminder(reminder.copyWith(isActive: !reminder.isActive));
    loadReminders();
  }

  /// Get upcoming active reminders
  List<Reminder> getUpcomingReminders() {
    return state.where((r) => r.isActive).toList();
  }

  /// Get overdue reminders
  List<Reminder> getOverdueReminders() {
    return state.where((r) => r.isActive && r.isOverdue).toList();
  }

  /// Get reminders for a specific vehicle
  List<Reminder> getRemindersByVehicle(String vehicleId) {
    return state.where((r) => r.vehicleId == vehicleId).toList();
  }
}

/// Provider for reminder notifier
final reminderProvider =
    StateNotifierProvider<ReminderNotifier, List<Reminder>>((ref) {
  final db = ref.watch(databaseProvider);
  return ReminderNotifier(db);
});
