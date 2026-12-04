import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';
import '../models/driving_session.dart';
import 'movement_detector.dart';
import 'journey_video.dart';

class SessionRecorder {
  final JourneyVideo video = JourneyVideo();
  final MovementDetector _detector = MovementDetector();
  final Stopwatch _stopwatch = Stopwatch();
  StreamSubscription<UserAccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  DateTime? _startedAt;
  bool _receivedAccelerometer = false;
  bool _receivedGyroscope = false;
  String? errorMessage;
  String? locationError;
  String? videoError;
  StreamSubscription<Position>? _locationSubscription;
  bool get locationActive => _locationSubscription != null;
  final List<LocationPoint> _locations = [];
  double? _speedKmh;
  DateTime? _speedReceivedAt;
  double? get speedKmh {
    final received = _speedReceivedAt;
    if (!locationActive || received == null || DateTime.now().difference(received) > const Duration(seconds: 10)) return null;
    return _speedKmh;
  }
  double _motion = 0;
  double _rotation = 0;
  double get motionActivity => _motion;
  double get rotationActivity => _rotation;
  List<DateTime> get recentTurns => List.unmodifiable(_detector.turnTimestamps);
  DateTime? get startedAt => _startedAt;

  Future<String?> enableLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return 'Location services are turned off.';
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return 'Location permission was not granted.';
      _locationSubscription = Geolocator.getPositionStream(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 0)).listen((position) {
        if (_stopwatch.isRunning && position.accuracy > 0 && position.accuracy <= 100) {
          final previous = _locations.isEmpty ? null : _locations.last;
          if (previous == null || position.timestamp.difference(previous.time) >= const Duration(seconds: 10) || Geolocator.distanceBetween(previous.latitude, previous.longitude, position.latitude, position.longitude) >= 10) {
            _locations.add(LocationPoint(latitude: position.latitude, longitude: position.longitude, time: position.timestamp, accuracy: position.accuracy));
          }
        }
        final age = DateTime.now().difference(position.timestamp);
        if (_stopwatch.isRunning && position.hasSpeed && position.speed.isFinite && position.speed >= 0 && position.accuracy > 0 && position.accuracy <= 50 && age >= Duration.zero && age <= const Duration(seconds: 10) && (!position.hasSpeedAccuracy || (position.speedAccuracy.isFinite && position.speedAccuracy >= 0 && position.speedAccuracy <= 3))) {
          _speedKmh = position.speed * 3.6;
          _speedReceivedAt = DateTime.now();
        } else {
          _speedKmh = null;
          _speedReceivedAt = null;
        }
      }, onError: (_) { _speedKmh = null; _speedReceivedAt = null; locationError = 'Location updates stopped. Check GPS and permissions.'; });
      return null;
    } catch (_) {
      return 'Could not start location tracking.';
    }
  }

  Future<void> stopLocation() async {
    _speedKmh = null;
    _speedReceivedAt = null;
    await _locationSubscription?.cancel();
    _locationSubscription = null;
  }

  Duration get elapsed => _stopwatch.elapsed;
  int get turningEvents => _detector.turningEvents;
  bool get sensorsConnected => _receivedAccelerometer && _receivedGyroscope;

  Future<bool> start() async {
    _accelerometerSubscription = userAccelerometerEventStream().listen(
      (event) { _receivedAccelerometer = true; final magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z); _motion += 0.12 * (magnitude - _motion); },
      onError: (_) { _receivedAccelerometer = false; errorMessage = 'The accelerometer is unavailable on this phone.'; },
    );
    _gyroscopeSubscription = gyroscopeEventStream().listen(
      (event) {
        _receivedGyroscope = true;
        final magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
        _rotation += 0.12 * (magnitude - _rotation);
        _detector.addGyroscopeReading(x: event.x, y: event.y, z: event.z, timestamp: DateTime.now());
      },
      onError: (_) { _receivedGyroscope = false; errorMessage = 'The gyroscope is unavailable on this phone.'; },
    );
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!sensorsConnected || errorMessage != null) {
      await cancel();
      errorMessage ??= 'This phone did not provide both required sensor streams.';
      return false;
    }
    // The readiness check is not part of the driver's recorded session.
    _detector.reset();
    _startedAt = DateTime.now();
    _stopwatch.start();
    return true;
  }

  Future<DrivingSession> stop() async {
    _stopwatch.stop();
    try { await video.stop(); } catch (_) { videoError = 'Video could not be saved.'; }
    await _cancelSubscriptions();
    return DrivingSession(
      id: _startedAt!.microsecondsSinceEpoch.toString(),
      startedAt: _startedAt!,
      duration: _stopwatch.elapsed,
      turningEvents: _detector.turningEvents,
      turnTimestamps: List.of(_detector.turnTimestamps),
      locations: List.of(_locations),
      videoPath: video.savedPath,
    );
  }

  Future<void> cancel() async {
    _stopwatch.stop();
    try { await video.stop(); } catch (_) { videoError = 'Video could not be saved.'; }
    await _cancelSubscriptions();
  }

  Future<void> _cancelSubscriptions() async {
    await stopLocation();
    await _accelerometerSubscription?.cancel();
    await _gyroscopeSubscription?.cancel();
    _accelerometerSubscription = null;
    _gyroscopeSubscription = null;
  }
}
