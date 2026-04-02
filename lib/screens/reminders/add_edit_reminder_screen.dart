import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/reminder.dart';
import '../../providers/reminder_provider.dart';
import '../../providers/vehicle_provider.dart';
import '../../utils/constants.dart';
import '../../utils/date_utils.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_text_field.dart';

/// Screen for adding or editing a reminder.
class AddEditReminderScreen extends ConsumerStatefulWidget {
  final String vehicleId;
  final Reminder? reminder;

  const AddEditReminderScreen({
    super.key,
    required this.vehicleId,
    this.reminder,
  });

  @override
  ConsumerState<AddEditReminderScreen> createState() =>
      _AddEditReminderScreenState();
}

class _AddEditReminderScreenState extends ConsumerState<AddEditReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late String _selectedVehicleId;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  ReminderType _selectedType = ReminderType.generalService;
  String _selectedInterval = 'One-time';

  bool get isEditing => widget.reminder != null;

  @override
  void initState() {
    super.initState();
    _selectedVehicleId = widget.vehicleId;
    _titleController =
        TextEditingController(text: widget.reminder?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.reminder?.description ?? '');

    if (isEditing) {
      _dueDate = widget.reminder!.dueDate;
      _selectedType = widget.reminder!.type;
      _selectedVehicleId = widget.reminder!.vehicleId;
      // Map interval days back to label
      final intervalDays = widget.reminder!.intervalDays;
      _selectedInterval = AppConstants.reminderIntervals.entries
              .firstWhere(
                (e) => e.value == intervalDays,
                orElse: () => const MapEntry('One-time', 0),
              )
              .key;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (date != null) {
      setState(() => _dueDate = date);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final reminder = Reminder(
      id: widget.reminder?.id ?? const Uuid().v4(),
      vehicleId: _selectedVehicleId,
      title: _titleController.text.trim().isEmpty
          ? _selectedType.displayName
          : _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueDate: _dueDate,
      intervalDays: AppConstants.reminderIntervals[_selectedInterval] ?? 0,
      isActive: widget.reminder?.isActive ?? true,
      type: _selectedType,
    );

    if (isEditing) {
      await ref.read(reminderProvider.notifier).updateReminder(reminder);
    } else {
      await ref.read(reminderProvider.notifier).addReminder(reminder);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Reminder updated'
                : 'Reminder created',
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
        title: Text(isEditing ? 'Edit Reminder' : 'New Reminder'),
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

              // Reminder Type
              Text(
                'Reminder Type',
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
                children: ReminderType.values.map((type) {
                  final isSelected = _selectedType == type;
                  return ChoiceChip(
                    label: Text('${type.icon} ${type.displayName}'),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedType = type;
                          if (_titleController.text.isEmpty) {
                            _titleController.text = type.displayName;
                          }
                        });
                      }
                    },
                    selectedColor:
                        AppTheme.primaryPurple.withValues(alpha: 0.2),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Title
              CustomTextField(
                controller: _titleController,
                label: 'Title',
                hint: 'e.g., Oil Change Due',
                prefixIcon: Icons.title_rounded,
                validator: (value) => null, // optional - uses type name
              ),

              // Description
              CustomTextField(
                controller: _descriptionController,
                label: 'Description (optional)',
                hint: 'Additional notes...',
                prefixIcon: Icons.notes_rounded,
                maxLines: 2,
              ),

              // Due Date
              CustomTextField(
                controller: TextEditingController(
                  text: AppDateUtils.formatDate(_dueDate),
                ),
                label: 'Due Date',
                prefixIcon: Icons.calendar_today_rounded,
                readOnly: true,
                onTap: _pickDate,
              ),

              // Interval
              Text(
                'Repeat Interval',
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
                children: AppConstants.reminderIntervals.keys.map((interval) {
                  final isSelected = _selectedInterval == interval;
                  return ChoiceChip(
                    label: Text(interval),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedInterval = interval);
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

              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(isEditing ? 'Update Reminder' : 'Create Reminder'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
