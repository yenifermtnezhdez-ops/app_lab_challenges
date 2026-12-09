import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stores and retrieves JSON data using local shared preferences.
class CacheService {
  /// Saves JSON data together with its storage timestamp.
  Future<void> saveJson(String key, dynamic data) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final payload = {
        'cachedAt': DateTime.now().toIso8601String(),
        'data': data,
      };

      await prefs.setString(key, jsonEncode(payload));
    } catch (e) {
      throw Exception('No se pudo guardar la caché: $e');
    }
  }

  /// Reads cached JSON data and validates its structure.
  ///
  /// Returns null when the key is missing or the stored data is invalid.
  Future<Map<String, dynamic>?> readJson(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);

    if (raw == null) return null;

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! Map<String, dynamic>) {
        await prefs.remove(key);
        return null;
      }

      final cachedAt = decoded['cachedAt'];
      final data = decoded['data'];

      if (cachedAt is! String || data == null) {
        await prefs.remove(key);
        return null;
      }

      if (DateTime.tryParse(cachedAt) == null) {
        await prefs.remove(key);
        return null;
      }

      return decoded;
    } catch (e) {
      await prefs.remove(key);
      return null;
    }
  }

  /// Removes the cached entry associated with the specified key.
  Future<void> removeCache(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  /// Removes all values stored in shared preferences.
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
