import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal_entry.dart';

class DayNutrition {
  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  const DayNutrition({
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}

class MealStorage {
  static String _keyForDay(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return 'meals_$y$m$dd';
  }

  // ---------- LOAD / SAVE BY DAY ----------
  static Future<List<MealEntry>> loadForDay(DateTime day) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _keyForDay(day);
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];

    final list = (jsonDecode(raw) as List).cast<dynamic>();
    return list
        .map((e) => MealEntry.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  static Future<void> saveForDay(DateTime day, List<MealEntry> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _keyForDay(day);
    final raw = jsonEncode(meals.map((e) => e.toJson()).toList());
    await prefs.setString(key, raw);
  }

  static Future<void> addMealForDay(DateTime day, MealEntry entry) async {
    final meals = await loadForDay(day);
    meals.add(entry);
    await saveForDay(day, meals);
  }

  static Future<void> deleteMealForDay(DateTime day, int index) async {
    final meals = await loadForDay(day);
    if (index < 0 || index >= meals.length) return;
    meals.removeAt(index);
    await saveForDay(day, meals);
  }

  // ---------- TODAY WRAPPERS (กันของเดิมพัง) ----------
  static Future<List<MealEntry>> loadForToday() => loadForDay(DateTime.now());

  static Future<void> saveForToday(List<MealEntry> meals) =>
      saveForDay(DateTime.now(), meals);

  static Future<void> addMealToday(MealEntry entry) =>
      addMealForDay(DateTime.now(), entry);

  static Future<void> deleteMealToday(int index) =>
      deleteMealForDay(DateTime.now(), index);

  // ---------- NUTRITION ----------
  static Future<DayNutrition> nutritionForDay(DateTime day) async {
    final meals = await loadForDay(day);
    double kcal = 0, p = 0, c = 0, f = 0;

    for (final e in meals) {
      kcal += e.totalKcal;
      p += e.totalProtein;
      c += e.totalCarbs;
      f += e.totalFat;
    }

    return DayNutrition(kcal: kcal, protein: p, carbs: c, fat: f);
  }

  static Future<DayNutrition> nutritionToday() =>
      nutritionForDay(DateTime.now());

  static Future<double> totalKcalToday() async => (await nutritionToday()).kcal;
}
