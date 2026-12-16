/// One thing you eat, in the portion people actually use.
class Food {
  const Food({
    required this.name,
    required this.serving,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.group,
  });

  final String name;
  final String serving;
  final int kcal;
  final double protein;
  final double carbs;
  final double fat;
  final String group;
}

/// A meal that has been logged today.
class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.serving,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.portions,
    required this.base,
  });

  final String id;
  final String name;
  final String serving;
  final int kcal;
  final double protein;
  final double carbs;
  final double fat;
  final int portions;
  final Food base;

  Meal withPortions(int next) {
    final count = next.clamp(1, 9);
    return Meal(
      id: id,
      name: name,
      serving: count == 1 ? base.serving : '$count × ${base.serving}',
      kcal: (base.kcal * count).round(),
      protein: double.parse((base.protein * count).toStringAsFixed(1)),
      carbs: double.parse((base.carbs * count).toStringAsFixed(1)),
      fat: double.parse((base.fat * count).toStringAsFixed(1)),
      portions: count,
      base: base,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'serving': serving,
        'kcal': kcal,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'portions': portions,
        'base': {
          'name': base.name,
          'serving': base.serving,
          'kcal': base.kcal,
          'protein': base.protein,
          'carbs': base.carbs,
          'fat': base.fat,
          'group': base.group,
        },
      };

  factory Meal.fromJson(Map<String, dynamic> json) {
    final base = json['base'] as Map<String, dynamic>? ?? const {};
    return Meal(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      serving: json['serving'] as String? ?? '',
      kcal: (json['kcal'] as num?)?.toInt() ?? 0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0,
      portions: (json['portions'] as num?)?.toInt() ?? 1,
      base: Food(
        name: base['name'] as String? ?? '',
        serving: base['serving'] as String? ?? '',
        kcal: (base['kcal'] as num?)?.toInt() ?? 0,
        protein: (base['protein'] as num?)?.toDouble() ?? 0,
        carbs: (base['carbs'] as num?)?.toDouble() ?? 0,
        fat: (base['fat'] as num?)?.toDouble() ?? 0,
        group: base['group'] as String? ?? 'Other',
      ),
    );
  }
}

/// The day's totals.
class Totals {
  const Totals({this.kcal = 0, this.protein = 0, this.carbs = 0, this.fat = 0});

  final int kcal;
  final double protein;
  final double carbs;
  final double fat;

  static Totals of(List<Meal> meals) {
    var kcal = 0;
    var protein = 0.0;
    var carbs = 0.0;
    var fat = 0.0;
    for (final meal in meals) {
      kcal += meal.kcal;
      protein += meal.protein;
      carbs += meal.carbs;
      fat += meal.fat;
    }
    return Totals(
      kcal: kcal,
      protein: double.parse(protein.toStringAsFixed(1)),
      carbs: double.parse(carbs.toStringAsFixed(1)),
      fat: double.parse(fat.toStringAsFixed(1)),
    );
  }
}
