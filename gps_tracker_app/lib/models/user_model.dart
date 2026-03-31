class UserModel {
  final String? id;
  final String name;
  final String deviceId;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.deviceId,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id']?.toString(),
      name: json['name'] ?? 'Unknown',
      deviceId: json['device_id'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'name': name,
    'device_id': deviceId,
    'created_at': createdAt.toIso8601String(),
  };
}
