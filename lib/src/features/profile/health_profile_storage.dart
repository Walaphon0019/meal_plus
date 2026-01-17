import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'health_profile_model.dart';

class HealthProfileStorage {
  static const _kProfile = 'health_profile';

  static Future<void> save(HealthProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfile, jsonEncode(profile.toJson()));
  }

  static Future<HealthProfile?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kProfile);
    if (raw == null || raw.isEmpty) return null;

    final json = jsonDecode(raw) as Map<String, dynamic>;
    return HealthProfile.fromJson(json);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kProfile);
  }
}
