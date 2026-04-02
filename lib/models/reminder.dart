/// Reminder types for different maintenance schedules
enum ReminderType {
  oilChange,
  insurance,
  generalService,
  tireRotation,
  brakeInspection,
  custom,
}

/// Extension to get display names for reminder types
extension ReminderTypeExtension on ReminderType {
  String get displayName {
    switch (this) {
      case ReminderType.oilChange:
        return 'Oil Change';
      case ReminderType.insurance:
        return 'Insurance Renewal';
      case ReminderType.generalService:
        return 'General Service';
      case ReminderType.tireRotation:
        return 'Tire Rotation';
      case ReminderType.brakeInspection:
        return 'Brake Inspection';
      case ReminderType.custom:
        return 'Custom';
    }
  }

  String get icon {
    switch (this) {
      case ReminderType.oilChange:
        return '🛢️';
      case ReminderType.insurance:
        return '📋';
      case ReminderType.generalService:
        return '🔧';
      case ReminderType.tireRotation:
        return '🔄';
      case ReminderType.brakeInspection:
        return '🛑';
      case ReminderType.custom:
        return '⚙️';
    }
  }
}

/// Reminder model for service scheduling and notifications
class Reminder {
  final String id;
  final String vehicleId;
  final String title;
  final String description;
  final DateTime dueDate;
  final int intervalDays; // 0 = one-time
  final bool isActive;
  final ReminderType type;

  Reminder({
    required this.id,
    required this.vehicleId,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.intervalDays = 0,
    this.isActive = true,
    this.type = ReminderType.custom,
  });

  /// Check if the reminder is overdue
  bool get isOverdue => dueDate.isBefore(DateTime.now());

  /// Days remaining until due
  int get daysRemaining => dueDate.difference(DateTime.now()).inDays;

  Reminder copyWith({
    String? id,
    String? vehicleId,
    String? title,
    String? description,
    DateTime? dueDate,
    int? intervalDays,
    bool? isActive,
    ReminderType? type,
  }) {
    return Reminder(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      intervalDays: intervalDays ?? this.intervalDays,
      isActive: isActive ?? this.isActive,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'intervalDays': intervalDays,
      'isActive': isActive,
      'type': type.index,
    };
  }

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as String,
      vehicleId: json['vehicleId'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      dueDate: DateTime.parse(json['dueDate'] as String),
      intervalDays: json['intervalDays'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      type: ReminderType.values[json['type'] as int? ?? 5],
    );
  }
}
