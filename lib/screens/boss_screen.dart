import 'dart:io';

import 'package:flutter/material.dart';

import '../models/gate.dart';
import '../models/workout.dart';
import '../theme/app_theme.dart';
import 'workout_player_screen.dart';

/// The last day of a road, fought as a session.
class BossScreen extends StatelessWidget {
  const BossScreen({super.key, required this.gate});

  final Gate gate;

  void _fight(BuildContext context) {
    final tasks = gate.tasks.isEmpty ? ['The boss holds the last day'] : gate.tasks;
    final moves = <Move>[];
    for (final task in tasks) {
      moves.add(Move(name: task, reps: '45 sec', seconds: 45, rest: 15));
      moves.add(Move(name: 'Recover', reps: '20 sec', seconds: 20, rest: 5));
    }
    final day = PlanDay(title: '${gate.title} · boss', moves: moves);
    final plan = Plan(
      id: 'boss-${gate.id}',
      name: '${gate.title} · boss',
      rank: gate.rank,
      line: 'The last day',
      days: [day],
      image: gate.image,
    );

    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: pageDuration,
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: WorkoutPlayerScreen(plan: plan, dayIndex: 0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('The boss', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 200,
              width: double.infinity,
              child: gate.image == null
                  ? Container(color: AppColors.panel3)
                  : (gate.image!.startsWith('assets/')
                      ? Image.asset(gate.image!, fit: BoxFit.cover)
                      : Image.file(File(gate.image!), fit: BoxFit.cover, errorBuilder: (context, error, stack) => Container(color: AppColors.panel3))),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: AppColors.lineStrong),
                ),
                child: Text(
                  '${gate.rank}-RANK BOSS',
                  style: AppType.small.copyWith(
                    fontSize: 9,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkSoft,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${gate.done}/${gate.days} days',
                style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(gate.title, style: AppType.display.copyWith(fontSize: 26, height: 1.15)),
          const SizedBox(height: 8),
          Text(
            gate.line,
            style: AppType.body.copyWith(fontSize: 13, height: 1.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 18),
          Text(
            'THE FIGHT',
            style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.3, color: AppColors.inkFaint),
          ),
          const SizedBox(height: 8),
          ...gate.tasks.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.panel2,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${entry.key + 1}',
                      style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkSoft),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(entry.value, style: AppType.body.copyWith(fontSize: 13))),
                  Text('45s', style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint)),
                ],
              ),
            );
          }),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
              ),
              onPressed: () => _fight(context),
              child: Text(
                'Fight the boss',
                style: AppType.body.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
