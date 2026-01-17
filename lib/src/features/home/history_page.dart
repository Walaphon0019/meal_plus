import 'package:flutter/material.dart';

import '../meals/models/meal_entry.dart';
import '../meals/storage/meal_storage.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  DateTime _selectedDay = DateTime.now();

  Future<List<MealEntry>> _loadMeals() => MealStorage.loadForDay(_selectedDay);
  Future<DayNutrition> _loadSummary() =>
      MealStorage.nutritionForDay(_selectedDay);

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

  Future<void> _delete(int index) async {
    await MealStorage.deleteMealForDay(_selectedDay, index);
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Selected day'),
              subtitle: Text(_fmtDay(_selectedDay)),
              trailing: FilledButton(
                onPressed: _pickDate,
                child: const Text('Change'),
              ),
            ),
          ),
        ),

        // ✅ Daily Summary
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: FutureBuilder<DayNutrition>(
            future: _loadSummary(),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text('Loading summary...'),
                      ],
                    ),
                  ),
                );
              }

              final s = snap.data ??
                  const DayNutrition(kcal: 0, protein: 0, carbs: 0, fat: 0);

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daily Summary',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _metricTile(
                              icon: Icons.local_fire_department_outlined,
                              label: 'Calories',
                              value: '${s.kcal.toStringAsFixed(0)} kcal',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _metricTile(
                              icon: Icons.fitness_center_outlined,
                              label: 'Protein',
                              value: '${s.protein.toStringAsFixed(1)} g',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _metricTile(
                              icon: Icons.grain_outlined,
                              label: 'Carbs',
                              value: '${s.carbs.toStringAsFixed(1)} g',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _metricTile(
                              icon: Icons.opacity_outlined,
                              label: 'Fat',
                              value: '${s.fat.toStringAsFixed(1)} g',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        Expanded(
          child: FutureBuilder<List<MealEntry>>(
            future: _loadMeals(),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }

              final meals = snap.data ?? [];
              if (meals.isEmpty) {
                return const Center(
                    child: Text('ไม่มีรายการอาหารในวันที่เลือก'));
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount: meals.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final m = meals[i];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.restaurant),
                      title: Text(m.foodName),
                      subtitle: Text(
                        'Servings: ${m.servings} | ${m.totalKcal.toStringAsFixed(0)} kcal\n'
                        'P ${m.totalProtein.toStringAsFixed(1)}g • '
                        'C ${m.totalCarbs.toStringAsFixed(1)}g • '
                        'F ${m.totalFat.toStringAsFixed(1)}g',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(i),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _metricTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
