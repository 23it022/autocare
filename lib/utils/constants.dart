// App-wide constants for AutoCare

/// Application-wide constants
class AppConstants {
  // App info
  static const String appName = 'AutoCare';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Vehicle Service Tracker';

  // Fuel types
  static const List<String> fuelTypes = [
    'Petrol',
    'Diesel',
    'Electric',
    'Hybrid',
    'CNG',
    'LPG',
  ];

  // Service types
  static const List<String> serviceTypes = [
    'Oil Change',
    'Brake Service',
    'Tire Rotation',
    'Engine Tune-up',
    'AC Service',
    'Battery Replacement',
    'Transmission Service',
    'Wheel Alignment',
    'Full Service',
    'Inspection',
    'Other',
  ];

  // Vehicle avatar colors
  static const List<int> vehicleColors = [
    0xFF6C63FF, // Purple
    0xFF00BFA6, // Teal
    0xFFFF6B6B, // Red
    0xFFFFBE0B, // Yellow
    0xFF3A86FF, // Blue
    0xFFFF006E, // Pink
    0xFF8338EC, // Violet
    0xFFFB5607, // Orange
  ];

  // Reminder intervals (in days)
  static const Map<String, int> reminderIntervals = {
    'One-time': 0,
    'Weekly': 7,
    'Monthly': 30,
    'Quarterly': 90,
    'Half-yearly': 180,
    'Yearly': 365,
  };
}
