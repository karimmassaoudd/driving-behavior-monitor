import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import '../models/driving_session.dart';

class SessionStorage {
  SessionStorage({DatabaseFactory? factory, String? databasePath})
      : _factory = factory ?? databaseFactory, _databasePath = databasePath;
  final DatabaseFactory _factory;
  final String? _databasePath;
  static const _storageKey = 'recorded_sessions';

  Future<Database> _open() async {
    final dbPath = _databasePath ?? path.join(await _factory.getDatabasesPath(), 'driving_sessions.db');
    final db = await _factory.openDatabase(dbPath, options: OpenDatabaseOptions(version: 1, onCreate: (db, version) async {
      await db.execute('CREATE TABLE sessions (id TEXT PRIMARY KEY, payload TEXT NOT NULL)');
      await db.execute('CREATE TABLE metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
    }));
    // Keep the original preferences as a backup and import only once.
    await db.transaction((transaction) async {
      final marker = await transaction.query('metadata', where: 'key = ?', whereArgs: ['legacy_imported']);
      if (marker.isNotEmpty) return;
      final preferences = await SharedPreferences.getInstance();
      for (final item in preferences.getStringList(_storageKey) ?? <String>[]) {
        try {
          final session = DrivingSession.fromJson(jsonDecode(item) as Map<String, dynamic>);
          await transaction.insert('sessions', {'id': session.id, 'payload': item}, conflictAlgorithm: ConflictAlgorithm.ignore);
        } on FormatException {
          // Invalid entries remain in the legacy backup.
        } on TypeError {
          // Invalid entries remain in the legacy backup.
        }
      }
      await transaction.insert('metadata', {'key': 'legacy_imported', 'value': '1'});
    });
    return db;
  }

  Future<List<DrivingSession>> loadSessions() async {
    final db = await _open();
    final saved = await db.query('sessions');
    final sessions = <DrivingSession>[];
    for (final item in saved) {
      try {
        sessions.add(
          DrivingSession.fromJson(jsonDecode(item['payload'] as String) as Map<String, dynamic>),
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
    final db = await _open();
    await db.insert('sessions', {'id': session.id, 'payload': jsonEncode(session.toJson())}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteSession(String id) async {
    final db = await _open();
    final deleted = await db.delete('sessions', where: 'id = ?', whereArgs: [id]);
    if (deleted == 0) throw StateError('Session was not found');
    final preferences = await SharedPreferences.getInstance();
    final original = preferences.getStringList(_storageKey);
    if (original != null) {
      final remaining = original.where((item) {
        try {
          final decoded = jsonDecode(item);
          return decoded is! Map || decoded['id'] != id;
        } on FormatException {
          return true;
        }
      }).toList();
      if (remaining.length != original.length && !await preferences.setStringList(_storageKey, remaining)) {
        throw StateError('Session removed from history, but its old backup could not be updated');
      }
    }
  }
}
