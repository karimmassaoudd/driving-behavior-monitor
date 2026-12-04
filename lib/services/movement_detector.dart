import 'dart:math';

/// A conservative experimental turning detector. It uses the rotation-vector
/// length so it does not depend on the phone's orientation in its holder.
class MovementDetector {
  static const double turningThreshold = 0.55; // radians per second
  static const Duration cooldown = Duration(seconds: 2);
  static const double smoothing = 0.18;
  static const double releaseThreshold = 0.25;

  double _filteredRotation = 0;
  DateTime? _lastTurn;
  bool _turnInProgress = false;
  int turningEvents = 0;
  final List<DateTime> turnTimestamps = [];

  void reset() {
    _filteredRotation = 0;
    _lastTurn = null;
    _turnInProgress = false;
    turningEvents = 0;
    turnTimestamps.clear();
  }

  void addGyroscopeReading({
    required double x,
    required double y,
    required double z,
    required DateTime timestamp,
  }) {
    final rotation = sqrt(x * x + y * y + z * z);
    _filteredRotation += smoothing * (rotation - _filteredRotation);
    final canCountAgain =
        _lastTurn == null || timestamp.difference(_lastTurn!) >= cooldown;
    if (_filteredRotation < releaseThreshold) _turnInProgress = false;
    if (!_turnInProgress && _filteredRotation >= turningThreshold && canCountAgain) {
      turningEvents++;
      turnTimestamps.add(timestamp);
      _lastTurn = timestamp;
      _turnInProgress = true;
    }
  }
}
