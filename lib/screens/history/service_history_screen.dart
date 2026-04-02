import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/service_history_provider.dart';
import '../../providers/vehicle_provider.dart';
import '../../widgets/service_record_tile.dart';
import '../../widgets/empty_state.dart';
import 'add_service_record_screen.dart';

/// Screen displaying service history with search and filter.
class ServiceHistoryScreen extends ConsumerStatefulWidget {
  const ServiceHistoryScreen({super.key});

  @override
  ConsumerState<ServiceHistoryScreen> createState() =>
      _ServiceHistoryScreenState();
}

class _ServiceHistoryScreenState extends ConsumerState<ServiceHistoryScreen> {
  String _searchQuery = '';
  String? _selectedVehicleId;

  @override
  Widget build(BuildContext context) {
    final allRecords = ref.watch(serviceHistoryProvider);
    final vehicles = ref.watch(vehicleProvider);

    // Apply filters
    var filteredRecords = allRecords;
    if (_selectedVehicleId != null) {
      filteredRecords = filteredRecords
          .where((r) => r.vehicleId == _selectedVehicleId)
          .toList();
    }
    if (_searchQuery.isNotEmpty) {
      filteredRecords = filteredRecords
          .where((r) =>
              r.serviceType
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              r.notes.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service History'),
        actions: [
          if (allRecords.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .secondary
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${filteredRecords.length}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter bar
          if (allRecords.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  // Search bar
                  TextField(
                    onChanged: (value) =>
                        setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search by service type or notes...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () =>
                                  setState(() => _searchQuery = ''),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Vehicle filter chips
                  if (vehicles.length > 1)
                    SizedBox(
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
                                  onSelected: (_) => setState(
                                      () => _selectedVehicleId = v.id),
                                ),
                              )),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

          // Records list
          Expanded(
            child: filteredRecords.isEmpty
                ? EmptyState(
                    icon: Icons.history_rounded,
                    title: allRecords.isEmpty
                        ? 'No service records yet'
                        : 'No matching records',
                    subtitle: allRecords.isEmpty
                        ? 'Log your first service'
                        : 'Try a different search query',
                    actionLabel:
                        allRecords.isEmpty && vehicles.isNotEmpty
                            ? 'Log Service'
                            : null,
                    onAction: allRecords.isEmpty && vehicles.isNotEmpty
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddServiceRecordScreen(
                                  vehicleId: vehicles.first.id,
                                ),
                              ),
                            )
                        : null,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredRecords.length,
                    itemBuilder: (context, index) {
                      final record = filteredRecords[index];
                      final vehicle = ref
                          .read(vehicleProvider.notifier)
                          .getVehicleById(record.vehicleId);
                      return ServiceRecordTile(
                        record: record,
                        vehicleName: vehicle?.name,
                        onDelete: () {
                          ref
                              .read(serviceHistoryProvider.notifier)
                              .deleteRecord(record.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Service record deleted')),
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
                  builder: (_) => AddServiceRecordScreen(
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
