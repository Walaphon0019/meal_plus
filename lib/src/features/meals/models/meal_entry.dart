class MealEntry {
  final String foodId;
  final String foodName;

  final double kcalPerServing;
  final double proteinPerServing;
  final double carbsPerServing;
  final double fatPerServing;

  final double servings;
  final DateTime createdAt;

  const MealEntry({
    required this.foodId,
    required this.foodName,
    required this.kcalPerServing,
    required this.proteinPerServing,
    required this.carbsPerServing,
    required this.fatPerServing,
    required this.servings,
    required this.createdAt,
  });

  double get totalKcal => kcalPerServing * servings;
  double get totalProtein => proteinPerServing * servings;
  double get totalCarbs => carbsPerServing * servings;
  double get totalFat => fatPerServing * servings;

  Map<String, dynamic> toJson() => {
        'foodId': foodId,
        'foodName': foodName,
        'kcalPerServing': kcalPerServing,
        'proteinPerServing': proteinPerServing,
        'carbsPerServing': carbsPerServing,
        'fatPerServing': fatPerServing,
        'servings': servings,
        'createdAt': createdAt.toIso8601String(),
      };

  static MealEntry fromJson(Map<String, dynamic> json) {
    double _toDouble(dynamic v, double fallback) {
      if (v is num) return v.toDouble();
      return double.tryParse('$v') ?? fallback;
    }

    return MealEntry(
      foodId: (json['foodId'] ?? '') as String,
      foodName: (json['foodName'] ?? '') as String,
      kcalPerServing: _toDouble(json['kcalPerServing'], 0),
      proteinPerServing: _toDouble(json['proteinPerServing'], 0),
      carbsPerServing: _toDouble(json['carbsPerServing'], 0),
      fatPerServing: _toDouble(json['fatPerServing'], 0),
      servings: _toDouble(json['servings'], 1),
      createdAt: DateTime.tryParse('${json['createdAt']}') ?? DateTime.now(),
    );
  }
}
