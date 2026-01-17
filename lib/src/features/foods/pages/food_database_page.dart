import 'package:flutter/material.dart';

import '../models/food_item.dart';
import '../storage/food_storage.dart';
import 'add_edit_food_page.dart';

class FoodDatabasePage extends StatefulWidget {
  /// pickMode = true: tap item แล้ว pop FoodItem กลับไป
  final bool pickMode;

  const FoodDatabasePage({super.key, this.pickMode = false});

  @override
  State<FoodDatabasePage> createState() => _FoodDatabasePageState();
}

class _FoodDatabasePageState extends State<FoodDatabasePage> {
  Future<List<FoodItem>> _load() => FoodStorage.loadAll();

  Future<void> _add() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddEditFoodPage()),
    );
    if (changed == true && mounted) setState(() {});
  }

  Future<void> _edit(FoodItem item) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddEditFoodPage(initial: item)),
    );
    if (changed == true && mounted) setState(() {});
  }

  Future<void> _delete(FoodItem item) async {
    await FoodStorage.deleteById(item.id);
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pickMode ? 'Pick a Food' : 'Food Database'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<FoodItem>>(
        future: _load(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final foods = snap.data ?? [];
          if (foods.isEmpty) {
            return const Center(child: Text('ยังไม่มีอาหารในฐานข้อมูล'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: foods.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final f = foods[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.restaurant_menu),
                  title: Text(f.name),
                  subtitle: Text(
                    '${f.kcal.toStringAsFixed(0)} kcal / ${f.unit}\n'
                    'P ${f.protein.toStringAsFixed(1)}g • '
                    'C ${f.carbs.toStringAsFixed(1)}g • '
                    'F ${f.fat.toStringAsFixed(1)}g',
                  ),
                  isThreeLine: true,
                  onTap: widget.pickMode
                      ? () => Navigator.of(context).pop<FoodItem>(f)
                      : null,
                  trailing: widget.pickMode
                      ? null
                      : PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'edit') _edit(f);
                            if (v == 'delete') _delete(f);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(
                                value: 'delete', child: Text('Delete')),
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
