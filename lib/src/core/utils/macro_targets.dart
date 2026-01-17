class MacroTargets {
  final double proteinG;
  final double carbsG;
  final double fatG;

  const MacroTargets({
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });
}

class MacroTargetCalculator {
  static MacroTargets fromCalories(
    double targetCalories, {
    required double proteinRatio,
    required double carbsRatio,
    required double fatRatio,
  }) {
    if (targetCalories <= 0) {
      return const MacroTargets(proteinG: 0, carbsG: 0, fatG: 0);
    }

    final proteinKcal = targetCalories * proteinRatio;
    final carbsKcal = targetCalories * carbsRatio;
    final fatKcal = targetCalories * fatRatio;

    return MacroTargets(
      proteinG: proteinKcal / 4.0,
      carbsG: carbsKcal / 4.0,
      fatG: fatKcal / 9.0,
    );
  }
}
