import 'package:flutter/material.dart';

import '../data/ai.dart';
import '../data/coach.dart';
import '../data/kitchen_store.dart';
import '../data/settings_store.dart';
import '../data/store.dart';
import '../data/workout_store.dart';
import '../models/food.dart';
import '../theme/app_theme.dart';

/// One thing to do now, then two more. The first is always free.
class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  Coaching? _remote;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    _ask();
  }

  bool _asked = false;

  Future<void> _ask() async {
    if (!Ai.enabled) return;
    final reply = await Ai.coach({'streak': StoreScope.of(context).streak});
    if (!mounted || reply.line == null) return;
    setState(() {
      _remote = Coaching(
        headline: reply.headline ?? 'The coach',
        line: reply.line!,
        moves: reply.moves ?? const [],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final kitchen = KitchenScope.of(context);
    final workout = WorkoutScope.of(context);
    final settings = SettingsScope.of(context);

    final local = CoachRules.build(
      name: store.name,
      streak: store.streak,
      level: store.level,
      cleared: store.cleared,
      total: store.total,
      food: Totals.of(kitchen.today),
      workouts: workout.totalDone,
      caloriesTarget: 2470,
    );
    final coaching = _remote ?? local;
    final locked = !settings.pro;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('The coach', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(
            coaching.headline.toUpperCase(),
            style: AppType.small.copyWith(fontSize: 10, letterSpacing: 2, color: AppColors.inkFaint),
          ),
          const SizedBox(height: 10),
          Text(coaching.line, style: AppType.display.copyWith(fontSize: 24, height: 1.25)),
          const SizedBox(height: 18),
          ...coaching.moves.asMap().entries.map((entry) {
            final index = entry.key;
            final move = entry.value;
            final hidden = locked && index > 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: hidden ? AppColors.panel2.withValues(alpha: 0.5) : AppColors.panel2,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Opacity(
                opacity: hidden ? 0.35 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      index == 0 ? 'NOW' : 'THEN $index',
                      style: AppType.small.copyWith(fontSize: 9, color: AppColors.inkFaint),
                    ),
                    const SizedBox(height: 6),
                    Text(move.title, style: AppType.title.copyWith(fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(move.why, style: AppType.body.copyWith(fontSize: 12, color: AppColors.inkSoft)),
                  ],
                ),
              ),
            );
          }),
          if (locked)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'The rest of the coach is part of Pro.',
                textAlign: TextAlign.center,
                style: AppType.small.copyWith(fontSize: 11.5, color: AppColors.accent),
              ),
            ),
        ],
      ),
    );
  }
}
