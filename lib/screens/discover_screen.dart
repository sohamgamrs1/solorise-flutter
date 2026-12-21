import 'package:flutter/material.dart';

import '../data/store.dart';
import '../data/workout_data.dart';
import '../data/workout_library.dart';
import '../models/workout.dart';
import '../theme/app_theme.dart';
import 'workout_player_screen.dart';

/// Discover: find a session by what you want to train, how hard, and how long.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _query = TextEditingController();
  String _focus = '';
  String _type = '';
  String _level = '';
  String _length = '';

  static const _types = [
    ('Build muscle', Icons.fitness_center_rounded),
    ('Warm-up', Icons.wb_sunny_rounded),
    ('Fat burning', Icons.local_fire_department_rounded),
    ('With equipment', Icons.sports_gymnastics_rounded),
    ('HIIT', Icons.bolt_rounded),
    ('Low impact', Icons.spa_rounded),
    ('Stretch', Icons.self_improvement_rounded),
    ('Core', Icons.adjust_rounded),
  ];

  static const _focuses = [
    ('Full body', 'assets/focus/full-body.webp'),
    ('Abs', 'assets/focus/abs.webp'),
    ('Arm', 'assets/focus/arm.webp'),
    ('Butt & Leg', 'assets/focus/butt-leg.webp'),
    ('Chest', 'assets/focus/chest.webp'),
    ('Shoulder', 'assets/focus/shoulder.webp'),
  ];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  int get _minutes {
    switch (_length) {
      case 'Up to 10':
        return 10;
      case '11-20':
        return 20;
      case '21-30':
        return 30;
      case '30+':
        return 999;
      default:
        return 0;
    }
  }

  List<Plan> get _results {
    final text = _query.text.trim().toLowerCase();
    final limit = _minutes;

    return plans.where((plan) {
      if (_focus.isNotEmpty && !_matchesFocus(plan)) return false;
      if (_level.isNotEmpty && !plan.rank.contains(_level)) return false;
      if (limit > 0 && plan.days.first.minutes > limit) return false;
      if (_type.isNotEmpty && !_matchesType(plan)) return false;
      if (text.isNotEmpty && !plan.name.toLowerCase().contains(text)) return false;
      return true;
    }).toList(growable: false);
  }

  bool _matchesFocus(Plan plan) {
    final words = switch (_focus) {
      'Abs' => ['ab', 'crunch', 'plank', 'core', 'belly'],
      'Arm' => ['arm', 'push', 'curl', 'tricep'],
      'Butt & Leg' => ['leg', 'glute', 'squat', 'lunge', 'butt'],
      'Chest' => ['chest', 'push'],
      'Shoulder' => ['shoulder', 'back', 'rhomboid', 'pike'],
      _ => <String>[],
    };
    if (words.isEmpty) return true;
    final haystack = [
      plan.name.toLowerCase(),
      ...plan.days.expand((day) => day.moves.map((move) => move.name.toLowerCase())),
    ].join(' ');
    return words.any(haystack.contains);
  }

  bool _matchesType(Plan plan) {
    final name = plan.name.toLowerCase();
    return switch (_type) {
      'HIIT' => name.contains('hiit') || name.contains('cardio'),
      'Fat burning' => name.contains('burn') || name.contains('cardio') || name.contains('hiit'),
      'Build muscle' => name.contains('muscle') || name.contains('strength') || name.contains('beast'),
      'Warm-up' => name.contains('starter') || name.contains('mobility'),
      'Stretch' => name.contains('mobility') || name.contains('reset'),
      'Core' => name.contains('core') || name.contains('belly') || name.contains('abs'),
      'Low impact' => name.contains('starter') || name.contains('mobility') || name.contains('desk'),
      'With equipment' => name.contains('strength') || name.contains('dumbbell'),
      _ => true,
    };
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Discover', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          TextField(
            controller: _query,
            onChanged: (_) => setState(() {}),
            style: AppType.body.copyWith(fontSize: 13.5),
            decoration: InputDecoration(
              hintText: 'Search workouts, plans…',
              hintStyle: AppType.body.copyWith(fontSize: 13, color: AppColors.inkFaint),
              prefixIcon: Icon(Icons.search_rounded, size: 18, color: AppColors.inkFaint),
              filled: true,
              fillColor: AppColors.panel2,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.line),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('BODY FOCUS', style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.3, color: AppColors.inkFaint)),
          const SizedBox(height: 8),
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _focuses.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = _focuses[index];
                final active = _focus == item.$1;
                return GestureDetector(
                  onTap: () => setState(() => _focus = active ? '' : item.$1),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: active ? AppColors.accent : AppColors.line,
                            width: active ? 2.2 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(item.$2, fit: BoxFit.cover),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.$1,
                        style: AppType.small.copyWith(
                          fontSize: 9.5,
                          color: active ? AppColors.accent : AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Text('WORKOUT TYPE', style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.3, color: AppColors.inkFaint)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _types.map((item) {
              final active = _type == item.$1;
              return GestureDetector(
                onTap: () => setState(() => _type = active ? '' : item.$1),
                child: Container(
                  width: 104,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  decoration: BoxDecoration(
                    color: active ? AppColors.accent.withValues(alpha: 0.12) : AppColors.panel2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: active ? AppColors.accent : AppColors.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item.$2, size: 17, color: active ? AppColors.accent : AppColors.inkSoft),
                      const SizedBox(height: 8),
                      Text(
                        item.$1,
                        style: AppType.body.copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('LEVEL', style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.3, color: AppColors.inkFaint)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['E', 'D', 'C', 'B', 'A', 'S'].map((rank) {
              final active = _level == rank;
              return GestureDetector(
                onTap: () => setState(() => _level = active ? '' : rank),
                child: Container(
                  width: 40,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? AppColors.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: active ? AppColors.accent : AppColors.line),
                  ),
                  child: Text(
                    rank,
                    style: AppType.display.copyWith(
                      fontSize: 12,
                      color: active ? Colors.white : AppColors.inkSoft,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('DURATION', style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.3, color: AppColors.inkFaint)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['Up to 10', '11-20', '21-30', '30+'].map((label) {
              final active = _length == label;
              return GestureDetector(
                onTap: () => setState(() => _length = active ? '' : label),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: active ? AppColors.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: active ? AppColors.accent : AppColors.line),
                  ),
                  child: Text(
                    label,
                    style: AppType.body.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : AppColors.inkSoft,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            '${_results.length} workouts',
            style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
          ),
          const SizedBox(height: 10),
          ..._results.map((plan) {
            return GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  PageRouteBuilder(
                    transitionDuration: pageDuration,
                    pageBuilder: (_, animation, __) => FadeTransition(
                      opacity: animation,
                      child: WorkoutPlayerScreen(plan: plan, dayIndex: 0),
                    ),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.panel2,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 62,
                        height: 62,
                        child: plan.image == null
                            ? Container(color: AppColors.panel3)
                            : Image.asset(plan.image!, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plan.name, style: AppType.display.copyWith(fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(
                            '${plan.days.length} days · ${plan.days.first.minutes} min · ${plan.days.first.moves.length} exercises',
                            style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      plan.rank,
                      style: AppType.display.copyWith(fontSize: 12, color: AppColors.accent),
                    ),
                  ],
                ),
              ),
            );
          }),
          if (_results.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  Text('Nothing matches yet.', style: AppType.display.copyWith(fontSize: 15)),
                  const SizedBox(height: 6),
                  Text(
                    'Try fewer filters, or build your own in Workout.',
                    style: AppType.body.copyWith(fontSize: 12, color: AppColors.inkSoft),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Text(
            '${workoutLibrary.length} movements in the library',
            style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
          ),
        ],
      ),
    );
  }
}
