import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/geofence_config.dart';

class Office {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double radius;
  final List<String> allowedIPs;
  final bool isRemote;

  const Office({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.radius = GeofenceConfig.defaultRadiusMeters,
    this.allowedIPs = const [],
    this.isRemote = false,
  });

  factory Office.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Office(
      id: doc.id,
      name: data['name'] as String? ?? '',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      // Handle both 'radius' and 'range' field names (legacy compatibility)
      radius: (data['radius'] as num?)?.toDouble() ??
          (data['range'] as num?)?.toDouble() ??
          GeofenceConfig.defaultRadiusMeters,
      allowedIPs: (data['allowedIPs'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isRemote: data['isRemote'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'radius': radius,
        'allowedIPs': allowedIPs,
        'isRemote': isRemote,
      };
}
