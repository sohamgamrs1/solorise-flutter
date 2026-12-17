import 'package:flutter/material.dart';

import '../data/kitchen_store.dart';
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
    final totals = kitchen.totals;
    const target = 2470;
    final percent = ((totals.kcal / target) * 100).clamp(0, 100).toDouble();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
        children: [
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

