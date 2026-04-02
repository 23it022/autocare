import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vehicle.dart';
import '../models/service_record.dart';
import '../models/reminder.dart';
import '../models/expense.dart';

/// Seeds the app with a demo account and sample data.
/// Runs only on first launch (checks a flag in SharedPreferences).
class SeedData {
  static const String _seedDoneKey = 'seed_data_done';

  /// Seed demo data if not already done
  static Future<void> seedIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_seedDoneKey) == true) return;

    await _seedDemoAccount(prefs);
    await _seedVehicles(prefs);
    await _seedServiceRecords(prefs);
    await _seedReminders(prefs);
    await _seedExpenses(prefs);

    await prefs.setBool(_seedDoneKey, true);
  }

  /// Create the demo user account
  static Future<void> _seedDemoAccount(SharedPreferences prefs) async {
    final users = [
      {
        'id': 'demo-user-001',
        'name': 'Ravi Kumar',
        'email': 'ravi@autocare.com',
        'password': 'ravi1234',
        'createdAt': DateTime(2026, 1, 15).toIso8601String(),
      },
    ];
    await prefs.setString('registered_users', json.encode(users));
  }

  /// Seed sample vehicles
  static Future<void> _seedVehicles(SharedPreferences prefs) async {
    final vehicles = [
      Vehicle(
        id: 'v1',
        name: 'My Honda City',
        model: 'Honda City 2024 ZX',
        numberPlate: 'GJ 01 AB 1234',
        fuelType: 'Petrol',
        lastServiceDate: DateTime(2026, 2, 15),
        colorValue: 0xFF6C63FF,
      ),
      Vehicle(
        id: 'v2',
        name: 'Office Swift',
        model: 'Maruti Swift VXi 2023',
        numberPlate: 'GJ 05 CD 5678',
        fuelType: 'Petrol',
        lastServiceDate: DateTime(2026, 1, 20),
        colorValue: 0xFF00BFA6,
      ),
      Vehicle(
        id: 'v3',
        name: 'Dad\'s Creta',
        model: 'Hyundai Creta SX(O) 2025',
        numberPlate: 'GJ 03 EF 9012',
        fuelType: 'Diesel',
        lastServiceDate: DateTime(2026, 3, 5),
        colorValue: 0xFFFF6B6B,
      ),
    ];
    final data = json.encode(vehicles.map((v) => v.toJson()).toList());
    await prefs.setString('vehicles', data);
  }

  /// Seed sample service records
  static Future<void> _seedServiceRecords(SharedPreferences prefs) async {
    final records = [
      ServiceRecord(
        id: 'sr1',
        vehicleId: 'v1',
        serviceType: 'Oil Change',
        date: DateTime(2026, 2, 15),
        cost: 2500,
        notes: 'Changed to synthetic oil, filter replaced',
        mileage: 25000,
      ),
      ServiceRecord(
        id: 'sr2',
        vehicleId: 'v1',
        serviceType: 'Tire Rotation',
        date: DateTime(2025, 12, 10),
        cost: 800,
        notes: 'All 4 tires rotated, pressure checked',
        mileage: 22000,
      ),
      ServiceRecord(
        id: 'sr3',
        vehicleId: 'v1',
        serviceType: 'AC Service',
        date: DateTime(2025, 10, 5),
        cost: 3500,
        notes: 'Gas refilled, filter cleaned',
        mileage: 20000,
      ),
      ServiceRecord(
        id: 'sr4',
        vehicleId: 'v2',
        serviceType: 'Full Service',
        date: DateTime(2026, 1, 20),
        cost: 5500,
        notes: 'Complete 20K km service, all fluids replaced',
        mileage: 20000,
      ),
      ServiceRecord(
        id: 'sr5',
        vehicleId: 'v2',
        serviceType: 'Brake Service',
        date: DateTime(2025, 11, 15),
        cost: 4200,
        notes: 'Front brake pads replaced',
        mileage: 18000,
      ),
      ServiceRecord(
        id: 'sr6',
        vehicleId: 'v3',
        serviceType: 'Engine Tune-up',
        date: DateTime(2026, 3, 5),
        cost: 6000,
        notes: 'Diesel filter cleaned, injectors serviced',
        mileage: 35000,
      ),
      ServiceRecord(
        id: 'sr7',
        vehicleId: 'v3',
        serviceType: 'Wheel Alignment',
        date: DateTime(2026, 1, 8),
        cost: 1200,
        notes: 'Front wheel alignment corrected',
        mileage: 33000,
      ),
    ];
    final data = json.encode(records.map((r) => r.toJson()).toList());
    await prefs.setString('service_records', data);
  }

  /// Seed sample reminders
  static Future<void> _seedReminders(SharedPreferences prefs) async {
    final now = DateTime.now();
    final reminders = [
      Reminder(
        id: 'rem1',
        vehicleId: 'v1',
        title: 'Oil Change Due',
        description: 'Next oil change at 30,000 km or by April 2026',
        dueDate: now.add(const Duration(days: 12)),
        intervalDays: 180,
        isActive: true,
        type: ReminderType.oilChange,
      ),
      Reminder(
        id: 'rem2',
        vehicleId: 'v1',
        title: 'Insurance Renewal',
        description: 'Honda City insurance expires soon',
        dueDate: now.add(const Duration(days: 30)),
        intervalDays: 365,
        isActive: true,
        type: ReminderType.insurance,
      ),
      Reminder(
        id: 'rem3',
        vehicleId: 'v2',
        title: 'General Service',
        description: 'Swift - 25K km service due',
        dueDate: now.add(const Duration(days: 5)),
        intervalDays: 90,
        isActive: true,
        type: ReminderType.generalService,
      ),
      Reminder(
        id: 'rem4',
        vehicleId: 'v3',
        title: 'Tire Rotation',
        description: 'Creta tire rotation every 10K km',
        dueDate: now.subtract(const Duration(days: 2)),
        intervalDays: 180,
        isActive: true,
        type: ReminderType.tireRotation,
      ),
      Reminder(
        id: 'rem5',
        vehicleId: 'v2',
        title: 'Brake Inspection',
        description: 'Check brake pads after monsoon',
        dueDate: now.add(const Duration(days: 45)),
        intervalDays: 0,
        isActive: true,
        type: ReminderType.brakeInspection,
      ),
    ];
    final data = json.encode(reminders.map((r) => r.toJson()).toList());
    await prefs.setString('reminders', data);
  }

  /// Seed sample expenses
  static Future<void> _seedExpenses(SharedPreferences prefs) async {
    final expenses = [
      // March 2026
      Expense(id: 'e1', vehicleId: 'v1', category: ExpenseCategory.fuel, amount: 3200, date: DateTime(2026, 3, 28), description: 'Full tank - Indian Oil'),
      Expense(id: 'e2', vehicleId: 'v1', category: ExpenseCategory.fuel, amount: 2800, date: DateTime(2026, 3, 15), description: 'Full tank - HP Petrol'),
      Expense(id: 'e3', vehicleId: 'v3', category: ExpenseCategory.service, amount: 6000, date: DateTime(2026, 3, 5), description: 'Engine tune-up at dealer'),
      Expense(id: 'e4', vehicleId: 'v2', category: ExpenseCategory.parking, amount: 500, date: DateTime(2026, 3, 20), description: 'Monthly office parking'),
      Expense(id: 'e5', vehicleId: 'v1', category: ExpenseCategory.toll, amount: 350, date: DateTime(2026, 3, 10), description: 'Ahmedabad-Vadodara expressway'),

      // February 2026
      Expense(id: 'e6', vehicleId: 'v1', category: ExpenseCategory.service, amount: 2500, date: DateTime(2026, 2, 15), description: 'Oil change at Honda service'),
      Expense(id: 'e7', vehicleId: 'v1', category: ExpenseCategory.fuel, amount: 3100, date: DateTime(2026, 2, 20), description: 'Full tank'),
      Expense(id: 'e8', vehicleId: 'v2', category: ExpenseCategory.fuel, amount: 2500, date: DateTime(2026, 2, 10), description: 'Full tank - Swift'),
      Expense(id: 'e9', vehicleId: 'v3', category: ExpenseCategory.fuel, amount: 4200, date: DateTime(2026, 2, 8), description: 'Diesel full tank'),
      Expense(id: 'e10', vehicleId: 'v2', category: ExpenseCategory.accessories, amount: 1500, date: DateTime(2026, 2, 25), description: 'New floor mats'),

      // January 2026
      Expense(id: 'e11', vehicleId: 'v2', category: ExpenseCategory.service, amount: 5500, date: DateTime(2026, 1, 20), description: '20K km full service'),
      Expense(id: 'e12', vehicleId: 'v3', category: ExpenseCategory.repair, amount: 1200, date: DateTime(2026, 1, 8), description: 'Wheel alignment'),
      Expense(id: 'e13', vehicleId: 'v1', category: ExpenseCategory.insurance, amount: 12000, date: DateTime(2026, 1, 5), description: 'Annual insurance premium'),
      Expense(id: 'e14', vehicleId: 'v1', category: ExpenseCategory.fuel, amount: 2900, date: DateTime(2026, 1, 15), description: 'Full tank'),
      Expense(id: 'e15', vehicleId: 'v3', category: ExpenseCategory.fuel, amount: 4000, date: DateTime(2026, 1, 22), description: 'Diesel refill'),

      // December 2025
      Expense(id: 'e16', vehicleId: 'v1', category: ExpenseCategory.tires, amount: 800, date: DateTime(2025, 12, 10), description: 'Tire rotation'),
      Expense(id: 'e17', vehicleId: 'v2', category: ExpenseCategory.fuel, amount: 2600, date: DateTime(2025, 12, 18), description: 'Fuel refill'),

      // November 2025
      Expense(id: 'e18', vehicleId: 'v2', category: ExpenseCategory.repair, amount: 4200, date: DateTime(2025, 11, 15), description: 'Brake pad replacement'),
    ];
    final data = json.encode(expenses.map((e) => e.toJson()).toList());
    await prefs.setString('expenses', data);
  }
}
