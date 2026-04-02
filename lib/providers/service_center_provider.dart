import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/service_center.dart';
import '../services/location_service.dart';

/// Provider for nearby service centers (mock data)
final serviceCenterProvider = Provider<List<ServiceCenter>>((ref) {
  return LocationService.getNearbyServiceCenters();
});

/// Provider for filtering service centers by type
final serviceCenterFilterProvider = StateProvider<String>((ref) => 'all');

/// Filtered service centers based on selected filter
final filteredServiceCentersProvider = Provider<List<ServiceCenter>>((ref) {
  final centers = ref.watch(serviceCenterProvider);
  final filter = ref.watch(serviceCenterFilterProvider);

  if (filter == 'all') return centers;
  if (filter == 'open') return centers.where((c) => c.isOpen).toList();
  return centers.where((c) => c.type == filter).toList();
});
