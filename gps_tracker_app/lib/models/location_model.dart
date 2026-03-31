class LocationModel {
  final String deviceId;
  final double latitude;
  final double longitude;
  final double speed;
  final DateTime timestamp;
  final String? id;

  LocationModel({
    required this.deviceId,
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.timestamp,
    this.id,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['_id'],
      deviceId: json['device_id'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      speed: (json['speed'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'device_id': deviceId,
    'latitude': latitude,
    'longitude': longitude,
    'speed': speed,
    'timestamp': timestamp.toIso8601String(),
  };
}
