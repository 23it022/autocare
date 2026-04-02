/// Vehicle model representing a user's vehicle.
/// Supports JSON serialization for local storage.
class Vehicle {
  final String id;
  final String name;
  final String model;
  final String numberPlate;
  final String fuelType;
  final DateTime? lastServiceDate;
  final int colorValue; // Material color value for vehicle avatar

  Vehicle({
    required this.id,
    required this.name,
    required this.model,
    required this.numberPlate,
    required this.fuelType,
    this.lastServiceDate,
    this.colorValue = 0xFF6C63FF,
  });

  /// Create a copy with optional field overrides
  Vehicle copyWith({
    String? id,
    String? name,
    String? model,
    String? numberPlate,
    String? fuelType,
    DateTime? lastServiceDate,
    int? colorValue,
  }) {
    return Vehicle(
      id: id ?? this.id,
      name: name ?? this.name,
      model: model ?? this.model,
      numberPlate: numberPlate ?? this.numberPlate,
      fuelType: fuelType ?? this.fuelType,
      lastServiceDate: lastServiceDate ?? this.lastServiceDate,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  /// Convert to JSON map for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'model': model,
      'numberPlate': numberPlate,
      'fuelType': fuelType,
      'lastServiceDate': lastServiceDate?.toIso8601String(),
      'colorValue': colorValue,
    };
  }

  /// Create from JSON map
  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      name: json['name'] as String,
      model: json['model'] as String,
      numberPlate: json['numberPlate'] as String,
      fuelType: json['fuelType'] as String,
      lastServiceDate: json['lastServiceDate'] != null
          ? DateTime.parse(json['lastServiceDate'] as String)
          : null,
      colorValue: json['colorValue'] as int? ?? 0xFF6C63FF,
    );
  }
}
