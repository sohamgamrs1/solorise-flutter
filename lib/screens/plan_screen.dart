import 'package:flutter/material.dart';

import '../data/kitchen_store.dart';
import '../data/plan_math.dart';
import '../data/ai.dart';
import '../data/suggest.dart';
import '../widgets/reveal.dart';
import '../models/ai_plan.dart';
import '../data/store.dart';
import '../models/food.dart';
import '../theme/app_theme.dart';
import 'plan_questions.dart';
import 'scan_screen.dart';
import '../widgets/section_label.dart';

/// Targets on top, the plate underneath. One room, two halves.
class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final kitchen = KitchenScope.of(context);

    // the plan is built once, from three answers
    if (!store.planReady) {
      return SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
          child: PlanQuestions(onDone: () => setState(() {})),
        ),
      );
    }
    final math = PlanMath(
      age: store.age,
      heightCm: store.heightCm,
      weightKg: store.weightKg,
      experience: store.experience,
      goal: store.goal,
      daysPerWeek: store.daysPerWeek,
      focus: store.focus,
    );

    final totals = kitchen.totals;
    final target = math.calories;
    final percent = ((totals.kcal / target) * 100).clamp(0, 100).toDouble();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
        children: [
          ..._planSection(context, store, math),
          const SectionLabel('The kitchen'),
          const SizedBox(height: 8),
          Text('What you ate,\ncounted.', style: AppType.display.copyWith(fontSize: 32, height: 1.08)),
          const SizedBox(height: 18),

          // today
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.panel2,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SectionLabel('Today'),
                    const Spacer(),
                    Text(
                      '${totals.kcal} / $target kcal',
                      style: AppType.small.copyWith(fontSize: 11.5, color: AppColors.inkSoft),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: percent / 100),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 7,
                      backgroundColor: AppColors.panel3,
                      valueColor: AlwaysStoppedAnimation(AppColors.accent),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _macro('Protein', totals.protein, 173),
                    _macro('Carbs', totals.carbs, 296),
                    _macro('Fat', totals.fat, 74),
                  ],
                ),
              ],
            ),
          ),

          if (kitchen.today.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...kitchen.today.map((meal) => _MealRow(
                  key: ValueKey(meal.id),
                  meal: meal,
                  onLess: () => kitchen.changePortions(meal.id, -1),
                  onMore: () => kitchen.changePortions(meal.id, 1),
                  onRemove: () => kitchen.remove(meal.id),
                )),
          ],

          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              PageRouteBuilder(
                transitionDuration: pageDuration,
                pageBuilder: (_, animation, __) => FadeTransition(
                  opacity: animation,
                  child: const ScanScreen(),
                ),
              ),
            ),
            child: Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.accent),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.qr_code_scanner_rounded, size: 17, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Text(
                    'Log food in Scan',
                    style: AppType.body.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _planSection(BuildContext context, Store store, PlanMath math) {
    final suggestion = suggestWorkout(
      focus: store.focus,
      experience: store.experience,
      goal: store.goal,
      daysPerWeek: store.daysPerWeek,
    );

    return [
      const SectionLabel('Your plan'),
      const SizedBox(height: 10),
      Text.rich(
        TextSpan(
          text: 'Built from\n',
          style: AppType.display.copyWith(fontSize: 34, height: 1.05),
          children: [
            TextSpan(
              text: 'your answers',
              style: AppType.display.copyWith(
                fontSize: 34,
                height: 1.05,
                fontStyle: FontStyle.italic,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(
        'An estimate to start from — not a prescription. Change it as you learn.',
        style: AppType.body.copyWith(fontSize: 14, height: 1.5, color: AppColors.inkSoft),
      ),
      const SizedBox(height: 18),
      _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Analysis complete', style: AppType.display.copyWith(fontSize: 17)),
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: 150.0 * (math.youPercent / 100) + 40,
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.topCenter,
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${math.youPercent}%',
                            style: AppType.display.copyWith(fontSize: 15, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('You', style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: 150.0 * (math.averagePercent / 100) + 40,
                          decoration: BoxDecoration(
                            color: AppColors.panel3,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.topCenter,
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${math.averagePercent}%',
                            style: AppType.display.copyWith(fontSize: 15),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Average', style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Of the capacity you have today, you are using about ${math.youPercent}%. '
              'Most people your age use around ${math.averagePercent}%.',
              textAlign: TextAlign.center,
              style: AppType.body.copyWith(fontSize: 13, height: 1.5, color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.monitor_weight_outlined, size: 17, color: AppColors.accent),
                const SizedBox(width: 8),
                Text(
                  'BODY MASS INDEX',
                  style: AppType.small.copyWith(
                    fontSize: 10.5,
                    letterSpacing: 1.1,
                    color: AppColors.inkFaint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${math.bmi.toStringAsFixed(1)} · ${math.bmiLabel}',
              style: AppType.display.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: math.bmiPosition,
                minHeight: 7,
                backgroundColor: AppColors.panel3,
                valueColor: AlwaysStoppedAnimation(AppColors.accent),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Underweight · Normal · Overweight',
              style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
            ),
            const SizedBox(height: 14),
            _row('FITNESS LEVEL', store.experience),
            const SizedBox(height: 8),
            _row('GOAL', store.goal),
            const SizedBox(height: 8),
            _row('TARGET AREAS', math.targetAreas),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _card(
        child: Column(
          children: [
            Icon(Icons.local_fire_department_outlined, size: 20, color: AppColors.warn),
            const SizedBox(height: 6),
            Text(
              'YOUR CALORIE GOAL',
              style: AppType.small.copyWith(
                fontSize: 10.5,
                letterSpacing: 1.4,
                color: AppColors.inkFaint,
              ),
            ),
            const SizedBox(height: 8),
            Text('${math.calories} kcal', style: AppType.display.copyWith(fontSize: 32)),
            Text('per day', style: AppType.body.copyWith(fontSize: 12, color: AppColors.inkSoft)),
            const SizedBox(height: 18),
            Row(
              children: [
                _macroGoal('PROTEIN', '${math.protein}g'),
                _macroGoal('CARBS', '${math.carbs}g'),
                _macroGoal('FAT', '${math.fat}g'),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      const SectionLabel('Goals'),
      const SizedBox(height: 10),
      _card(
        child: Column(
          children: [
            Icon(Icons.water_drop_outlined, size: 20, color: AppColors.accent),
            const SizedBox(height: 6),
            Text(
              'YOUR WATER GOAL',
              style: AppType.small.copyWith(
                fontSize: 10.5,
                letterSpacing: 1.4,
                color: AppColors.inkFaint,
              ),
            ),
            const SizedBox(height: 8),
            Text('${math.waterLitres.toStringAsFixed(1)}L', style: AppType.display.copyWith(fontSize: 32)),
            Text('per day', style: AppType.body.copyWith(fontSize: 12, color: AppColors.inkSoft)),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _card(
              child: Column(
                children: [
                  Icon(Icons.timer_outlined, size: 18, color: AppColors.accent),
                  const SizedBox(height: 8),
                  Text('${math.workoutMinutes} min', style: AppType.display.copyWith(fontSize: 22)),
                  Text('workout', style: AppType.body.copyWith(fontSize: 11, color: AppColors.inkSoft)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _card(
              child: Column(
                children: [
                  Icon(Icons.hourglass_empty_rounded, size: 18, color: AppColors.warn),
                  const SizedBox(height: 8),
                  Text('${math.restSeconds ~/ 60 == 0 ? 1 : math.restSeconds ~/ 60} min',
                      style: AppType.display.copyWith(fontSize: 22)),
                  Text('rest between sets', style: AppType.body.copyWith(fontSize: 11, color: AppColors.inkSoft)),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _card(
        child: Center(
          child: Text('${store.daysPerWeek} workouts', style: AppType.display.copyWith(fontSize: 20)),
        ),
      ),
      const SizedBox(height: 20),
      const SectionLabel('Recommendations'),
      const SizedBox(height: 10),
      _advice('The system advice', math.advice),
      const SizedBox(height: 10),
      _advice('Food, in one line', math.foodLine),
      const SizedBox(height: 10),
      _advice('What not to do', PlanMath.notToDo),
      const SizedBox(height: 14),
      Text(
        'These are estimates from the numbers you gave. They are not medical advice — '
        'for a plan built around a condition, ask a doctor or a registered dietitian.',
        style: AppType.small.copyWith(fontSize: 11, height: 1.5, color: AppColors.inkFaint),
      ),
      const SizedBox(height: 18),
      GestureDetector(
        onTap: () => _editDetails(context, store),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.panel2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Icon(Icons.straighten_rounded, size: 16, color: AppColors.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your details · ${store.heightCm} cm · ${store.weightKg} kg · ${store.age} yrs',
                  style: AppType.body.copyWith(fontSize: 12.5),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 17, color: AppColors.inkFaint),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      const SectionLabel('Suggested workout'),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.panel2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.accent),
                const SizedBox(width: 8),
                Text('For ${store.focus.toLowerCase()}', style: AppType.display.copyWith(fontSize: 16)),
                const Spacer(),
                Text(
                  '${suggestion.fold<int>(0, (sum, move) => sum + move.sets)} sets',
                  style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...suggestion.asMap().entries.map((entry) {
              final move = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Text(
                      '${entry.key + 1}.',
                      style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkFaint),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(move.name, style: AppType.body.copyWith(fontSize: 13)),
                    ),
                    Text(
                      '${move.sets} sets × ${move.reps}',
                      style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () async {
                  // the model writes it when there is a key; the local
                  // suggestion stands in when there is not
                  final asked = await Ai.suggestPlan({
                    'focus': store.focus,
                    'experience': store.experience,
                    'goal': store.goal,
                    'daysPerWeek': store.daysPerWeek,
                    'age': store.age,
                    'gender': store.gender,
                  });
                  await store.saveAiPlan(asked ?? suggestion);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Added to the Workout section.',
                        style: AppType.body.copyWith(fontSize: 13, color: Colors.white),
                      ),
                      backgroundColor: AppColors.ink,
                    ),
                  );
                },
                child: Text(
                  'Generate with AI · Add to Workout',
                  style: AppType.body.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (store.aiPlan.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Already in Workout: ${store.aiPlan.length} exercises.',
                style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.accent),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      const SizedBox(height: 24),
    ];
  }

  Future<void> _editDetails(BuildContext context, Store store) async {
    var height = store.heightCm;
    var weight = store.weightKg;
    var age = store.age;

    Widget stepper(String label, int value, VoidCallback down, VoidCallback up) {
      return Row(
        children: [
          Expanded(
            child: Text(label, style: AppType.body.copyWith(fontSize: 13)),
          ),
          _tiny(Icons.remove_rounded, down),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('$value', style: AppType.display.copyWith(fontSize: 16)),
          ),
          _tiny(Icons.add_rounded, up),
        ],
      );
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your details', style: AppType.display.copyWith(fontSize: 22)),
              const SizedBox(height: 4),
              Text(
                'The plan and its numbers follow these.',
                style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
              ),
              const SizedBox(height: 16),
              stepper('Height (cm)', height, () => setSheet(() => height = (height - 1).clamp(120, 220)),
                  () => setSheet(() => height = (height + 1).clamp(120, 220))),
              const SizedBox(height: 12),
              stepper('Weight (kg)', weight, () => setSheet(() => weight = (weight - 1).clamp(30, 160)),
                  () => setSheet(() => weight = (weight + 1).clamp(30, 160))),
              const SizedBox(height: 12),
              stepper('Age', age, () => setSheet(() => age = (age - 1).clamp(13, 90)),
                  () => setSheet(() => age = (age + 1).clamp(13, 90))),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    'Save',
                    style: AppType.body.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved != true) return;
    await store.saveBody(
      age: age,
      heightCm: height,
      weightKg: weight,
      experience: store.experience,
      daysPerWeek: store.daysPerWeek,
      focus: store.focus,
    );
  }

  Widget _tiny(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: AppColors.line),
        ),
        child: Icon(icon, size: 14, color: AppColors.inkSoft),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppType.small.copyWith(fontSize: 10.5, letterSpacing: 1, color: AppColors.inkFaint),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppType.body.copyWith(fontSize: 12.5),
          ),
        ),
      ],
    );
  }

  Widget _advice(String title, String body) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 15, color: AppColors.accent),
              const SizedBox(width: 8),
              Text(title, style: AppType.display.copyWith(fontSize: 15)),
            ],
          ),
          const SizedBox(height: 10),
          Text(body, style: AppType.body.copyWith(fontSize: 13, height: 1.55, color: AppColors.inkSoft)),
        ],
      ),
    );
  }

  Widget _macro(String label, double value, double goal) {
    return Column(
      children: [
        Text(
          '${value.toStringAsFixed(0)}/${goal.toStringAsFixed(0)}',
          style: AppType.small.copyWith(fontSize: 12.5, color: AppColors.ink),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppType.small.copyWith(fontSize: 9, color: AppColors.inkFaint)),
      ],
    );
  }

  /// The plan's own macro columns: a label, a figure, "per day".
  Widget _macroGoal(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Icon(Icons.grain_rounded, size: 15, color: AppColors.accent),
          const SizedBox(height: 6),
          Text(
            label,
            style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.2, color: AppColors.inkFaint),
          ),
          const SizedBox(height: 6),
          Text(value, style: AppType.display.copyWith(fontSize: 19)),
          Text('per day', style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint)),
        ],
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow({
    super.key,
    required this.meal,
    required this.onLess,
    required this.onMore,
    required this.onRemove,
  });

  final Meal meal;
  final VoidCallback onLess;
  final VoidCallback onMore;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meal.name, style: AppType.body.copyWith(fontSize: 13)),
                  Text(meal.serving, style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint)),
                ],
              ),
            ),
            _mini('−', onLess),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('${meal.kcal}', style: AppType.small.copyWith(fontSize: 12.5, color: AppColors.ink)),
            ),
            _mini('+', onMore),
            const SizedBox(width: 6),
            _mini('×', onRemove),
          ],
        ),
      ),
    );
  }

  Widget _mini(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line),
        ),
        child: Text(label, style: AppType.small.copyWith(fontSize: 13, color: AppColors.inkSoft)),
      ),
    );
  }
}

