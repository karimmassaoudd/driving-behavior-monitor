import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/driving_session.dart';

class SessionStorage {
  static const _storageKey = 'recorded_sessions';

  Future<List<DrivingSession>> loadSessions() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getStringList(_storageKey) ?? [];
    final sessions = <DrivingSession>[];
    for (final item in saved) {
      try {
        sessions.add(
          DrivingSession.fromJson(jsonDecode(item) as Map<String, dynamic>),
        );
      } on FormatException {
        // Keep valid session history accessible if an older or damaged entry
        // can no longer be decoded.
      } on TypeError {
        // The stored entry has an unexpected shape or field type.
      }
    }
    sessions.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return sessions;
  }

  Future<void> saveSession(DrivingSession session) async {
    final sessions = await loadSessions();
    sessions.add(session);
    sessions.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_storageKey, sessions.map((item) => jsonEncode(item.toJson())).toList());
  }
}
