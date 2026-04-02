import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vehicle.dart';
import '../models/service_record.dart';
import '../models/reminder.dart';
import '../models/expense.dart';

/// Database helper using SharedPreferences for web-compatible local storage.
/// Stores data as JSON strings in key-value pairs.
/// Provides CRUD operations for all models.
class DatabaseHelper {
  static const String _vehiclesKey = 'vehicles';
  static const String _serviceRecordsKey = 'service_records';
  static const String _remindersKey = 'reminders';
  static const String _expensesKey = 'expenses';

  late SharedPreferences _prefs;

  /// Initialize the database (load SharedPreferences)
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ==================== VEHICLES ====================

  /// Get all vehicles
  List<Vehicle> getVehicles() {
    final data = _prefs.getString(_vehiclesKey);
    if (data == null) return [];
    final List<dynamic> jsonList = json.decode(data);
    return jsonList.map((e) => Vehicle.fromJson(e)).toList();
  }

  /// Save all vehicles
  Future<void> _saveVehicles(List<Vehicle> vehicles) async {
    final data = json.encode(vehicles.map((e) => e.toJson()).toList());
    await _prefs.setString(_vehiclesKey, data);
  }

  /// Add a new vehicle
  Future<void> addVehicle(Vehicle vehicle) async {
    final vehicles = getVehicles();
    vehicles.add(vehicle);
    await _saveVehicles(vehicles);
  }

  /// Update an existing vehicle
  Future<void> updateVehicle(Vehicle vehicle) async {
    final vehicles = getVehicles();
    final index = vehicles.indexWhere((v) => v.id == vehicle.id);
    if (index != -1) {
      vehicles[index] = vehicle;
      await _saveVehicles(vehicles);
    }
  }

  /// Delete a vehicle and all its associated data
  Future<void> deleteVehicle(String id) async {
    final vehicles = getVehicles();
    vehicles.removeWhere((v) => v.id == id);
    await _saveVehicles(vehicles);

    // Also delete associated records, reminders, and expenses
    final records = getServiceRecords();
    records.removeWhere((r) => r.vehicleId == id);
    await _saveServiceRecords(records);

    final reminders = getReminders();
    reminders.removeWhere((r) => r.vehicleId == id);
    await _saveReminders(reminders);

    final expenses = getExpenses();
    expenses.removeWhere((e) => e.vehicleId == id);
    await _saveExpenses(expenses);
  }

  // ==================== SERVICE RECORDS ====================

  List<ServiceRecord> getServiceRecords() {
    final data = _prefs.getString(_serviceRecordsKey);
    if (data == null) return [];
    final List<dynamic> jsonList = json.decode(data);
    return jsonList.map((e) => ServiceRecord.fromJson(e)).toList();
  }

  Future<void> _saveServiceRecords(List<ServiceRecord> records) async {
    final data = json.encode(records.map((e) => e.toJson()).toList());
    await _prefs.setString(_serviceRecordsKey, data);
  }

  Future<void> addServiceRecord(ServiceRecord record) async {
    final records = getServiceRecords();
    records.add(record);
    await _saveServiceRecords(records);
  }

  Future<void> updateServiceRecord(ServiceRecord record) async {
    final records = getServiceRecords();
    final index = records.indexWhere((r) => r.id == record.id);
    if (index != -1) {
      records[index] = record;
      await _saveServiceRecords(records);
    }
  }

  Future<void> deleteServiceRecord(String id) async {
    final records = getServiceRecords();
    records.removeWhere((r) => r.id == id);
    await _saveServiceRecords(records);
  }

  /// Get service records for a specific vehicle
  List<ServiceRecord> getServiceRecordsByVehicle(String vehicleId) {
    return getServiceRecords()
        .where((r) => r.vehicleId == vehicleId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // ==================== REMINDERS ====================

  List<Reminder> getReminders() {
    final data = _prefs.getString(_remindersKey);
    if (data == null) return [];
    final List<dynamic> jsonList = json.decode(data);
    return jsonList.map((e) => Reminder.fromJson(e)).toList();
  }

  Future<void> _saveReminders(List<Reminder> reminders) async {
    final data = json.encode(reminders.map((e) => e.toJson()).toList());
    await _prefs.setString(_remindersKey, data);
  }

  Future<void> addReminder(Reminder reminder) async {
    final reminders = getReminders();
    reminders.add(reminder);
    await _saveReminders(reminders);
  }

  Future<void> updateReminder(Reminder reminder) async {
    final reminders = getReminders();
    final index = reminders.indexWhere((r) => r.id == reminder.id);
    if (index != -1) {
      reminders[index] = reminder;
      await _saveReminders(reminders);
    }
  }

  Future<void> deleteReminder(String id) async {
    final reminders = getReminders();
    reminders.removeWhere((r) => r.id == id);
    await _saveReminders(reminders);
  }

  List<Reminder> getRemindersByVehicle(String vehicleId) {
    return getReminders()
        .where((r) => r.vehicleId == vehicleId)
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  /// Get upcoming reminders (active and not yet overdue, or overdue)
  List<Reminder> getUpcomingReminders() {
    return getReminders()
        .where((r) => r.isActive)
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  // ==================== EXPENSES ====================

  List<Expense> getExpenses() {
    final data = _prefs.getString(_expensesKey);
    if (data == null) return [];
    final List<dynamic> jsonList = json.decode(data);
    return jsonList.map((e) => Expense.fromJson(e)).toList();
  }

  Future<void> _saveExpenses(List<Expense> expenses) async {
    final data = json.encode(expenses.map((e) => e.toJson()).toList());
    await _prefs.setString(_expensesKey, data);
  }

  Future<void> addExpense(Expense expense) async {
    final expenses = getExpenses();
    expenses.add(expense);
    await _saveExpenses(expenses);
  }

  Future<void> updateExpense(Expense expense) async {
    final expenses = getExpenses();
    final index = expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      expenses[index] = expense;
      await _saveExpenses(expenses);
    }
  }

  Future<void> deleteExpense(String id) async {
    final expenses = getExpenses();
    expenses.removeWhere((e) => e.id == id);
    await _saveExpenses(expenses);
  }

  List<Expense> getExpensesByVehicle(String vehicleId) {
    return getExpenses()
        .where((e) => e.vehicleId == vehicleId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Get total expenses amount
  double getTotalExpenses() {
    return getExpenses().fold(0.0, (sum, e) => sum + e.amount);
  }
}
