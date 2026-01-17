import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../storage/food_storage.dart';

class AddEditFoodPage extends StatefulWidget {
  final FoodItem? initial;

  const AddEditFoodPage({super.key, this.initial});

  @override
  State<AddEditFoodPage> createState() => _AddEditFoodPageState();
}

class _AddEditFoodPageState extends State<AddEditFoodPage> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _unit = TextEditingController(text: 'serving');
  final _kcal = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    if (i != null) {
      _name.text = i.name;
      _unit.text = i.unit;
      _kcal.text = i.kcal.toStringAsFixed(0);
      _protein.text = i.protein.toStringAsFixed(1);
      _carbs.text = i.carbs.toStringAsFixed(1);
      _fat.text = i.fat.toStringAsFixed(1);
    }
  }

  String? _req(String? v) => (v ?? '').trim().isEmpty ? 'ต้องกรอก' : null;

  String? _num(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'ต้องกรอก';
    final n = double.tryParse(t);
    if (n == null) return 'ต้องเป็นตัวเลข';
    if (n < 0) return 'ต้องไม่ติดลบ';
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final id = _isEdit
        ? widget.initial!.id
        : 'food_${DateTime.now().millisecondsSinceEpoch}';

    final item = FoodItem(
      id: id,
      name: _name.text.trim(),
      unit: _unit.text.trim().isEmpty ? 'serving' : _unit.text.trim(),
      kcal: double.parse(_kcal.text.trim()),
      protein: double.parse(_protein.text.trim()),
      carbs: double.parse(_carbs.text.trim()),
      fat: double.parse(_fat.text.trim()),
    );

    if (_isEdit) {
      await FoodStorage.update(item);
    } else {
      await FoodStorage.add(item);
    }

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _kcal.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Food' : 'Add Food')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(
                        labelText: 'Food name',
                        border: OutlineInputBorder(),
                      ),
                      validator: _req,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _unit,
                      decoration: const InputDecoration(
                        labelText: 'Serving unit (e.g. bowl, piece)',
                        border: OutlineInputBorder(),
                      ),
                      validator: _req,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _kcal,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Calories per serving (kcal)',
                        border: OutlineInputBorder(),
                      ),
                      validator: _num,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _protein,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Protein (g)',
                              border: OutlineInputBorder(),
                            ),
                            validator: _num,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _carbs,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Carbs (g)',
                              border: OutlineInputBorder(),
                            ),
                            validator: _num,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _fat,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Fat (g)',
                        border: OutlineInputBorder(),
                      ),
                      validator: _num,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save'),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
