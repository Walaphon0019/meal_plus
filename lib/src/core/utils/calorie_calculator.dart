import '../../features/goals/goal_model.dart';
import '../../features/profile/health_profile_model.dart';

class CalorieResult {
  final double bmr;
  final double tdee;
  final double targetCalories;

  const CalorieResult({
    required this.bmr,
    required this.tdee,
    required this.targetCalories,
  });
}

class CalorieCalculator {
  /// Mifflin-St Jeor
  /// male: 10W + 6.25H - 5A + 5
  /// female: 10W + 6.25H - 5A - 161
  static double bmr(HealthProfile p) {
    final base = 10 * p.weightKg + 6.25 * p.heightCm - 5 * p.age;
    if (p.gender == 'female') return base - 161;
    return base + 5;
  }

  static double activityFactor(String level) {
    switch (level) {
      case 'sedentary':
        return 1.2;
      case 'light':
        return 1.375;
      case 'moderate':
        return 1.55;
      case 'active':
        return 1.725;
      case 'very_active':
        return 1.9;
      default:
        return 1.55;
    }
  }

  static double tdee(HealthProfile p) =>
      bmr(p) * activityFactor(p.activityLevel);

  /// pace:
  /// slow: 250, normal: 500, fast: 750
  static double targetCalories({
    required double tdeeValue,
    required Goal goal,
  }) {
    double delta;
    switch (goal.pace) {
      case 'slow':
        delta = 250;
        break;
      case 'fast':
        delta = 750;
        break;
      case 'normal':
      default:
        delta = 500;
        break;
    }

    if (goal.goalType == 'lose') return tdeeValue - delta;
    if (goal.goalType == 'gain') return tdeeValue + delta;
    return tdeeValue;
  }

  static CalorieResult calculate({
    required HealthProfile profile,
    required Goal goal,
  }) {
    final b = bmr(profile);
    final t = tdee(profile);
    final target = targetCalories(tdeeValue: t, goal: goal);
    return CalorieResult(bmr: b, tdee: t, targetCalories: target);
  }
}
