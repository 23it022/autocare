/// ServiceCenter model for nearby workshop/garage data.
/// Uses mock data since Google Maps native plugin isn't web-compatible.
class ServiceCenter {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double rating;
  final String phone;
  final bool isOpen;
  final String type; // garage, workshop, dealer
  final List<String> services;

  ServiceCenter({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.phone,
    required this.isOpen,
    this.type = 'garage',
    this.services = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'phone': phone,
      'isOpen': isOpen,
      'type': type,
      'services': services,
    };
  }

  factory ServiceCenter.fromJson(Map<String, dynamic> json) {
    return ServiceCenter(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      phone: json['phone'] as String,
      isOpen: json['isOpen'] as bool,
      type: json['type'] as String? ?? 'garage',
      services: (json['services'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}
