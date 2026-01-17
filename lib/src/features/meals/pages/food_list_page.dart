import 'package:flutter/material.dart';

import '../../foods/models/food_item.dart';
import '../../foods/pages/food_database_page.dart';
import '../../foods/storage/food_storage.dart';
import '../models/meal_entry.dart';
import '../storage/meal_storage.dart';

class FoodListPage extends StatefulWidget {
  const FoodListPage({super.key});

  @override
  State<FoodListPage> createState() => _FoodListPageState();
}

class _FoodListPageState extends State<FoodListPage> {
  final _searchCtrl = TextEditingController();
  DateTime _selectedDay = DateTime.now();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<List<FoodItem>> _loadFoods() => FoodStorage.loadAll();

  String _fmtDay(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '$y-$m-$dd';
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

  Future<void> _openManageFoods() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => const FoodDatabasePage(pickMode: false)),
    );
    if (!mounted) return;
    setState(() {}); // refresh list after manage
  }

  Future<void> _pickFromDatabase() async {
    final picked = await Navigator.of(context).push<FoodItem>(
      MaterialPageRoute(builder: (_) => const FoodDatabasePage(pickMode: true)),
    );
    if (!mounted) return;
    if (picked != null) {
      await _addFood(context, picked);
      setState(() {});
    }
  }

  Future<void> _addFood(BuildContext context, FoodItem food) async {
    final controller = TextEditingController(text: '1');
    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Add: ${food.name}'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Date: ${_fmtDay(_selectedDay)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: controller,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Servings (จำนวน)',
                    helperText: 'หน่วย: ${food.unit}',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final t = (v ?? '').trim();
                    if (t.isEmpty) return 'ต้องกรอก';
                    final n = double.tryParse(t);
                    if (n == null) return 'ต้องเป็นตัวเลข';
                    if (n <= 0) return 'ต้องมากกว่า 0';
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    if (ok != true) return;

    final servings = double.parse(controller.text.trim());

    final entry = MealEntry(
      foodId: food.id,
      foodName: food.name,
      kcalPerServing: food.kcal,
      proteinPerServing: food.protein,
      carbsPerServing: food.carbs,
      fatPerServing: food.fat,
      servings: servings,
      createdAt: DateTime.now(),
    );

    await MealStorage.addMealForDay(_selectedDay, entry);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              'Added: ${food.name} x $servings ${food.unit} (${_fmtDay(_selectedDay)})')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Meal'),
        actions: [
          IconButton(
            tooltip: 'Pick date',
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_outlined),
          ),
          IconButton(
            tooltip: 'Manage Foods',
            onPressed: _openManageFoods,
            icon: const Icon(Icons.inventory_2_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickFromDatabase,
        icon: const Icon(Icons.search),
        label: const Text('Pick Food'),
      ),
      body: FutureBuilder<List<FoodItem>>(
        future: _loadFoods(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final foods = snap.data ?? [];
          final q = _searchCtrl.text.trim().toLowerCase();
          final filtered = q.isEmpty
              ? foods
              : foods.where((f) => f.name.toLowerCase().contains(q)).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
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
              const SizedBox(height: 12),
              TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search food...',
                  border: const OutlineInputBorder(),
                  suffixIcon: q.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear),
                        ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child:
                      Center(child: Text('ไม่พบอาหาร หรือยังไม่มีข้อมูลอาหาร')),
                )
              else
                ...filtered.map((f) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        leading: const Icon(Icons.restaurant),
                        title: Text(f.name),
                        subtitle: Text(
                          '${f.kcal.toStringAsFixed(0)} kcal / ${f.unit}\n'
                          'P ${f.protein.toStringAsFixed(1)}g • '
                          'C ${f.carbs.toStringAsFixed(1)}g • '
                          'F ${f.fat.toStringAsFixed(1)}g',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.add_circle_outline),
                        onTap: () => _addFood(context, f),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }
}
