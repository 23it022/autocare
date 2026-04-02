import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/service_record.dart';
import '../../providers/service_history_provider.dart';
import '../../providers/vehicle_provider.dart';
import '../../utils/constants.dart';
import '../../utils/date_utils.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_text_field.dart';

/// Screen for adding a new service record.
class AddServiceRecordScreen extends ConsumerStatefulWidget {
  final String vehicleId;
  final ServiceRecord? record;

  const AddServiceRecordScreen({
    super.key,
    required this.vehicleId,
    this.record,
  });

  @override
  ConsumerState<AddServiceRecordScreen> createState() =>
      _AddServiceRecordScreenState();
}

class _AddServiceRecordScreenState
    extends ConsumerState<AddServiceRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _costController;
  late TextEditingController _notesController;
  late TextEditingController _mileageController;
  late String _selectedVehicleId;
  String _selectedServiceType = AppConstants.serviceTypes.first;
  DateTime _serviceDate = DateTime.now();

  bool get isEditing => widget.record != null;

  @override
  void initState() {
    super.initState();
    _selectedVehicleId = widget.vehicleId;
    _costController = TextEditingController(
      text: widget.record?.cost.toString() ?? '',
    );
    _notesController = TextEditingController(
      text: widget.record?.notes ?? '',
    );
    _mileageController = TextEditingController(
      text: widget.record?.mileage?.toString() ?? '',
    );

    if (isEditing) {
      _selectedServiceType = widget.record!.serviceType;
      _serviceDate = widget.record!.date;
      _selectedVehicleId = widget.record!.vehicleId;
    }
  }

  @override
  void dispose() {
    _costController.dispose();
    _notesController.dispose();
    _mileageController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _serviceDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _serviceDate = date);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final record = ServiceRecord(
      id: widget.record?.id ?? const Uuid().v4(),
      vehicleId: _selectedVehicleId,
      serviceType: _selectedServiceType,
      date: _serviceDate,
      cost: double.tryParse(_costController.text) ?? 0,
      notes: _notesController.text.trim(),
      mileage: int.tryParse(_mileageController.text),
    );

    if (isEditing) {
      await ref.read(serviceHistoryProvider.notifier).updateRecord(record);
    } else {
      await ref.read(serviceHistoryProvider.notifier).addRecord(record);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing ? 'Service record updated' : 'Service record added',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = ref.watch(vehicleProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Service Record' : 'Log Service'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vehicle selector
              if (vehicles.length > 1) ...[
                Text(
                  'Vehicle',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedVehicleId,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.directions_car_rounded, size: 20),
                  ),
                  items: vehicles
                      .map((v) => DropdownMenuItem(
                            value: v.id,
                            child: Text(v.name),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedVehicleId = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],

              // Service Type
              Text(
                'Service Type',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.serviceTypes.map((type) {
                  final isSelected = _selectedServiceType == type;
                  return ChoiceChip(
                    label: Text(type),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedServiceType = type);
                      }
                    },
                    selectedColor:
                        AppTheme.accentTeal.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppTheme.accentTeal
                          : Theme.of(context).colorScheme.onSurface,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Date
              CustomTextField(
                controller: TextEditingController(
                  text: AppDateUtils.formatDate(_serviceDate),
                ),
                label: 'Service Date',
                prefixIcon: Icons.calendar_today_rounded,
                readOnly: true,
                onTap: _pickDate,
              ),

              // Cost
              CustomTextField(
                controller: _costController,
                label: 'Cost (₹)',
                hint: 'e.g., 2500',
                prefixIcon: Icons.currency_rupee_rounded,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (double.tryParse(value) == null) {
                      return 'Please enter a valid amount';
                    }
                  }
                  return null;
                },
              ),

              // Mileage
              CustomTextField(
                controller: _mileageController,
                label: 'Mileage (km) - optional',
                hint: 'e.g., 45000',
                prefixIcon: Icons.speed_rounded,
                keyboardType: TextInputType.number,
              ),

              // Notes
              CustomTextField(
                controller: _notesController,
                label: 'Notes (optional)',
                hint: 'Any additional details...',
                prefixIcon: Icons.notes_rounded,
                maxLines: 3,
              ),

              const SizedBox(height: 16),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(
                    isEditing ? 'Update Record' : 'Log Service',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
