import 'package:shared_preferences/shared_preferences.dart';

class MacroSplit {
  final double protein; // %
  final double carbs; // %
  final double fat; // %

  const MacroSplit({
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  static const MacroSplit defaultSplit =
      MacroSplit(protein: 30, carbs: 40, fat: 30);

  double get total => protein + carbs + fat;
}

class MacroSettingsStorage {
  static const _kProtein = 'macro_protein_pct';
  static const _kCarbs = 'macro_carbs_pct';
  static const _kFat = 'macro_fat_pct';

  static Future<MacroSplit> load() async {
    final prefs = await SharedPreferences.getInstance();
    final p = prefs.getDouble(_kProtein);
    final c = prefs.getDouble(_kCarbs);
    final f = prefs.getDouble(_kFat);

    if (p == null || c == null || f == null) {
      return MacroSplit.defaultSplit;
    }

    // กันข้อมูลเพี้ยน
    final total = p + c + f;
    if (total <= 0) return MacroSplit.defaultSplit;

    return MacroSplit(protein: p, carbs: c, fat: f);
  }

  static Future<void> save(MacroSplit split) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kProtein, split.protein);
    await prefs.setDouble(_kCarbs, split.carbs);
    await prefs.setDouble(_kFat, split.fat);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kProtein);
    await prefs.remove(_kCarbs);
    await prefs.remove(_kFat);
  }
}
