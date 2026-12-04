class LocationPoint {
  const LocationPoint({required this.latitude, required this.longitude, required this.time, required this.accuracy});
  final double latitude, longitude, accuracy;
  final DateTime time;
  Map<String, Object> toJson() => {'latitude': latitude, 'longitude': longitude, 'time': time.toIso8601String(), 'accuracy': accuracy};
  factory LocationPoint.fromJson(Map<String, dynamic> json) => LocationPoint(latitude: (json['latitude'] as num).toDouble(), longitude: (json['longitude'] as num).toDouble(), time: DateTime.parse(json['time'] as String), accuracy: (json['accuracy'] as num).toDouble());
}

class DrivingSession {
  const DrivingSession({
    required this.id,
    required this.startedAt,
    required this.duration,
    required this.turningEvents,
    this.accelerationEvents,
    this.brakingEvents,
    this.turnTimestamps,
    this.locations = const [],
    this.videoPath,
  });

  final String id;
  final DateTime startedAt;
  final Duration duration;
  final int turningEvents;
  final int? accelerationEvents;
  final int? brakingEvents;
  final List<DateTime>? turnTimestamps;
  final List<LocationPoint> locations;
  final String? videoPath;

  String get name => 'Session ${startedAt.day}-${startedAt.month}';

  LocationPoint? locationNear(DateTime time) {
    final candidates = locations.where((point) => point.accuracy > 0 && point.accuracy <= 50 && point.time.difference(time).abs() <= const Duration(seconds: 10)).toList()
      ..sort((a, b) => a.time.difference(time).abs().compareTo(b.time.difference(time).abs()));
    return candidates.isEmpty ? null : candidates.first;
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'startedAt': startedAt.toIso8601String(),
        'durationSeconds': duration.inSeconds,
        'turningEvents': turningEvents,
        'accelerationEvents': accelerationEvents,
        'brakingEvents': brakingEvents,
        'turnTimestamps': turnTimestamps?.map((t) => t.toIso8601String()).toList(),
        'locations': locations.map((p) => p.toJson()).toList(),
        'videoPath': videoPath,
      };

  factory DrivingSession.fromJson(Map<String, dynamic> json) => DrivingSession(
        id: json['id'] as String,
        startedAt: DateTime.parse(json['startedAt'] as String),
        duration: Duration(seconds: json['durationSeconds'] as int),
        turningEvents: json['turningEvents'] as int? ?? 0,
        accelerationEvents: json['accelerationEvents'] as int?,
        brakingEvents: json['brakingEvents'] as int?,
        turnTimestamps: (json['turnTimestamps'] as List<dynamic>?)
            ?.map((value) => DateTime.parse(value as String)).toList(),
        locations: (json['locations'] as List<dynamic>? ?? []).map((p) => LocationPoint.fromJson(p as Map<String, dynamic>)).toList(),
        videoPath: json['videoPath'] as String?,
      );
}
