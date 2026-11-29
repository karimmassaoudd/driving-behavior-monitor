import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/driving_session.dart';

class SessionStorage {
  static const _storageKey = 'recorded_sessions';

  Future<List<DrivingSession>> loadSessions() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getStringList(_storageKey) ?? [];
    final sessions = saved.map((item) => DrivingSession.fromJson(jsonDecode(item) as Map<String, dynamic>)).toList();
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
