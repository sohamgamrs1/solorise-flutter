import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';

/// The month, with the days the record actually kept.
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final leading = (first.weekday + 6) % 7; // Monday first

    final keptDays = <int>{};
    for (var day = 1; day <= daysInMonth; day++) {
      final key = '${now.year}-${now.month}-$day';
      if (store.dayLog[key] == true) keptDays.add(day);
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Calendar', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text('The month,\nkept.', style: AppType.display.copyWith(fontSize: 30, height: 1.1)),
          const SizedBox(height: 8),
          Text(
            '${store.streak} days running · ${store.cleared} quests cleared',
            style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 18),
          Row(
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((letter) {
              return Expanded(
                child: Center(
                  child: Text(
                    letter,
                    style: AppType.small.copyWith(
                      fontSize: 10,
                      letterSpacing: 1,
                      color: AppColors.inkFaint,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: [
              for (var i = 0; i < leading; i++) const SizedBox.shrink(),
              for (var day = 1; day <= daysInMonth; day++)
                Builder(builder: (context) {
                  final kept = keptDays.contains(day);
                  final today = day == now.day;
                  return Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: kept ? AppColors.accent : AppColors.panel2,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: today ? AppColors.ink : AppColors.line,
                        width: today ? 1.6 : 1,
                      ),
                    ),
                    child: Text(
                      '$day',
                      style: AppType.body.copyWith(
                        fontSize: 12,
                        fontWeight: kept || today ? FontWeight.w700 : FontWeight.w500,
                        color: kept ? Colors.white : AppColors.inkSoft,
                      ),
                    ),
                  );
                }),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _key(AppColors.accent, 'kept'),
              const SizedBox(width: 14),
              _key(AppColors.panel2, 'missed'),
              const SizedBox(width: 14),
              _key(AppColors.canvas, 'today', border: AppColors.ink),
            ],
          ),
        ],
      ),
    );
  }

  Widget _key(Color colour, String label, {Color? border}) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: colour,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: border ?? AppColors.line),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft)),
      ],
    );
  }
}
