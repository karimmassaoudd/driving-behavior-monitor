import 'package:flutter_test/flutter_test.dart';
import 'package:driving_behavior_monitor/main.dart';
import 'package:driving_behavior_monitor/models/driving_session.dart';
import 'package:driving_behavior_monitor/services/movement_detector.dart';
import 'package:driving_behavior_monitor/services/session_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Home screen shows the start session button', (tester) async {
    await tester.pumpWidget(const DrivingBehaviorApp());
    expect(find.text('Start driving session'), findsOneWidget);
    expect(find.textContaining('receives phone sensor readings'), findsOneWidget);
  });

  test('turn detector counts threshold crossings after its cooldown', () {
    final detector = MovementDetector();
    final startedAt = DateTime(2026, 1, 1, 12);

    detector.addGyroscopeReading(x: 4, y: 0, z: 0, timestamp: startedAt);
    detector.addGyroscopeReading(
      x: 4,
      y: 0,
      z: 0,
      timestamp: startedAt.add(const Duration(seconds: 1)),
    );
    for (var i = 0; i < 20; i++) {
      detector.addGyroscopeReading(x: 0, y: 0, z: 0, timestamp: startedAt.add(const Duration(seconds: 2)));
    }
    detector.addGyroscopeReading(
      x: 4,
      y: 0,
      z: 0,
      timestamp: startedAt.add(const Duration(seconds: 3)),
    );

    expect(detector.turningEvents, 2);
    expect(detector.turnTimestamps, [startedAt, startedAt.add(const Duration(seconds: 3))]);

    detector.reset();
    expect(detector.turningEvents, 0);
  });

  test('session history saves and reloads a completed session', () async {
    SharedPreferences.setMockInitialValues({});
    final session = DrivingSession(
      id: 'test-session',
      startedAt: DateTime(2026, 1, 1, 12),
      duration: const Duration(seconds: 75),
      turningEvents: 2,
      turnTimestamps: [DateTime(2026, 1, 1, 12, 0, 20)],
      locations: [LocationPoint(latitude: 51.4, longitude: 5.4, time: DateTime(2026, 1, 1, 12, 0, 20), accuracy: 10)],
    );

    await SessionStorage().saveSession(session);
    final sessions = await SessionStorage().loadSessions();

    expect(sessions, hasLength(1));
    expect(sessions.single.id, session.id);
    expect(sessions.single.duration, session.duration);
    expect(sessions.single.turningEvents, 2);
    expect(sessions.single.turnTimestamps, session.turnTimestamps);
    expect(sessions.single.locations.single.latitude, 51.4);
    expect(sessions.single.locations.single.time, session.locations.single.time);
    expect(sessions.single.locationNear(DateTime(2026, 1, 1, 12, 0, 25)), isNotNull);
    expect(sessions.single.locationNear(DateTime(2026, 1, 1, 12, 1)), isNull);
  });
}
