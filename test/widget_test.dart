import 'package:flutter_test/flutter_test.dart';
import 'dart:convert';
import 'dart:io';
import 'package:driving_behavior_monitor/main.dart';
import 'package:driving_behavior_monitor/models/driving_session.dart';
import 'package:driving_behavior_monitor/services/movement_detector.dart';
import 'package:driving_behavior_monitor/services/session_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<SessionStorage> testStorage() async {
  sqfliteFfiInit();
  final directory = await Directory.systemTemp.createTemp('driving_session_test_');
  return SessionStorage(factory: databaseFactoryFfi, databasePath: '${directory.path}/history.db');
}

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

    final storage = await testStorage();
    await storage.saveSession(session);
    final sessions = await storage.loadSessions();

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

  test('deleting a session preserves other saved sessions', () async {
    SharedPreferences.setMockInitialValues({});
    final first = DrivingSession(id: 'first', startedAt: DateTime(2026, 1, 1), duration: const Duration(seconds: 10), turningEvents: 1);
    final second = DrivingSession(id: 'second', startedAt: DateTime(2026, 1, 2), duration: const Duration(seconds: 20), turningEvents: 0);
    final storage = await testStorage();
    await storage.saveSession(first);
    await storage.saveSession(second);
    await storage.deleteSession('first');
    final remaining = await storage.loadSessions();
    expect(remaining.map((session) => session.id), ['second']);
  });

  test('legacy sessions migrate once and deleted sessions do not return', () async {
    final old = DrivingSession(id: 'legacy', startedAt: DateTime(2026, 1, 1), duration: const Duration(minutes: 2), turningEvents: 1);
    final encoded = jsonEncode(old.toJson());
    SharedPreferences.setMockInitialValues({'recorded_sessions': [encoded]});
    final storage = await testStorage();
    expect((await storage.loadSessions()).single.id, 'legacy');
    await storage.deleteSession('legacy');
    expect(await storage.loadSessions(), isEmpty);
    expect((await SharedPreferences.getInstance()).getStringList('recorded_sessions'), isEmpty);
  });
}
