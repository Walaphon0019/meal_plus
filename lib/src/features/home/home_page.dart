import 'package:flutter/material.dart';

import '../goals/goal_storage.dart';
import '../profile/health_profile_storage.dart';
import '../../core/utils/calorie_calculator.dart';
import '../meals/storage/meal_storage.dart';
import '../meals/pages/food_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<_HomeData> _load() async {
    final profile = await HealthProfileStorage.load();
    final goal = await GoalStorage.load();

    if (profile == null || goal == null) return _HomeData.missing;

    final result = CalorieCalculator.calculate(profile: profile, goal: goal);
    final today = await MealStorage.nutritionToday();

    final remaining = result.targetCalories - today.kcal;

    return _HomeData(
      hasData: true,
      target: result.targetCalories,
      eaten: today.kcal,
      remaining: remaining,
      protein: today.protein,
      carbs: today.carbs,
      fat: today.fat,
    );
  }

  Future<void> _goAddMeal() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const FoodListPage()),
    );
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HomeData>(
      future: _load(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snap.data ?? _HomeData.missing;

        if (!data.hasData) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ยังไม่มีข้อมูลโปรไฟล์/เป้าหมาย',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                        'กรุณา Login แล้วกรอก Health Profile และ Goal Setting ให้ครบ'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => setState(() {}),
                      child: const Text('Reload'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nutrition Summary (Today)',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    _row('Target', '${data.target.toStringAsFixed(0)} kcal'),
                    _row('Eaten', '${data.eaten.toStringAsFixed(0)} kcal'),
                    _row('Remaining',
                        '${data.remaining.toStringAsFixed(0)} kcal',
                        emphasize: true),
                    const Divider(height: 24),
                    _row('Protein', '${data.protein.toStringAsFixed(1)} g'),
                    _row('Carbs', '${data.carbs.toStringAsFixed(1)} g'),
                    _row('Fat', '${data.fat.toStringAsFixed(1)} g'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _goAddMeal,
              icon: const Icon(Icons.add),
              label: const Text('Add Meal'),
            ),
          ],
        );
      },
    );
  }

  Widget _row(String label, String value, {bool emphasize = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: TextStyle(
              fontWeight: emphasize ? FontWeight.bold : FontWeight.w600,
              fontSize: emphasize ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeData {
  final bool hasData;
  final double target;
  final double eaten;
  final double remaining;
  final double protein;
  final double carbs;
  final double fat;

  static const missing = _HomeData(
    hasData: false,
    target: 0,
    eaten: 0,
    remaining: 0,
    protein: 0,
    carbs: 0,
    fat: 0,
  );

  const _HomeData({
    required this.hasData,
    required this.target,
    required this.eaten,
    required this.remaining,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}
