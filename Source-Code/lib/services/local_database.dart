import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Offline-first database repository contract for LeakAlert.
/// Serializes user profile, sensors, floor placements, tank levels,
/// valve state, alert history, and settings as a versioned JSON snapshot.
///
/// Swap the in-memory store below with `sqflite`, `drift`, or
/// `shared_preferences` once Flutter packages are fetched.
class LocalDatabase {
  static const int schemaVersion = 1;
  static const String storageKey = 'leakalert_db_v1';

  String? _persistedSnapshot;

  String? get rawSnapshot => _persistedSnapshot;

  void saveSnapshot(Map<String, dynamic> data) {
    final payload = <String, dynamic>{
      'schemaVersion': schemaVersion,
      'savedAt': DateTime.now().toIso8601String(),
      ...data,
    };
    _persistedSnapshot = jsonEncode(payload);
    if (kDebugMode) {
      debugPrint('LeakAlert LocalDatabase saved (${_persistedSnapshot!.length} bytes)');
    }
  }

  Map<String, dynamic>? loadSnapshot() {
    if (_persistedSnapshot == null) return null;
    try {
      return jsonDecode(_persistedSnapshot!) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  void clear() {
    _persistedSnapshot = null;
  }
}
