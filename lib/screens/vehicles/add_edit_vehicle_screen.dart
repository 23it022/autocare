import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/vehicle.dart';
import '../../providers/vehicle_provider.dart';
import '../../utils/constants.dart';
import '../../utils/date_utils.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_text_field.dart';

/// Screen for adding or editing a vehicle.
class AddEditVehicleScreen extends ConsumerStatefulWidget {
  final Vehicle? vehicle; // null = add mode, non-null = edit mode

  const AddEditVehicleScreen({super.key, this.vehicle});

  @override
  ConsumerState<AddEditVehicleScreen> createState() =>
      _AddEditVehicleScreenState();
}

class _AddEditVehicleScreenState extends ConsumerState<AddEditVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _modelController;
  late TextEditingController _plateController;
  String _selectedFuelType = AppConstants.fuelTypes.first;
  DateTime? _lastServiceDate;
  int _selectedColor = AppConstants.vehicleColors.first;

  bool get isEditing => widget.vehicle != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.vehicle?.name ?? '');
    _modelController = TextEditingController(text: widget.vehicle?.model ?? '');
    _plateController =
        TextEditingController(text: widget.vehicle?.numberPlate ?? '');
    if (isEditing) {
      _selectedFuelType = widget.vehicle!.fuelType;
      _lastServiceDate = widget.vehicle!.lastServiceDate;
      _selectedColor = widget.vehicle!.colorValue;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _modelController.dispose();
    _plateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _lastServiceDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        _lastServiceDate = date;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final vehicle = Vehicle(
      id: widget.vehicle?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      model: _modelController.text.trim(),
      numberPlate: _plateController.text.trim().toUpperCase(),
      fuelType: _selectedFuelType,
      lastServiceDate: _lastServiceDate,
      colorValue: _selectedColor,
    );

    if (isEditing) {
      await ref.read(vehicleProvider.notifier).updateVehicle(vehicle);
    } else {
      await ref.read(vehicleProvider.notifier).addVehicle(vehicle);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing ? 'Vehicle updated successfully' : 'Vehicle added successfully',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Vehicle' : 'Add Vehicle'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Color picker
              Text(
                'Vehicle Color',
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
                spacing: 10,
                children: AppConstants.vehicleColors.map((color) {
                  final isSelected = _selectedColor == color;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = color),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Color(color),
                        borderRadius: BorderRadius.circular(12),
                        border: isSelected
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Color(color).withValues(alpha: 0.5),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Vehicle Name
              CustomTextField(
                controller: _nameController,
                label: 'Vehicle Name',
                hint: 'e.g., My Honda City',
                prefixIcon: Icons.directions_car_rounded,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter vehicle name';
                  }
                  return null;
                },
              ),

              // Model
              CustomTextField(
                controller: _modelController,
                label: 'Model',
                hint: 'e.g., Honda City 2023',
                prefixIcon: Icons.info_outline_rounded,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter model';
                  }
                  return null;
                },
              ),

              // Number Plate
              CustomTextField(
                controller: _plateController,
                label: 'Number Plate',
                hint: 'e.g., MH 01 AB 1234',
                prefixIcon: Icons.pin_rounded,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter number plate';
                  }
                  return null;
                },
              ),

              // Fuel Type
              Text(
                'Fuel Type',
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
                children: AppConstants.fuelTypes.map((fuel) {
                  final isSelected = _selectedFuelType == fuel;
                  return ChoiceChip(
                    label: Text(fuel),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedFuelType = fuel);
                      }
                    },
                    selectedColor:
                        AppTheme.primaryPurple.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppTheme.primaryPurple
                          : Theme.of(context).colorScheme.onSurface,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Last Service Date
              CustomTextField(
                controller: TextEditingController(
                  text: _lastServiceDate != null
                      ? AppDateUtils.formatDate(_lastServiceDate!)
                      : '',
                ),
                label: 'Last Service Date (optional)',
                hint: 'Tap to select date',
                prefixIcon: Icons.calendar_today_rounded,
                readOnly: true,
                onTap: _pickDate,
              ),

              const SizedBox(height: 24),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(isEditing ? 'Update Vehicle' : 'Add Vehicle'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
