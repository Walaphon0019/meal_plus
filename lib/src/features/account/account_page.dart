import 'package:flutter/material.dart';

import '../../core/storage/auth_storage.dart';
import '../auth/login_page.dart';
import '../settings/macro_settings_page.dart';
import '../profile/pages/edit_profile_page.dart';
import '../goals/pages/goal_settings_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  Future<void> _logout(BuildContext context) async {
    // ✅ แนะนำ: logout แค่ auth token / session เท่านั้น
    await AuthStorage.clear();

    // ❌ อย่าล้าง HealthProfile/Goal/Macro settings ไม่งั้น login ใหม่ต้องกรอกใหม่ทุกครั้ง
    // await HealthProfileStorage.clear();
    // await GoalStorage.clear();
    // await MacroSettingsStorage.clear();

    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _openProfile(BuildContext context) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const EditProfilePage()),
    );
    if (!context.mounted) return;
    if (changed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated ✅')),
      );
    }
  }

  Future<void> _openGoal(BuildContext context) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const GoalSettingsPage()),
    );
    if (!context.mounted) return;
    if (changed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Goal updated ✅')),
      );
    }
  }

  Future<void> _openMacroSettings(BuildContext context) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const MacroSettingsPage()),
    );
    if (!context.mounted) return;
    if (changed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Macro settings updated ✅ ไปดูที่ Summary ได้เลย')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CircleAvatar(radius: 44, child: Icon(Icons.person, size: 48)),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Guest / Demo User',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit Profile'),
                subtitle: const Text('อายุ/ส่วนสูง/น้ำหนัก/เพศ/กิจกรรม'),
                onTap: () => _openProfile(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Goal Settings'),
                subtitle: const Text(
                    'ลด/คง/เพิ่มน้ำหนัก + ความเร็ว + เป้าหมายน้ำหนัก'),
                onTap: () => _openGoal(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.tune),
                title: const Text('Macro Settings'),
                subtitle: const Text('ปรับสัดส่วน Protein/Carbs/Fat'),
                onTap: () => _openMacroSettings(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () => _logout(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
