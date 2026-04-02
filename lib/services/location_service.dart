import '../models/service_center.dart';

/// Service for providing nearby service center data.
/// Uses mock data for web platform demonstration.
class LocationService {
  /// Get mock nearby service centers
  static List<ServiceCenter> getNearbyServiceCenters() {
    return [
      ServiceCenter(
        id: '1',
        name: 'AutoPro Service Center',
        address: '123 Main Street, Downtown',
        latitude: 12.9716,
        longitude: 77.5946,
        rating: 4.5,
        phone: '+91 98765 43210',
        isOpen: true,
        type: 'dealer',
        services: ['Oil Change', 'Brake Service', 'Engine Tune-up', 'AC Service'],
      ),
      ServiceCenter(
        id: '2',
        name: 'QuickFix Garage',
        address: '456 Park Avenue, Midtown',
        latitude: 12.9815,
        longitude: 77.6094,
        rating: 4.2,
        phone: '+91 98765 43211',
        isOpen: true,
        type: 'garage',
        services: ['General Repair', 'Tire Change', 'Battery Replacement'],
      ),
      ServiceCenter(
        id: '3',
        name: 'SpeedWheels Workshop',
        address: '789 Industrial Road, East Zone',
        latitude: 12.9551,
        longitude: 77.6269,
        rating: 4.7,
        phone: '+91 98765 43212',
        isOpen: false,
        type: 'workshop',
        services: ['Performance Tuning', 'Custom Modifications', 'Detailing'],
      ),
      ServiceCenter(
        id: '4',
        name: 'GreenDrive EV Center',
        address: '321 Tech Park, Silicon Valley',
        latitude: 12.9352,
        longitude: 77.6245,
        rating: 4.8,
        phone: '+91 98765 43213',
        isOpen: true,
        type: 'dealer',
        services: ['EV Battery Check', 'Software Update', 'Range Optimization'],
      ),
      ServiceCenter(
        id: '5',
        name: 'RoadKing Tire Shop',
        address: '654 Highway Junction, North Gate',
        latitude: 12.9901,
        longitude: 77.5800,
        rating: 4.0,
        phone: '+91 98765 43214',
        isOpen: true,
        type: 'garage',
        services: ['Tire Replacement', 'Wheel Alignment', 'Balancing'],
      ),
      ServiceCenter(
        id: '6',
        name: 'Premium Auto Spa',
        address: '987 Lake View Road, West End',
        latitude: 12.9650,
        longitude: 77.5710,
        rating: 4.6,
        phone: '+91 98765 43215',
        isOpen: true,
        type: 'workshop',
        services: ['Full Detailing', 'Paint Protection', 'Interior Cleaning', 'Ceramic Coating'],
      ),
    ];
  }
}
