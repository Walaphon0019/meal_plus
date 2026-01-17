class HealthProfile {
  final String gender; // 'male' | 'female'
  final int age;
  final double weightKg;
  final double heightCm;
  final String activityLevel; // sedentary/light/moderate/active/very_active

  const HealthProfile({
    required this.gender,
    required this.age,
    required this.weightKg,
    required this.heightCm,
    required this.activityLevel,
  });

  Map<String, dynamic> toJson() => {
        'gender': gender,
        'age': age,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'activityLevel': activityLevel,
      };

  static HealthProfile fromJson(Map<String, dynamic> json) {
    return HealthProfile(
      gender: (json['gender'] ?? 'male') as String,
      age: (json['age'] ?? 18) as int,
      weightKg: (json['weightKg'] ?? 60.0) is num
          ? (json['weightKg'] as num).toDouble()
          : double.tryParse('${json['weightKg']}') ?? 60.0,
      heightCm: (json['heightCm'] ?? 170.0) is num
          ? (json['heightCm'] as num).toDouble()
          : double.tryParse('${json['heightCm']}') ?? 170.0,
      activityLevel: (json['activityLevel'] ?? 'moderate') as String,
    );
  }
}
