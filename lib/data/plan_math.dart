/// The arithmetic behind the plan: BMI, the calorie goal, the macros, the water.
/// Every number here is an estimate, and the screens say so.
class PlanMath {
  const PlanMath({
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.experience,
    required this.goal,
    required this.daysPerWeek,
    required this.focus,
  });

  final int age;
  final int heightCm;
  final int weightKg;
  final String experience;
  final String goal;
  final int daysPerWeek;
  final String focus;

  double get heightM => heightCm / 100;

  double get bmi => weightKg / (heightM * heightM);

  String get bmiLabel {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  /// Where the marker sits on the underweight → obese bar, 0 to 1.
  double get bmiPosition => ((bmi - 14) / (40 - 14)).clamp(0.0, 1.0);

  /// Mifflin–St Jeor, then the goal's adjustment.
  int get calories {
    final base = 10 * weightKg + 6.25 * heightCm - 5 * age + 5;
    final activity = switch (daysPerWeek) {
      <= 2 => 1.30,
      3 => 1.40,
      4 => 1.48,
      5 => 1.56,
      _ => 1.64,
    };
    final adjusted = switch (goal) {
      'Lose fat' => base * activity - 400,
      'Build muscle' => base * activity + 250,
      _ => base * activity,
    };
    return (adjusted / 10).round() * 10;
  }

  int get protein => (weightKg * 2.0).round();
  int get fat => ((calories * 0.26) / 9).round();
  int get carbs => (((calories - protein * 4 - fat * 9) / 4).clamp(0, 1000)).round();

  /// 35 ml per kilo, rounded to a tenth of a litre.
  double get waterLitres => ((weightKg * 0.035) * 10).round() / 10;

  int get workoutMinutes => switch (experience) {
        'Never trained' => 20,
        'Beginner' => 30,
        'Intermediate' => 40,
        _ => 50,
      };

  int get restSeconds => experience == 'Advanced' ? 60 : 45;

  /// How much of the capacity they have is being used — the "you" bar.
  int get youPercent {
    final training = (daysPerWeek / 7 * 55).clamp(0, 55);
    final level = switch (experience) {
      'Never trained' => 4,
      'Beginner' => 12,
      'Intermediate' => 20,
      _ => 26,
    };
    return (training + level + 18).clamp(10, 96).round();
  }

  int get averagePercent => (youPercent * 0.57).clamp(8, 90).round();

  String get targetAreas {
    if (focus == 'Full body') {
      return 'Full Body, Chest, Back, Arms, Shoulders, Abs, Legs, Cardio';
    }
    return '$focus, Full Body, Chest, Abs, Legs';
  }

  String get advice =>
      'Keep $daysPerWeek sessions a week at $workoutMinutes minutes, mostly '
      '${focus.toLowerCase()}. At $calories kcal and ${protein}g of protein you hold what you '
      'have while getting stronger.';

  String get foodLine =>
      'Roughly ${protein}g protein, ${carbs}g carbs and ${fat}g fat a day. Build plates '
      'around a palm of protein, a fist of vegetables, a cupped hand of carbs and a thumb '
      'of fat. Drink about ${waterLitres.toStringAsFixed(1)} litres.';

  static const notToDo =
      'No supplements are required to start. Protein powder is food, not magic; creatine '
      'is the only one with a deep evidence base, and only after the basics are steady. '
      'Nothing here replaces a doctor — if something hurts, stop and ask one.';
}
