class FoodItem {
  final String id;
  final String name;

  // per serving
  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  final String unit; // e.g. serving, bowl, plate, piece

  const FoodItem({
    required this.id,
    required this.name,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.unit,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kcal': kcal,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'unit': unit,
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      kcal: (json['kcal'] as num?)?.toDouble() ?? 0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0,
      unit: (json['unit'] ?? 'serving').toString(),
    );
  }
}
