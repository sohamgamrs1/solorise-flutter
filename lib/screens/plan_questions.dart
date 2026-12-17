import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';
import '../widgets/wheel.dart';

/// Asked once, the first time Plan is opened. The answers build the plan.
class PlanQuestions extends StatefulWidget {
  const PlanQuestions({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<PlanQuestions> createState() => _PlanQuestionsState();
}

class _PlanQuestionsState extends State<PlanQuestions> {
  static const _experiences = ['Never trained', 'Beginner', 'Intermediate', 'Advanced'];
  static const _focuses = ['Full body', 'Upper', 'Lower', 'Core', 'Cardio'];

  int _step = 0;
  String _experience = 'Beginner';
  int _days = 3;
  String _focus = 'Full body';

  Future<void> _next() async {
    if (_step < 2) {
      setState(() => _step += 1);
      return;
    }
    await StoreScope.of(context).makePlan(
      experience: _experience,
      daysPerWeek: _days,
      focus: _focus,
    );
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          ['How much have you trained?', 'How many days a week?', 'What are you training for?'][_step],
          style: AppType.display.copyWith(fontSize: 26, height: 1.12),
        ),
        const SizedBox(height: 6),
        Text(
          'These three answers build your plan. Change them later in Settings.',
          style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 16),
        if (_step == 0)
          Wheel(
            values: List.generate(_experiences.length, (index) => index),
            value: _experiences.indexOf(_experience),
            onChanged: (value) => setState(() => _experience = _experiences[value]),
            format: (value) => _experiences[value],
          )
        else if (_step == 1)
          Wheel(
            values: List.generate(7, (index) => index + 1),
            value: _days,
            onChanged: (value) => setState(() => _days = value),
            format: (value) => '$value days',
          )
        else
          Wheel(
            values: List.generate(_focuses.length, (index) => index),
            value: _focuses.indexOf(_focus),
            onChanged: (value) => setState(() => _focus = _focuses[value]),
            format: (value) => _focuses[value],
          ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
            ),
            onPressed: _next,
            child: Text(
              _step < 2 ? 'Next' : 'Build my plan',
              style: AppType.body.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
