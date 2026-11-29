class DrivingSession {
  const DrivingSession({
    required this.id,
    required this.startedAt,
    required this.duration,
    required this.turningEvents,
    this.accelerationEvents,
    this.brakingEvents,
  });

  final String id;
  final DateTime startedAt;
  final Duration duration;
  final int turningEvents;
  final int? accelerationEvents;
  final int? brakingEvents;

  String get name => 'Session ${startedAt.day}-${startedAt.month}';

  Map<String, Object?> toJson() => {
        'id': id,
        'startedAt': startedAt.toIso8601String(),
        'durationSeconds': duration.inSeconds,
        'turningEvents': turningEvents,
        'accelerationEvents': accelerationEvents,
        'brakingEvents': brakingEvents,
      };

  factory DrivingSession.fromJson(Map<String, dynamic> json) => DrivingSession(
        id: json['id'] as String,
        startedAt: DateTime.parse(json['startedAt'] as String),
        duration: Duration(seconds: json['durationSeconds'] as int),
        turningEvents: json['turningEvents'] as int? ?? 0,
        accelerationEvents: json['accelerationEvents'] as int?,
        brakingEvents: json['brakingEvents'] as int?,
      );
}
