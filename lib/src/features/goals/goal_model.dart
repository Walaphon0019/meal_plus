class Goal {
  final String goalType; // lose / maintain / gain
  final double targetWeightKg;
  final String pace; // slow / normal / fast

  const Goal({
    required this.goalType,
    required this.targetWeightKg,
    required this.pace,
  });

  Map<String, dynamic> toJson() => {
        'goalType': goalType,
        'targetWeightKg': targetWeightKg,
        'pace': pace,
      };

  static Goal fromJson(Map<String, dynamic> json) {
    return Goal(
      goalType: (json['goalType'] ?? 'maintain') as String,
      targetWeightKg: (json['targetWeightKg'] ?? 60.0) is num
          ? (json['targetWeightKg'] as num).toDouble()
          : double.tryParse('${json['targetWeightKg']}') ?? 60.0,
      pace: (json['pace'] ?? 'normal') as String,
    );
  }
}
