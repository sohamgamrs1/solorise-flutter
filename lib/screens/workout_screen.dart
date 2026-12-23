import 'dart:io';
import 'package:flutter/material.dart';

import '../data/move_art.dart';
import '../data/workout_data.dart';
import '../data/store.dart';
import '../data/workout_store.dart';
import '../models/workout.dart';
import '../theme/app_theme.dart';
import '../widgets/body_focus.dart';
import '../widgets/reveal.dart';
import '../widgets/section_label.dart';
import 'add_exercises_sheet.dart';
import 'custom_workout_screen.dart';
import 'music_screen.dart';
import 'weekly_goal_screen.dart';
import 'plan_editor_screen.dart';
import 'workout_player_screen.dart';

/// The plans, and the days inside them.
class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {

  Widget _aiCard(BuildContext context, Store store) {
    final total = store.aiPlan.fold<int>(0, (sum, move) => sum + move.sets);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.accent),
              const SizedBox(width: 8),
              Text('Your suggested plan', style: AppType.display.copyWith(fontSize: 16)),
              const Spacer(),
              GestureDetector(
                onTap: () => store.clearAiPlan(),
                child: Icon(Icons.close_rounded, size: 16, color: AppColors.inkFaint),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${store.aiPlan.length} exercises · $total sets · set by set',
            style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 10),
          ...store.aiPlan.take(4).map((move) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(Icons.circle, size: 5, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Expanded(child: Text(move.name, style: AppType.body.copyWith(fontSize: 12.5))),
                  Text(
                    '${move.sets} × ${move.reps}',
                    style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  PageRouteBuilder(
                    transitionDuration: pageDuration,
                    pageBuilder: (_, animation, __) => FadeTransition(
                      opacity: animation,
                      child: WorkoutPlayerScreen(plan: aiPlanAsPlan(store.aiPlan), dayIndex: 0),
                    ),
                  ),
                );
              },
              child: Text(
                'Start the suggested session',
                style: AppType.body.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _customSavedCard(BuildContext context, Store store) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          if (store.customPlanImage == null)
            Icon(Icons.bookmark_rounded, size: 17, color: AppColors.accent)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 34,
                height: 34,
                child: Image.file(File(store.customPlanImage!), fit: BoxFit.cover, errorBuilder: (context, error, stack) => Container(color: AppColors.panel3)),
              ),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your saved workout', style: AppType.display.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  '${store.customPlan.length} movements',
                  style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => store.saveCustomPlan(const []),
            child: Icon(Icons.close_rounded, size: 16, color: AppColors.inkFaint),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  transitionDuration: pageDuration,
                  pageBuilder: (_, animation, __) => FadeTransition(
                    opacity: animation,
                    child: WorkoutPlayerScreen(plan: aiPlanAsPlan(store.customPlan), dayIndex: 0),
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Start',
                style: AppType.body.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _part(String label, String focus) {
    final active = _focus == focus;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _focus = active ? '' : focus),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: active ? AppColors.accent : AppColors.line),
          ),
          child: Text(
            label,
            style: AppType.body.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.inkSoft,
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.panel2,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            Icon(icon, size: 13, color: AppColors.accent),
            const SizedBox(width: 5),
            Text(label, style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.inkSoft)),
          ],
        ),
      ),
    );
  }
  String _focus = '';
  bool _showAll = false;

  bool _keeps(Plan plan) {
    if (_focus.isEmpty) return true;
    // the plan's own focus decides, so two plans never share one focus
    return focusOf(plan) == _focus;
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    if (!store.planReady) return const _LockedWorkout();

    final workout = WorkoutScope.of(context);
    final shown = plans.where(_keeps).toList(growable: false);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
        children: [
          Row(
            children: [
              Text(
                'HOME WORKOUT',
                style: AppType.display.copyWith(fontSize: 21, letterSpacing: 0.4),
              ),
              const Spacer(),
              Icon(Icons.local_fire_department_rounded, size: 17, color: AppColors.warn),
              const SizedBox(width: 3),
              Text('${store.streak}', style: AppType.body.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
            ],
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              PageRouteBuilder(
                transitionDuration: pageDuration,
                pageBuilder: (_, animation, __) => FadeTransition(
                  opacity: animation,
                  child: const WeeklyGoalScreen(),
                ),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.panel2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  Icon(Icons.track_changes_rounded, size: 16, color: AppColors.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Weekly goal · ${store.weeklyGoal} days a week',
                      style: AppType.body.copyWith(fontSize: 12.5),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 17, color: AppColors.inkFaint),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              PageRouteBuilder(
                transitionDuration: pageDuration,
                pageBuilder: (_, animation, __) => FadeTransition(
                  opacity: animation,
                  child: const MusicScreen(),
                ),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.panel2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  Icon(Icons.library_music_rounded, size: 16, color: AppColors.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Workout music · ${store.musicTracks.length} tracks',
                      style: AppType.body.copyWith(fontSize: 12.5),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 17, color: AppColors.inkFaint),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _part('Chest', 'chest'),
                _part('Abs', 'abs'),
                _part('Arm', 'arm'),
                _part('Butt & Leg', 'butt-leg'),
                _part('Shoulder & Back', 'shoulder'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => showAddExercises(context),
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, size: 16, color: AppColors.accent),
                  const SizedBox(width: 6),
                  Text(
                    'Add exercises',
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
          const SizedBox(height: 18),
          BodyFocusRail(
            selected: _focus,
            onPick: (value) => setState(() => _focus = value),
          ),
          const SizedBox(height: 18),
          if (store.customPlan.isNotEmpty) Reveal(child: _customSavedCard(context, store)),
          if (store.aiPlan.isNotEmpty) Reveal(delay: const Duration(milliseconds: 80), child: _aiCard(context, store)),
          const SizedBox(height: 12),
          _CustomCard(
            onTap: () => Navigator.of(context).push(
              PageRouteBuilder(
                transitionDuration: pageDuration,
                pageBuilder: (_, animation, __) => FadeTransition(
                  opacity: animation,
                  child: const CustomWorkoutScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _chip(Icons.schedule_rounded, 'Recent'),
                _chip(Icons.water_drop_outlined, 'Beginner'),
                _chip(Icons.fitness_center_rounded, 'Build Muscle'),
                _chip(Icons.timer_outlined, '>15 mins'),
                _chip(Icons.layers_outlined, 'Advanced'),
                _chip(Icons.timer_outlined, '<7 mins'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...shown.map((plan) => _PlanCard(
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
                    Image.asset(plan.image ?? focusCover(focusOf(plan)), fit: BoxFit.cover),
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
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.canvas.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.my_location_rounded, size: 11, color: AppColors.accent),
                            const SizedBox(width: 4),
                            Text(
                              focusLabel(focusOf(plan)),
                              style: AppType.small.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.inkSoft,
                              ),
                            ),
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
class PlanDetailScreen extends StatefulWidget {
  const PlanDetailScreen({super.key, required this.plan});

  final Plan plan;

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  bool _showAll = false;

  Plan get plan => widget.plan;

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
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.my_location_rounded, size: 13, color: AppColors.accent),
              const SizedBox(width: 5),
              Text(
                focusLabel(focusOf(plan)),
                style: AppType.small.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accent),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...plan.days.asMap().entries.take(_showAll ? plan.days.length : 7).map((entry) {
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
              cover: dayCover(plan, index),
              onEdit: () => Navigator.of(context).push(
                PageRouteBuilder(
                  transitionDuration: pageDuration,
                  pageBuilder: (_, animation, __) => FadeTransition(
                    opacity: animation,
                    child: PlanEditorScreen(plan: plan, dayIndex: index),
                  ),
                ),
              ),
              onStart: locked
                  ? null
                  : () async {
                      await Navigator.of(context).push(
                        PageRouteBuilder(
                          transitionDuration: pageDuration,
                          pageBuilder: (_, animation, __) => FadeTransition(
                            opacity: animation,
                            child: WorkoutPlayerScreen(plan: _withEdits(context, plan, index), dayIndex: index),
                          ),
                        ),
                      );
                    },
            );
          }),
          if (plan.days.length > 7)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: GestureDetector(
                onTap: () => setState(() => _showAll = !_showAll),
                child: Container(
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Text(
                    _showAll
                        ? 'Show this week only'
                        : 'Show all ${plan.days.length} days',
                    style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.accent),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 22),
          Text(
            'RECENT SESSIONS',
            style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.3, color: AppColors.inkFaint),
          ),
          const SizedBox(height: 8),
          if (workout.history.isEmpty)
            Text(
              'Nothing yet. Finish a day and it lands here.',
              style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
            )
          else
            ...workout.history.take(8).map((entry) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.panel2,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, size: 15, color: AppColors.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.name, style: AppType.body.copyWith(fontSize: 13)),
                          Text(
                            'Day ${entry.dayIndex + 1} · ${entry.minutes} min',
                            style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      entry.dayKey,
                      style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

}

class _CustomCard extends StatelessWidget {
  const _CustomCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 96,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/workout/custom-card.webp', fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'CUSTOM WORKOUT',
                    style: AppType.small.copyWith(
                      fontSize: 9.5,
                      letterSpacing: 1.4,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Create your own',
                    style: AppType.display.copyWith(fontSize: 17, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.index,
    required this.day,
    required this.locked,
    required this.open,
    required this.cover,
    required this.onStart,
    required this.onEdit,
  });

  final int index;
  final PlanDay day;
  final bool locked;
  final bool open;
  final String cover;
  final VoidCallback onEdit;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: Image.asset(cover, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'DAY ${index + 1}',
                  style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkFaint),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onEdit,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(Icons.tune_rounded, size: 15, color: AppColors.accent),
                  ),
                ),
                Text(
                  '${day.minutes} min',
                  style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(day.title, style: AppType.title.copyWith(fontSize: 15)),
            const SizedBox(height: 8),
            SizedBox(
              height: 34,
              child: Row(
                children: day.moves.take(4).map((move) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 34,
                        height: 34,
                        child: Image.asset(moveArt(move.name), fit: BoxFit.cover),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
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

/// A plan whose day N has been edited runs the edited movements.
Plan _withEdits(BuildContext context, Plan plan, int index) {
  final saved = StoreScope.of(context).dayMoves(plan.id, index);
  if (saved == null) return plan;
  final days = List<PlanDay>.from(plan.days);
  days[index] = PlanDay(title: days[index].title, moves: saved);
  return Plan(
    id: plan.id,
    name: plan.name,
    rank: plan.rank,
    line: plan.line,
    days: days,
    image: plan.image,
  );
}

String _dayKey() {
  final now = DateTime.now();
  return '${now.year}-${now.month}-${now.day}';
}

