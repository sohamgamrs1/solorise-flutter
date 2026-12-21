import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';

/// How many days a week you mean to train, and when the week starts.
class WeeklyGoalScreen extends StatefulWidget {
  const WeeklyGoalScreen({super.key});

  @override
  State<WeeklyGoalScreen> createState() => _WeeklyGoalScreenState();
}

class _WeeklyGoalScreenState extends State<WeeklyGoalScreen> {
  late int _days;
  late String _firstDay;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    final store = StoreScope.of(context);
    _days = store.weeklyGoal;
    _firstDay = store.firstDayOfWeek;
    _loaded = true;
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
        title: Text('Weekly goal', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text('Set your\nweekly goal.', style: AppType.display.copyWith(fontSize: 28, height: 1.15)),
          const SizedBox(height: 8),
          Text(
            'We recommend training $_days ${_days == 1 ? 'day' : 'days'} a week for your level.',
            style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Icon(Icons.track_changes_rounded, size: 16, color: AppColors.accent),
              const SizedBox(width: 8),
              Text('Weekly training days', style: AppType.display.copyWith(fontSize: 15)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(7, (index) {
              final day = index + 1;
              final active = _days == day;
              return GestureDetector(
                onTap: () => setState(() => _days = day),
                child: Container(
                  width: 62,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? AppColors.accent : AppColors.panel2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: active ? AppColors.accent : AppColors.line),
                  ),
                  child: Text(
                    '$day',
                    style: AppType.display.copyWith(
                      fontSize: 15,
                      color: active ? Colors.white : AppColors.inkSoft,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 22),
          Divider(height: 1, color: AppColors.line),
          const SizedBox(height: 18),
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 15, color: AppColors.accent),
              const SizedBox(width: 8),
              Text('First day of week', style: AppType.display.copyWith(fontSize: 15)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            children: ['Monday', 'Sunday'].map((label) {
              final active = _firstDay == label;
              return GestureDetector(
                onTap: () => setState(() => _firstDay = label),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: active ? AppColors.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: active ? AppColors.accent : AppColors.line),
                  ),
                  child: Text(
                    label.toUpperCase(),
                    style: AppType.body.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : AppColors.inkSoft,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () async {
                await store.saveWeeklyGoal(days: _days, firstDay: _firstDay);
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: Text(
                'Save',
                style: AppType.display.copyWith(
                  fontSize: 14,
                  letterSpacing: 0.6,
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
