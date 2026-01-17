import 'package:flutter/material.dart';

import '../core/storage/auth_storage.dart';
import '../features/auth/login_page.dart';
import '../features/goals/goal_page.dart';
import '../features/goals/goal_storage.dart';
import '../features/profile/health_profile_page.dart';
import '../features/profile/health_profile_storage.dart';
import 'main_shell.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<_GateState> _resolve() async {
    final token = await AuthStorage.getToken();
    final hasToken = token != null && token.isNotEmpty;

    if (!hasToken) return _GateState.needLogin;

    final profile = await HealthProfileStorage.load();
    if (profile == null) return _GateState.needProfile;

    final goal = await GoalStorage.load();
    if (goal == null) return _GateState.needGoal;

    return _GateState.ready;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_GateState>(
      future: _resolve(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final state = snap.data ?? _GateState.needLogin;

        switch (state) {
          case _GateState.needLogin:
            return const LoginPage();
          case _GateState.needProfile:
            return const HealthProfilePage(afterSaveGoToGoal: true);
          case _GateState.needGoal:
            return const GoalSettingPage(afterSaveGoHome: true);
          case _GateState.ready:
            return const MainShell();
        }
      },
    );
  }
}

enum _GateState { needLogin, needProfile, needGoal, ready }
