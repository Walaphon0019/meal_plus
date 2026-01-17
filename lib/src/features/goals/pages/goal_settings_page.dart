import 'package:flutter/material.dart';

import '../goal_model.dart';
import '../goal_storage.dart';
import '../../profile/health_profile_storage.dart';

class GoalSettingsPage extends StatefulWidget {
  const GoalSettingsPage({super.key});

  @override
  State<GoalSettingsPage> createState() => _GoalSettingsPageState();
}

class _GoalSettingsPageState extends State<GoalSettingsPage> {
  final _formKey = GlobalKey<FormState>();

  bool _loading = true;

  String _goalType = 'maintain'; // lose/maintain/gain
  String _pace = 'normal'; // slow/normal/fast
  final _targetWeightCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final g = await GoalStorage.load();
    final profile = await HealthProfileStorage.load();

    _goalType = g?.goalType ?? 'maintain';
    _pace = g?.pace ?? 'normal';

    final defaultTarget = g?.targetWeightKg ?? profile?.weightKg ?? 70.0;
    _targetWeightCtrl.text = defaultTarget.toStringAsFixed(1);

    if (!mounted) return;
    setState(() => _loading = false);
  }

  String? _reqNum(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'ต้องกรอก';
    final n = double.tryParse(t);
    if (n == null) return 'ต้องเป็นตัวเลข';
    if (n <= 0) return 'ต้องมากกว่า 0';
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final targetW = double.parse(_targetWeightCtrl.text.trim());

    final goal = Goal(
      goalType: _goalType,
      pace: _pace,
      targetWeightKg: targetW,
    );

    await GoalStorage.save(goal);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Goal saved ✅')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _targetWeightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Goal Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your goal',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _goalType,
                      decoration: const InputDecoration(
                        labelText: 'Goal type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'lose', child: Text('Lose weight')),
                        DropdownMenuItem(
                            value: 'maintain', child: Text('Maintain')),
                        DropdownMenuItem(
                            value: 'gain', child: Text('Gain weight')),
                      ],
                      onChanged: (v) =>
                          setState(() => _goalType = v ?? 'maintain'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _pace,
                      decoration: const InputDecoration(
                        labelText: 'Pace',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'slow', child: Text('Slow (~250 kcal/day)')),
                        DropdownMenuItem(
                            value: 'normal',
                            child: Text('Normal (~500 kcal/day)')),
                        DropdownMenuItem(
                            value: 'fast', child: Text('Fast (~750 kcal/day)')),
                      ],
                      onChanged: (v) => setState(() => _pace = v ?? 'normal'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _targetWeightCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Target weight (kg)',
                        border: OutlineInputBorder(),
                      ),
                      validator: _reqNum,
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
          ),
        ],
      ),
    );
  }
}
