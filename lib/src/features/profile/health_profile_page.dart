import 'package:flutter/material.dart';

import '../goals/goal_page.dart';
import 'health_profile_model.dart';
import 'health_profile_storage.dart';

class HealthProfilePage extends StatefulWidget {
  const HealthProfilePage({super.key, this.afterSaveGoToGoal = true});

  final bool afterSaveGoToGoal;

  @override
  State<HealthProfilePage> createState() => _HealthProfilePageState();
}

class _HealthProfilePageState extends State<HealthProfilePage> {
  final _formKey = GlobalKey<FormState>();

  String _gender = 'male';
  String _activity = 'moderate';

  final _ageCtrl = TextEditingController(text: '18');
  final _weightCtrl = TextEditingController(text: '60');
  final _heightCtrl = TextEditingController(text: '170');

  bool _loading = false;

  @override
  void dispose() {
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  String _activityLabel(String v) {
    switch (v) {
      case 'sedentary':
        return 'นั่งทำงาน/ไม่ค่อยออกกำลัง';
      case 'light':
        return 'ออกกำลังเล็กน้อย 1-3 วัน/สัปดาห์';
      case 'moderate':
        return 'ปานกลาง 3-5 วัน/สัปดาห์';
      case 'active':
        return 'หนัก 6-7 วัน/สัปดาห์';
      case 'very_active':
        return 'หนักมาก/งานใช้แรงกาย';
      default:
        return v;
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    final profile = HealthProfile(
      gender: _gender,
      age: int.parse(_ageCtrl.text.trim()),
      weightKg: double.parse(_weightCtrl.text.trim()),
      heightCm: double.parse(_heightCtrl.text.trim()),
      activityLevel: _activity,
    );

    await HealthProfileStorage.save(profile);

    if (!mounted) return;
    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('บันทึกข้อมูลสุขภาพแล้ว')),
    );

    if (widget.afterSaveGoToGoal) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
            builder: (_) => const GoalSettingPage(afterSaveGoHome: true)),
      );
    } else {
      Navigator.of(context).pop(true);
    }
  }

  String? _reqInt(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'จำเป็นต้องกรอก';
    final n = int.tryParse(t);
    if (n == null) return 'กรอกเป็นตัวเลข';
    if (n <= 0) return 'ต้องมากกว่า 0';
    return null;
  }

  String? _reqDouble(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'จำเป็นต้องกรอก';
    final n = double.tryParse(t);
    if (n == null) return 'กรอกเป็นตัวเลข';
    if (n <= 0) return 'ต้องมากกว่า 0';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Health Profile')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('กรอกข้อมูลเพื่อใช้คำนวณพลังงานที่เหมาะสมต่อวัน'),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('เพศ',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'male', label: Text('ชาย')),
                            ButtonSegment(value: 'female', label: Text('หญิง')),
                          ],
                          selected: {_gender},
                          onSelectionChanged: (set) =>
                              setState(() => _gender = set.first),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _ageCtrl,
                        keyboardType: TextInputType.number,
                        validator: _reqInt,
                        decoration: const InputDecoration(
                          labelText: 'อายุ (ปี)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _weightCtrl,
                        keyboardType: TextInputType.number,
                        validator: _reqDouble,
                        decoration: const InputDecoration(
                          labelText: 'น้ำหนัก (กก.)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _heightCtrl,
                  keyboardType: TextInputType.number,
                  validator: _reqDouble,
                  decoration: const InputDecoration(
                    labelText: 'ส่วนสูง (ซม.)',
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
                        const Text('ระดับกิจกรรม',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _activity,
                          items: const [
                            DropdownMenuItem(
                                value: 'sedentary', child: Text('Sedentary')),
                            DropdownMenuItem(
                                value: 'light', child: Text('Light')),
                            DropdownMenuItem(
                                value: 'moderate', child: Text('Moderate')),
                            DropdownMenuItem(
                                value: 'active', child: Text('Active')),
                            DropdownMenuItem(
                                value: 'very_active',
                                child: Text('Very Active')),
                          ],
                          onChanged: (v) =>
                              setState(() => _activity = v ?? 'moderate'),
                          decoration: const InputDecoration(
                              border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 8),
                        Text(_activityLabel(_activity)),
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
                      : const Icon(Icons.arrow_forward),
                  label: const Text('Next: Goal Setting'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
