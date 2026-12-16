import 'package:flutter/material.dart';

import '../data/food_data.dart';
import '../data/kitchen_store.dart';
import '../models/food.dart';
import '../theme/app_theme.dart';

/// Targets on top, the plate underneath. One room, two halves.
class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  String _group = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final kitchen = KitchenScope.of(context);
    final totals = kitchen.totals;
    final target = 2470;
    final percent = ((totals.kcal / target) * 100).clamp(0, 100).toDouble();

    final shown = foods
        .where((food) => _group == 'All' ? true : food.group == _group)
        .where((food) => _query.isEmpty ? true : food.name.toLowerCase().contains(_query.toLowerCase()))
        .take(24)
        .toList(growable: false);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
        children: [
          Text('THE KITCHEN', style: AppType.small.copyWith(fontSize: 10, letterSpacing: 2, color: AppColors.inkFaint)),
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
                    Text('TODAY', style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkFaint)),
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
                      valueColor: const AlwaysStoppedAnimation(AppColors.accent),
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

          const SizedBox(height: 18),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            style: AppType.body.copyWith(fontSize: 13.5),
            decoration: InputDecoration(
              hintText: 'Roti, dal, paneer, chai…',
              hintStyle: AppType.body.copyWith(fontSize: 13, color: AppColors.inkFaint),
              prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.inkFaint),
              filled: true,
              fillColor: AppColors.panel2,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.line),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: foodGroups.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final group = foodGroups[index];
                final active = _group == group;
                return GestureDetector(
                  onTap: () => setState(() => _group = group),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: active ? AppColors.accent.withValues(alpha: 0.12) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: active ? AppColors.accent : AppColors.line),
                    ),
                    child: Text(
                      group,
                      style: AppType.body.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: active ? AppColors.accent : AppColors.inkSoft,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          ...shown.map((food) => _FoodRow(
                key: ValueKey(food.name),
                food: food,
                onAdd: (portions) => kitchen.add(food, portions: portions),
              )),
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

class _FoodRow extends StatelessWidget {
  const _FoodRow({super.key, required this.food, required this.onAdd});

  final Food food;
  final ValueChanged<int> onAdd;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.panel2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name, style: AppType.body.copyWith(fontSize: 12.5)),
                  Text(
                    '${food.serving} · ${food.kcal} kcal',
                    style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkFaint),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => onAdd(1),
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.accent),
                ),
                child: const Icon(Icons.add_rounded, size: 16, color: AppColors.accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
