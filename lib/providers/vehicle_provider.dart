import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_helper.dart';
import '../models/vehicle.dart';

/// Provider for the database helper singleton
final databaseProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

/// State notifier for vehicle management
class VehicleNotifier extends StateNotifier<List<Vehicle>> {
  final DatabaseHelper _db;

  VehicleNotifier(this._db) : super([]) {
    loadVehicles();
  }

  /// Load all vehicles from database
  void loadVehicles() {
    state = _db.getVehicles();
  }

  /// Add a new vehicle
  Future<void> addVehicle(Vehicle vehicle) async {
    await _db.addVehicle(vehicle);
    loadVehicles();
  }

  /// Update an existing vehicle
  Future<void> updateVehicle(Vehicle vehicle) async {
    await _db.updateVehicle(vehicle);
    loadVehicles();
  }

  /// Delete a vehicle
  Future<void> deleteVehicle(String id) async {
    await _db.deleteVehicle(id);
    loadVehicles();
  }

  /// Get a vehicle by ID
  Vehicle? getVehicleById(String id) {
    try {
      return state.firstWhere((v) => v.id == id);
    } catch (_) {
      return null;
    }
  }
}

/// Provider for the vehicle notifier
final vehicleProvider =
    StateNotifierProvider<VehicleNotifier, List<Vehicle>>((ref) {
  final db = ref.watch(databaseProvider);
  return VehicleNotifier(db);
});
