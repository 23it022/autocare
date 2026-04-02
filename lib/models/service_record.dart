/// ServiceRecord model for logging past vehicle services.
class ServiceRecord {
  final String id;
  final String vehicleId;
  final String serviceType;
  final DateTime date;
  final double cost;
  final String notes;
  final int? mileage;

  ServiceRecord({
    required this.id,
    required this.vehicleId,
    required this.serviceType,
    required this.date,
    required this.cost,
    this.notes = '',
    this.mileage,
  });

  ServiceRecord copyWith({
    String? id,
    String? vehicleId,
    String? serviceType,
    DateTime? date,
    double? cost,
    String? notes,
    int? mileage,
  }) {
    return ServiceRecord(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      serviceType: serviceType ?? this.serviceType,
      date: date ?? this.date,
      cost: cost ?? this.cost,
      notes: notes ?? this.notes,
      mileage: mileage ?? this.mileage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'serviceType': serviceType,
      'date': date.toIso8601String(),
      'cost': cost,
      'notes': notes,
      'mileage': mileage,
    };
  }

  factory ServiceRecord.fromJson(Map<String, dynamic> json) {
    return ServiceRecord(
      id: json['id'] as String,
      vehicleId: json['vehicleId'] as String,
      serviceType: json['serviceType'] as String,
      date: DateTime.parse(json['date'] as String),
      cost: (json['cost'] as num).toDouble(),
      notes: json['notes'] as String? ?? '',
      mileage: json['mileage'] as int?,
    );
  }
}
