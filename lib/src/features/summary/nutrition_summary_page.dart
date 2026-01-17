import 'package:flutter/material.dart';

import '../goals/goal_storage.dart';
import '../profile/health_profile_storage.dart';
import '../../core/utils/calorie_calculator.dart';
import '../../core/utils/macro_targets.dart';
import '../meals/storage/meal_storage.dart';
import '../settings/macro_settings_storage.dart';

class NutritionSummaryPage extends StatefulWidget {
  const NutritionSummaryPage({super.key});

  @override
  State<NutritionSummaryPage> createState() => _NutritionSummaryPageState();
}

class _NutritionSummaryPageState extends State<NutritionSummaryPage> {
  DateTime _selectedDay = DateTime.now();

  Future<_SummaryData> _load() async {
    final profile = await HealthProfileStorage.load();
    final goal = await GoalStorage.load();
    if (profile == null || goal == null) return _SummaryData.missing;

    final result = CalorieCalculator.calculate(profile: profile, goal: goal);
    final dayNutri = await MealStorage.nutritionForDay(_selectedDay);

    final remaining = result.targetCalories - dayNutri.kcal;
    final progressCal = result.targetCalories <= 0
        ? 0.0
        : (dayNutri.kcal / result.targetCalories).clamp(0.0, 2.0);

    final split = await MacroSettingsStorage.load();
    final total = split.total <= 0 ? 100.0 : split.total;

    final pRatio = (split.protein / total);
    final cRatio = (split.carbs / total);
    final fRatio = (split.fat / total);

    final targets = MacroTargetCalculator.fromCalories(
      result.targetCalories,
      proteinRatio: pRatio,
      carbsRatio: cRatio,
      fatRatio: fRatio,
    );

    double pct(double eaten, double target) {
      if (target <= 0) return 0;
      return (eaten / target).clamp(0.0, 2.0);
    }

    return _SummaryData(
      hasData: true,
      day: _selectedDay,
      target: result.targetCalories,
      eaten: dayNutri.kcal,
      remaining: remaining,
      protein: dayNutri.protein,
      carbs: dayNutri.carbs,
      fat: dayNutri.fat,
      progressCal: progressCal,
      bmr: result.bmr,
      tdee: result.tdee,
      proteinTarget: targets.proteinG,
      carbsTarget: targets.carbsG,
      fatTarget: targets.fatG,
      proteinProgress: pct(dayNutri.protein, targets.proteinG),
      carbsProgress: pct(dayNutri.carbs, targets.carbsG),
      fatProgress: pct(dayNutri.fat, targets.fatG),
      splitP: split.protein,
      splitC: split.carbs,
      splitF: split.fat,
    );
  }

  String _fmtDay(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: DateTime(now.year - 1, 1, 1),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked == null) return;
    setState(
        () => _selectedDay = DateTime(picked.year, picked.month, picked.day));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_SummaryData>(
      future: _load(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snap.data ?? _SummaryData.missing;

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
              child: ListTile(
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Selected day'),
                subtitle: Text(_fmtDay(data.day)),
                trailing: FilledButton(
                  onPressed: _pickDate,
                  child: const Text('Change'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Calories',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _row('Target', '${data.target.toStringAsFixed(0)} kcal'),
                    _row('Eaten', '${data.eaten.toStringAsFixed(0)} kcal'),
                    _row('Remaining',
                        '${data.remaining.toStringAsFixed(0)} kcal',
                        emphasize: true),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                        value: data.progressCal.clamp(0.0, 1.0)),
                    const SizedBox(height: 8),
                    Text(
                        'Progress: ${(data.progressCal * 100).toStringAsFixed(0)}%'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Macros (with targets)',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(
                      'Split: P ${data.splitP.toStringAsFixed(0)}% / C ${data.splitC.toStringAsFixed(0)}% / F ${data.splitF.toStringAsFixed(0)}%',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    _macroBlock(
                        title: 'Protein',
                        eatenG: data.protein,
                        targetG: data.proteinTarget,
                        progress: data.proteinProgress),
                    const SizedBox(height: 12),
                    _macroBlock(
                        title: 'Carbs',
                        eatenG: data.carbs,
                        targetG: data.carbsTarget,
                        progress: data.carbsProgress),
                    const SizedBox(height: 12),
                    _macroBlock(
                        title: 'Fat',
                        eatenG: data.fat,
                        targetG: data.fatTarget,
                        progress: data.fatProgress),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Calculation (from profile)',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _row('BMR', '${data.bmr.toStringAsFixed(0)} kcal/day'),
                    _row('TDEE', '${data.tdee.toStringAsFixed(0)} kcal/day'),
                  ],
                ),
              ),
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

  Widget _macroBlock({
    required String title,
    required double eatenG,
    required double targetG,
    required double progress,
  }) {
    final pctText = (progress * 100).toStringAsFixed(0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold))),
            Text(
                '${eatenG.toStringAsFixed(1)} / ${targetG.toStringAsFixed(1)} g'),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: progress.clamp(0.0, 1.0)),
        const SizedBox(height: 6),
        Text('Progress: $pctText%'),
      ],
    );
  }
}

class _SummaryData {
  final bool hasData;
  final DateTime day;

  final double target;
  final double eaten;
  final double remaining;

  final double protein;
  final double carbs;
  final double fat;

  final double progressCal;

  final double bmr;
  final double tdee;

  final double proteinTarget;
  final double carbsTarget;
  final double fatTarget;

  final double proteinProgress;
  final double carbsProgress;
  final double fatProgress;

  final double splitP;
  final double splitC;
  final double splitF;

  static final missing = _SummaryData(
    hasData: false,
    day: DateTime.now(),
    target: 0,
    eaten: 0,
    remaining: 0,
    protein: 0,
    carbs: 0,
    fat: 0,
    progressCal: 0,
    bmr: 0,
    tdee: 0,
    proteinTarget: 0,
    carbsTarget: 0,
    fatTarget: 0,
    proteinProgress: 0,
    carbsProgress: 0,
    fatProgress: 0,
    splitP: 30,
    splitC: 40,
    splitF: 30,
  );

  const _SummaryData({
    required this.hasData,
    required this.day,
    required this.target,
    required this.eaten,
    required this.remaining,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.progressCal,
    required this.bmr,
    required this.tdee,
    required this.proteinTarget,
    required this.carbsTarget,
    required this.fatTarget,
    required this.proteinProgress,
    required this.carbsProgress,
    required this.fatProgress,
    required this.splitP,
    required this.splitC,
    required this.splitF,
  });
}
