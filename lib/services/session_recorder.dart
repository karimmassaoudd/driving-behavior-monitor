import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import '../models/driving_session.dart';
import 'movement_detector.dart';

class SessionRecorder {
  final MovementDetector _detector = MovementDetector();
  final Stopwatch _stopwatch = Stopwatch();
  StreamSubscription<UserAccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  DateTime? _startedAt;
  bool _receivedAccelerometer = false;
  bool _receivedGyroscope = false;
  String? errorMessage;

  Duration get elapsed => _stopwatch.elapsed;
  int get turningEvents => _detector.turningEvents;
  bool get sensorsConnected => _receivedAccelerometer && _receivedGyroscope;

  Future<bool> start() async {
    _startedAt = DateTime.now();
    _stopwatch.start();
    _accelerometerSubscription = userAccelerometerEventStream().listen(
      (_) => _receivedAccelerometer = true,
      onError: (_) => errorMessage = 'The accelerometer is unavailable on this phone.',
    );
    _gyroscopeSubscription = gyroscopeEventStream().listen(
      (event) {
        _receivedGyroscope = true;
        _detector.addGyroscopeReading(x: event.x, y: event.y, z: event.z, timestamp: DateTime.now());
      },
      onError: (_) => errorMessage = 'The gyroscope is unavailable on this phone.',
    );
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!sensorsConnected || errorMessage != null) {
      await cancel();
      errorMessage ??= 'This phone did not provide both required sensor streams.';
      return false;
    }
    return true;
  }

  Future<DrivingSession> stop() async {
    _stopwatch.stop();
    await _cancelSubscriptions();
    return DrivingSession(
      id: _startedAt!.microsecondsSinceEpoch.toString(),
      startedAt: _startedAt!,
      duration: _stopwatch.elapsed,
      turningEvents: _detector.turningEvents,
    );
  }

  Future<void> cancel() async {
    _stopwatch.stop();
    await _cancelSubscriptions();
  }

  Future<void> _cancelSubscriptions() async {
    await _accelerometerSubscription?.cancel();
    await _gyroscopeSubscription?.cancel();
    _accelerometerSubscription = null;
    _gyroscopeSubscription = null;
  }
}
