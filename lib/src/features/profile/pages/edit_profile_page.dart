import 'package:flutter/material.dart';

import '../health_profile_model.dart';
import '../health_profile_storage.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final _ageCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  String _gender = 'male'; // male/female
  String _activity = 'moderate'; // sedentary/light/moderate/active/very_active

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final p = await HealthProfileStorage.load();
    final profile = p ??
        const HealthProfile(
          age: 25,
          heightCm: 170,
          weightKg: 70,
          gender: 'male',
          activityLevel: 'moderate',
        );

    _ageCtrl.text = profile.age.toString();
    _heightCtrl.text = profile.heightCm.toStringAsFixed(0);
    _weightCtrl.text = profile.weightKg.toStringAsFixed(1);
    _gender = profile.gender;
    _activity = profile.activityLevel;

    if (!mounted) return;
    setState(() => _loading = false);
  }

  String? _reqNum(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'ต้องกรอก';
    if (double.tryParse(t) == null) return 'ต้องเป็นตัวเลข';
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final age = int.tryParse(_ageCtrl.text.trim()) ?? 0;
    final height = double.tryParse(_heightCtrl.text.trim()) ?? 0;
    final weight = double.tryParse(_weightCtrl.text.trim()) ?? 0;

    if (age <= 0 || height <= 0 || weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ค่าต้องมากกว่า 0')),
      );
      return;
    }

    final profile = HealthProfile(
      age: age,
      heightCm: height,
      weightKg: weight,
      gender: _gender,
      activityLevel: _activity,
    );

    await HealthProfileStorage.save(profile);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved ✅')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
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
                      'Health Profile',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _ageCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Age (ปี)',
                        border: OutlineInputBorder(),
                      ),
                      validator: _reqNum,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _heightCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Height (cm)',
                        border: OutlineInputBorder(),
                      ),
                      validator: _reqNum,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _weightCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Weight (kg)',
                        border: OutlineInputBorder(),
                      ),
                      validator: _reqNum,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: const InputDecoration(
                        labelText: 'Gender',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'male', child: Text('Male')),
                        DropdownMenuItem(
                            value: 'female', child: Text('Female')),
                      ],
                      onChanged: (v) => setState(() => _gender = v ?? 'male'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _activity,
                      decoration: const InputDecoration(
                        labelText: 'Activity level',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'sedentary',
                            child: Text('Sedentary (น้อยมาก)')),
                        DropdownMenuItem(
                            value: 'light', child: Text('Light (เบา)')),
                        DropdownMenuItem(
                            value: 'moderate',
                            child: Text('Moderate (ปานกลาง)')),
                        DropdownMenuItem(
                            value: 'active', child: Text('Active (หนัก)')),
                        DropdownMenuItem(
                            value: 'very_active',
                            child: Text('Very active (หนักมาก)')),
                      ],
                      onChanged: (v) =>
                          setState(() => _activity = v ?? 'moderate'),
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
