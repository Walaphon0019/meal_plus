import 'package:flutter/material.dart';
import 'macro_settings_storage.dart';

class MacroSettingsPage extends StatefulWidget {
  const MacroSettingsPage({super.key});

  @override
  State<MacroSettingsPage> createState() => _MacroSettingsPageState();
}

class _MacroSettingsPageState extends State<MacroSettingsPage> {
  final _formKey = GlobalKey<FormState>();

  final _pCtrl = TextEditingController();
  final _cCtrl = TextEditingController();
  final _fCtrl = TextEditingController();

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final split = await MacroSettingsStorage.load();
    _pCtrl.text = split.protein.toStringAsFixed(0);
    _cCtrl.text = split.carbs.toStringAsFixed(0);
    _fCtrl.text = split.fat.toStringAsFixed(0);
    if (!mounted) return;
    setState(() => _loading = false);
  }

  double? _parse(String v) => double.tryParse(v.trim());

  String? _validatePct(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'ต้องกรอก';
    final n = double.tryParse(t);
    if (n == null) return 'ต้องเป็นตัวเลข';
    if (n < 0) return 'ต้องไม่ติดลบ';
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final p = _parse(_pCtrl.text) ?? 0;
    final c = _parse(_cCtrl.text) ?? 0;
    final f = _parse(_fCtrl.text) ?? 0;

    final total = p + c + f;
    if ((total - 100).abs() > 0.001) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'รวมกันต้องเท่ากับ 100% (ตอนนี้ = ${total.toStringAsFixed(0)}%)')),
      );
      return;
    }

    await MacroSettingsStorage.save(MacroSplit(protein: p, carbs: c, fat: f));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved ✅')),
    );
    Navigator.of(context)
        .pop(true); // ส่งค่า true กลับให้หน้าเดิมรู้ว่าเปลี่ยนแล้ว
  }

  Future<void> _resetDefault() async {
    await MacroSettingsStorage.save(MacroSplit.defaultSplit);
    _pCtrl.text = '30';
    _cCtrl.text = '40';
    _fCtrl.text = '30';
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reset to default (30/40/30)')),
    );
  }

  @override
  void dispose() {
    _pCtrl.dispose();
    _cCtrl.dispose();
    _fCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Macro Settings'),
        actions: [
          TextButton(
            onPressed: _resetDefault,
            child: const Text('Reset'),
          ),
        ],
      ),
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
                      'Set macro split (%)',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    _pctField(label: 'Protein %', controller: _pCtrl),
                    const SizedBox(height: 12),
                    _pctField(label: 'Carbs %', controller: _cCtrl),
                    const SizedBox(height: 12),
                    _pctField(label: 'Fat %', controller: _fCtrl),
                    const SizedBox(height: 16),
                    const Text(
                      'Note: Protein/Carbs = 4 kcal/g, Fat = 9 kcal/g\nรวม % ต้องเท่ากับ 100',
                      style: TextStyle(fontSize: 12),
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

  Widget _pctField({
    required String label,
    required TextEditingController controller,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixText: '%',
      ),
      validator: _validatePct,
    );
  }
}
