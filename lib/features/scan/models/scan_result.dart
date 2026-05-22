import 'package:equatable/equatable.dart';

enum CropHealth { healthy, drought, disease, unknown }

class ScanResult extends Equatable {
  final String id;
  final String cropType;
  final CropHealth health;
  final double healthScore;
  final double ndviIndex;
  final String issue;
  final String recommendation;
  final double latitude;
  final double longitude;
  final String imagePath;
  final DateTime scannedAt;

  const ScanResult({
    required this.id,
    required this.cropType,
    required this.health,
    required this.healthScore,
    required this.ndviIndex,
    required this.issue,
    required this.recommendation,
    required this.latitude,
    required this.longitude,
    required this.imagePath,
    required this.scannedAt,
  });

  String get healthLabel {
    switch (health) {
      case CropHealth.healthy:
        return 'Healthy';
      case CropHealth.drought:
        return 'Drought Risk';
      case CropHealth.disease:
        return 'Disease Detected';
      case CropHealth.unknown:
        return 'Unknown';
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'cropType': cropType,
    'health': health.name,
    'healthScore': healthScore,
    'ndviIndex': ndviIndex,
    'issue': issue,
    'recommendation': recommendation,
    'latitude': latitude,
    'longitude': longitude,
    'imagePath': imagePath,
    'scannedAt': scannedAt.toIso8601String(),
  };

  factory ScanResult.fromJson(Map<String, dynamic> json) => ScanResult(
    id: json['id'],
    cropType: json['cropType'],
    health: CropHealth.values.byName(json['health']),
    healthScore: json['healthScore'].toDouble(),
    ndviIndex: json['ndviIndex'].toDouble(),
    issue: json['issue'],
    recommendation: json['recommendation'],
    latitude: json['latitude'].toDouble(),
    longitude: json['longitude'].toDouble(),
    imagePath: json['imagePath'],
    scannedAt: DateTime.parse(json['scannedAt']),
  );

  @override
  List<Object?> get props => [id, cropType, health, healthScore, scannedAt];
}