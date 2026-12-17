import 'package:flutter/material.dart';

import '../data/workout_data.dart';
import '../data/store.dart';
import '../data/workout_store.dart';
import '../models/workout.dart';
import '../theme/app_theme.dart';
import '../widgets/section_label.dart';
import 'workout_player_screen.dart';

/// The plans, and the days inside them.
class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    if (!store.planReady) return const _LockedWorkout();

    final workout = WorkoutScope.of(context);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
        children: [
          const SectionLabel('Train'),
          const SizedBox(height: 8),
          Text('Seven plans.\nNo gym.', style: AppType.display.copyWith(fontSize: 32, height: 1.08)),
          const SizedBox(height: 10),
          Text(
            'A floor, a chair, a backpack. One session a day, then rest.',
            style: AppType.body.copyWith(fontSize: 13.5, height: 1.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 20),
          ...plans.map((plan) => _PlanCard(
                key: ValueKey(plan.id),
                plan: plan,
                done: workout.progress[plan.id]?.done ?? 0,
                onOpen: () => Navigator.of(context).push(
                  PageRouteBuilder(
                    transitionDuration: pageDuration,
                    pageBuilder: (_, animation, __) => FadeTransition(
                      opacity: animation,
                      child: PlanDetailScreen(plan: plan),
                    ),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({super.key, required this.plan, required this.done, required this.onOpen});

  final Plan plan;
  final int done;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: onOpen,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.panel2,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 96,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset('assets/quests/workout.webp', fit: BoxFit.cover),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppColors.panel2.withValues(alpha: 0.95),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      plan.rank,
                      style: AppType.display.copyWith(fontSize: 12, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      plan.name,
                      style: AppType.display.copyWith(fontSize: 20),
                    ),
                  ),
                  Text(
                    '${plan.days.length} days',
                    style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkSoft),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                plan.line,
                style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
              ),
              if (done > 0) ...[
                const SizedBox(height: 10),
                Text(
                  '$done sessions done',
                  style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.accent),
                ),
              ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The days inside a plan.
class PlanDetailScreen extends StatelessWidget {
  const PlanDetailScreen({super.key, required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    if (!store.planReady) return const _LockedWorkout();

    final workout = WorkoutScope.of(context);
    final progress = workout.progress[plan.id];
    final today = _dayKey();
    final doneDays = progress?.done ?? 0;
    final trainedToday = progress != null && progress.lastDay == today;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(plan.name, style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(plan.line, style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft)),
          const SizedBox(height: 18),
          ...plan.days.asMap().entries.map((entry) {
            final index = entry.key;
            final day = entry.value;
            // a day opens when the one before it is done, and only one a day
            final open = index <= doneDays;
            final locked = !open || (trainedToday && index == doneDays);
            return _DayCard(
              index: index,
              day: day,
              locked: locked,
              open: open,
              onStart: locked
                  ? null
                  : () async {
                      await Navigator.of(context).push(
                        PageRouteBuilder(
                          transitionDuration: pageDuration,
                          pageBuilder: (_, animation, __) => FadeTransition(
                            opacity: animation,
                            child: WorkoutPlayerScreen(plan: plan, dayIndex: index),
                          ),
                        ),
                      );
                    },
            );
          }),
        ],
      ),
    );
  }

  static String _dayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.index,
    required this.day,
    required this.locked,
    required this.open,
    required this.onStart,
  });

  final int index;
  final PlanDay day;
  final bool locked;
  final bool open;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'DAY ${index + 1}',
                  style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkFaint),
                ),
                const Spacer(),
                Text(
                  '${day.minutes} min',
                  style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(day.title, style: AppType.title.copyWith(fontSize: 15)),
            const SizedBox(height: 8),
            Text(
              day.moves.map((move) => move.name).join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: locked ? AppColors.panel3 : AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(21)),
                ),
                onPressed: onStart,
                child: Text(
                  locked
                      ? (open ? 'Done for today' : 'Finish day ${index} first')
                      : 'Start',
                  style: AppType.body.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: locked ? AppColors.inkFaint : Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// Until a plan exists there is nothing to train, and the page says so.
class _LockedWorkout extends StatelessWidget {
  const _LockedWorkout();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline_rounded, size: 36, color: AppColors.accent),
            const SizedBox(height: 16),
            Text(
              'Build your plan first',
              textAlign: TextAlign.center,
              style: AppType.display.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 8),
            Text(
              'Answer three questions in Plan. The days open here once the plan exists.',
              textAlign: TextAlign.center,
              style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: AppColors.accent),
              ),
              child: Text(
                'Open Plan from the bar below',
                style: AppType.body.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
