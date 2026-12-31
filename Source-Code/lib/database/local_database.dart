import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Pure offline local database layer backed by SharedPreferences.
/// No backend servers, network calls, or extra database dependencies.
class LocalDatabase {
  LocalDatabase({this._prefs});

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<List<Map<String, dynamic>>> readJsonList(String key) async {
    final prefs = await _instance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } on FormatException {
      return [];
    }
  }

  Future<void> writeJsonList(String key, List<Map<String, dynamic>> items) async {
    final prefs = await _instance();
    await prefs.setString(key, jsonEncode(items));
  }

  Future<List<String>> readStringList(String key) async {
    final prefs = await _instance();
    return List<String>.from(prefs.getStringList(key) ?? const []);
  }

  Future<void> writeStringList(String key, List<String> values) async {
    final prefs = await _instance();
    await prefs.setStringList(key, values);
  }

  Future<String?> readString(String key) async {
    final prefs = await _instance();
    return prefs.getString(key);
  }

  Future<void> writeString(String key, String value) async {
    final prefs = await _instance();
    await prefs.setString(key, value);
  }

  Future<bool> readBool(String key, {bool fallback = false}) async {
    final prefs = await _instance();
    return prefs.getBool(key) ?? fallback;
  }

  Future<void> writeBool(String key, bool value) async {
    final prefs = await _instance();
    await prefs.setBool(key, value);
  }

  Future<Map<String, int>> readIntMap(String key) async {
    final prefs = await _instance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return decoded.map(
        (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
      );
    } on FormatException {
      return {};
    }
  }

  Future<void> writeIntMap(String key, Map<String, int> values) async {
    final prefs = await _instance();
    await prefs.setString(key, jsonEncode(values));
  }
}
