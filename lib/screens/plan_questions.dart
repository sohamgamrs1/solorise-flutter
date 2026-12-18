import 'dart:async';

import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';
import '../widgets/wheel.dart';

/// The plan is built here, not before the app opens: height, weight, training,
/// goal, days and focus, then a short "we are creating your plan" screen.
class PlanQuestions extends StatefulWidget {
  const PlanQuestions({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<PlanQuestions> createState() => _PlanQuestionsState();
}

class _PlanQuestionsState extends State<PlanQuestions> {
  static const _experiences = ['Never trained', 'Beginner', 'Intermediate', 'Advanced'];
  static const _goals = ['Lose fat', 'Keep fit', 'Build muscle'];
  static const _focuses = ['Full body', 'Upper', 'Lower', 'Core', 'Cardio'];

  int _step = 0;
  int _height = 172;
  int _weight = 70;
  String _experience = 'Beginner';
  String _goal = 'Keep fit';
  int _days = 3;
  String _focus = 'Full body';

  bool _building = false;
  int _built = 0;
  Timer? _tick;

  static const _statuses = [
    'Physical attributes',
    'Fitness level',
    'Power analysis',
    'Rank calibration',
    'Workout generation',
  ];

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _next() async {
    if (_step < 5) {
      setState(() => _step += 1);
      return;
    }

    final store = StoreScope.of(context);
    setState(() {
      _building = true;
      _built = 0;
    });

    _tick = Timer.periodic(const Duration(milliseconds: 520), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _built += 1);
      if (_built >= _statuses.length) {
        timer.cancel();
        await store.makePlan(
          experience: _experience,
          daysPerWeek: _days,
          focus: _focus,
          age: store.age,
          heightCm: _height,
          weightKg: _weight,
          goal: _goal,
        );
        if (mounted) widget.onDone();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_building) return _generating();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        Text(_question(), style: AppType.display.copyWith(fontSize: 26, height: 1.12)),
        const SizedBox(height: 6),
        Text(
          'Step ${_step + 1} of 6. The plan is built from these six answers.',
          style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 16),
        _control(),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: _next,
            child: Text(
              _step < 5 ? 'Continue' : 'Generate my plan',
              style: AppType.body.copyWith(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _question() {
    switch (_step) {
      case 0:
        return 'How tall are you?';
      case 1:
        return 'What do you weigh?';
      case 2:
        return 'How much have you trained?';
      case 3:
        return 'What is the goal?';
      case 4:
        return 'How many days a week?';
      default:
        return 'What are you training for?';
    }
  }

  Widget _control() {
    switch (_step) {
      case 0:
        return Wheel(
          values: List.generate(91, (index) => index + 130),
          value: _height,
          onChanged: (value) => setState(() => _height = value),
          format: (value) => '$value cm',
        );
      case 1:
        return Wheel(
          values: List.generate(121, (index) => index + 35),
          value: _weight,
          onChanged: (value) => setState(() => _weight = value),
          format: (value) => '$value kg',
        );
      case 2:
        return Wheel(
          values: List.generate(_experiences.length, (index) => index),
          value: _experiences.indexOf(_experience),
          onChanged: (value) => setState(() => _experience = _experiences[value]),
          format: (value) => _experiences[value],
        );
      case 3:
        return Wheel(
          values: List.generate(_goals.length, (index) => index),
          value: _goals.indexOf(_goal),
          onChanged: (value) => setState(() => _goal = _goals[value]),
          format: (value) => _goals[value],
        );
      case 4:
        return Wheel(
          values: List.generate(7, (index) => index + 1),
          value: _days,
          onChanged: (value) => setState(() => _days = value),
          format: (value) => '$value days',
        );
      default:
        return Wheel(
          values: List.generate(_focuses.length, (index) => index),
          value: _focuses.indexOf(_focus),
          onChanged: (value) => setState(() => _focus = _focuses[value]),
          format: (value) => _focuses[value],
        );
    }
  }

  Widget _generating() {
    final percent = ((_built / _statuses.length) * 100).round().clamp(0, 100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 30),
        Text(
          '$percent%',
          style: AppType.display.copyWith(fontSize: 58, height: 1, letterSpacing: -2),
        ),
        const SizedBox(height: 18),
        Text(
          'We are creating a personal\nplan for you',
          textAlign: TextAlign.center,
          style: AppType.display.copyWith(fontSize: 21, height: 1.25),
        ),
        const SizedBox(height: 22),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: percent / 100),
            duration: const Duration(milliseconds: 400),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 8,
              backgroundColor: AppColors.panel3,
              valueColor: AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          percent >= 100 ? '[Plan ready]' : '[Calculating your ability...]',
          style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkFaint),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: AppColors.canvas,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: [
              Text('Status', style: AppType.display.copyWith(fontSize: 16)),
              const SizedBox(height: 12),
              ..._statuses.asMap().entries.map((entry) {
                final done = entry.key < _built;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Text(entry.value, style: AppType.body.copyWith(fontSize: 13)),
                      const Spacer(),
                      Icon(
                        Icons.check_rounded,
                        size: 17,
                        color: done ? AppColors.accent : AppColors.panel3,
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
