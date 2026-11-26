import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/target.dart';

class StorageService {
  // Storage keys.
  static const String keySessionName = 'session_name';
  static const String keySessionLoginAt = 'session_login_at';
  static const String keySessionDuration = 'session_duration_minutes';

  static const String keyTargets = 'targets_json';
  static const String keyTextSize = 'text_size';
  static const String keyDarkMode = 'is_dark_mode';

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<String?> getSessionName() async {
    final name = await _preferences.getString(keySessionName);

    if (name == null || name.trim().isEmpty) {
      return null;
    }

    return name;
  }

  Future<void> saveSessionName(String name) async {
    await _preferences.setString(keySessionName, name.trim());
  }

  // Remove only the username.
  Future<void> clearSessionName() async {
    await _preferences.remove(keySessionName);
  }

  // Save login time as milliseconds since epoch.
  Future<void> saveSessionLoginAt(DateTime time) async {
    await _preferences.setInt(keySessionLoginAt, time.millisecondsSinceEpoch);
  }

  Future<DateTime?> getSessionLoginAt() async {
    final timestamp = await _preferences.getInt(keySessionLoginAt);

    if (timestamp == null) {
      return null;
    }

    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  Future<int> getSessionDurationMinutes() async {
    final duration = await _preferences.getInt(keySessionDuration);

    // Default session duration: 15 minutes.
    const allowedDurations = [1, 5, 10, 15, 30, 60];

    if (duration == null || !allowedDurations.contains(duration)) {
      return 15;
    }

    return duration;
  }

  Future<void> saveSessionDurationMinutes(int minutes) async {
    const allowedDurations = [1, 5, 10, 15, 30, 60];

    if (!allowedDurations.contains(minutes)) {
      throw ArgumentError('Durasi session tidak valid.');
    }

    await _preferences.setInt(keySessionDuration, minutes);
  }

  // Remove session information only.
  // Targets and settings remain untouched.
  Future<void> clearSession() async {
    await _preferences.remove(keySessionName);
    await _preferences.remove(keySessionLoginAt);
  }

  Future<List<Target>> getTargets() async {
    final rawData = await _preferences.getString(keyTargets);

    if (rawData == null || rawData.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(rawData);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map((item) => Target.fromJson(item))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveTargets(List<Target> targets) async {
    final encodedData = jsonEncode(
      targets.map((target) => target.toJson()).toList(),
    );

    await _preferences.setString(keyTargets, encodedData);
  }

  Future<String> getTextSize() async {
    final value = await _preferences.getString(keyTextSize);

    if (value == 'kecil' || value == 'sedang' || value == 'besar') {
      return value!;
    }

    return 'sedang';
  }

  Future<void> saveTextSize(String value) async {
    await _preferences.setString(keyTextSize, value);
  }

  Future<bool> getDarkMode() async {
    return await _preferences.getBool(keyDarkMode) ?? false;
  }

  Future<void> saveDarkMode(bool value) async {
    await _preferences.setBool(keyDarkMode, value);
  }
}
