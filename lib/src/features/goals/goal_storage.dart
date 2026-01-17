import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'goal_model.dart';

class GoalStorage {
  static const _kGoal = 'goal_setting';

  static Future<void> save(Goal goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kGoal, jsonEncode(goal.toJson()));
  }

  static Future<Goal?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kGoal);
    if (raw == null || raw.isEmpty) return null;

    final json = jsonDecode(raw) as Map<String, dynamic>;
    return Goal.fromJson(json);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kGoal);
  }
}
