import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_item.dart';

class FoodStorage {
  static const _key = 'foods_v1';
  static const _seedKey = 'foods_seeded_v1';

  static Future<List<FoodItem>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();

    // seed default once
    final seeded = prefs.getBool(_seedKey) ?? false;
    if (!seeded) {
      final defaults = _defaultFoods();
      await _saveRaw(defaults);
      await prefs.setBool(_seedKey, true);
      return defaults;
    }

    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    final list = (jsonDecode(raw) as List).cast<dynamic>();
    return list
        .map((e) => FoodItem.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  static Future<void> add(FoodItem item) async {
    final list = await loadAll();
    list.add(item);
    await _saveRaw(list);
  }

  static Future<void> update(FoodItem item) async {
    final list = await loadAll();
    final idx = list.indexWhere((e) => e.id == item.id);
    if (idx == -1) return;
    list[idx] = item;
    await _saveRaw(list);
  }

  static Future<void> deleteById(String id) async {
    final list = await loadAll();
    list.removeWhere((e) => e.id == id);
    await _saveRaw(list);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    await prefs.remove(_seedKey);
  }

  static Future<void> _saveRaw(List<FoodItem> list) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  static List<FoodItem> _defaultFoods() {
    return [
      FoodItem(
        id: 'seed_rice',
        name: 'Steamed rice',
        kcal: 200,
        protein: 4,
        carbs: 44,
        fat: 0.4,
        unit: 'bowl',
      ),
      FoodItem(
        id: 'seed_egg',
        name: 'Boiled egg',
        kcal: 78,
        protein: 6,
        carbs: 0.6,
        fat: 5.3,
        unit: 'piece',
      ),
      FoodItem(
        id: 'seed_chicken',
        name: 'Chicken breast',
        kcal: 165,
        protein: 31,
        carbs: 0,
        fat: 3.6,
        unit: 'serving',
      ),
    ];
  }
}
