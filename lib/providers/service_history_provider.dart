import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_helper.dart';
import '../models/service_record.dart';
import 'vehicle_provider.dart';

/// State notifier for service history management
class ServiceHistoryNotifier extends StateNotifier<List<ServiceRecord>> {
  final DatabaseHelper _db;

  ServiceHistoryNotifier(this._db) : super([]) {
    loadRecords();
  }

  /// Load all service records from database
  void loadRecords() {
    state = _db.getServiceRecords()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Add a new service record
  Future<void> addRecord(ServiceRecord record) async {
    await _db.addServiceRecord(record);
    loadRecords();
  }

  /// Update an existing service record
  Future<void> updateRecord(ServiceRecord record) async {
    await _db.updateServiceRecord(record);
    loadRecords();
  }

  /// Delete a service record
  Future<void> deleteRecord(String id) async {
    await _db.deleteServiceRecord(id);
    loadRecords();
  }

  /// Get records for a specific vehicle
  List<ServiceRecord> getRecordsByVehicle(String vehicleId) {
    return state.where((r) => r.vehicleId == vehicleId).toList();
  }

  /// Search records by service type or notes
  List<ServiceRecord> searchRecords(String query) {
    final lowerQuery = query.toLowerCase();
    return state.where((r) =>
        r.serviceType.toLowerCase().contains(lowerQuery) ||
        r.notes.toLowerCase().contains(lowerQuery)).toList();
  }
}

/// Provider for service history notifier
final serviceHistoryProvider =
    StateNotifierProvider<ServiceHistoryNotifier, List<ServiceRecord>>((ref) {
  final db = ref.watch(databaseProvider);
  return ServiceHistoryNotifier(db);
});
