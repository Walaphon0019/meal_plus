import 'package:flutter/material.dart';

import '../../app/main_shell.dart';
import 'goal_model.dart';
import 'goal_storage.dart';

class GoalSettingPage extends StatefulWidget {
  const GoalSettingPage({super.key, this.afterSaveGoHome = true});

  final bool afterSaveGoHome;

  @override
  State<GoalSettingPage> createState() => _GoalSettingPageState();
}

class _GoalSettingPageState extends State<GoalSettingPage> {
  final _formKey = GlobalKey<FormState>();

  String _goalType = 'maintain'; // lose / maintain / gain
  String _pace = 'normal'; // slow / normal / fast
  final _targetWeightCtrl = TextEditingController(text: '60');

  bool _loading = false;

  @override
  void dispose() {
    _targetWeightCtrl.dispose();
    super.dispose();
  }

  String _goalLabel(String v) {
    switch (v) {
      case 'lose':
        return 'ลดน้ำหนัก';
      case 'maintain':
        return 'คงน้ำหนัก';
      case 'gain':
        return 'เพิ่มน้ำหนัก';
      default:
        return v;
    }
  }

  String _paceLabel(String v) {
    switch (v) {
      case 'slow':
        return 'ช้า (แนะนำสำหรับเริ่มต้น)';
      case 'normal':
        return 'ปานกลาง (สมดุล)';
      case 'fast':
        return 'เร็ว (ท้าทาย)';
      default:
        return v;
    }
  }

  String? _reqDouble(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'จำเป็นต้องกรอก';
    final n = double.tryParse(t);
    if (n == null) return 'กรอกเป็นตัวเลข';
    if (n <= 0) return 'ต้องมากกว่า 0';
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    final goal = Goal(
      goalType: _goalType,
      pace: _pace,
      targetWeightKg: double.parse(_targetWeightCtrl.text.trim()),
    );

    await GoalStorage.save(goal);

    if (!mounted) return;
    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('บันทึกเป้าหมายแล้ว')),
    );

    if (widget.afterSaveGoHome) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Goal Setting')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('ตั้งเป้าหมายเพื่อใช้คำนวณแคลอรี่ที่เหมาะสมต่อวัน'),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('เป้าหมาย',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'lose', label: Text('ลด')),
                            ButtonSegment(value: 'maintain', label: Text('คง')),
                            ButtonSegment(value: 'gain', label: Text('เพิ่ม')),
                          ],
                          selected: {_goalType},
                          onSelectionChanged: (set) =>
                              setState(() => _goalType = set.first),
                        ),
                        const SizedBox(height: 8),
                        Text(_goalLabel(_goalType)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _targetWeightCtrl,
                  keyboardType: TextInputType.number,
                  validator: _reqDouble,
                  decoration: const InputDecoration(
                    labelText: 'น้ำหนักเป้าหมาย (กก.)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('ความเร็วในการเปลี่ยนน้ำหนัก',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _pace,
                          items: const [
                            DropdownMenuItem(
                                value: 'slow', child: Text('Slow')),
                            DropdownMenuItem(
                                value: 'normal', child: Text('Normal')),
                            DropdownMenuItem(
                                value: 'fast', child: Text('Fast')),
                          ],
                          onChanged: (v) =>
                              setState(() => _pace = v ?? 'normal'),
                          decoration: const InputDecoration(
                              border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 8),
                        Text(_paceLabel(_pace)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _loading ? null : _save,
                  icon: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.check),
                  label: const Text('Save & Go Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
