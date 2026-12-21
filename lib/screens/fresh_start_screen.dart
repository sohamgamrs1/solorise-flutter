import 'package:flutter/material.dart';

import '../data/notify.dart';
import '../data/store.dart';
import '../theme/app_theme.dart';

/// Shown the first time the app opens after a day went by unkept.
class FreshStartScreen extends StatelessWidget {
  const FreshStartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final lost = store.previousStreak > 0 ? store.previousStreak : store.streak;
    final today = DateTime.now();
    final startOfWeek = today.subtract(Duration(days: (today.weekday % 7)));
    const letters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Image.asset(
                'assets/icon/mark.png',
                height: 132,
                errorBuilder: (context, error, stack) => Icon(
                  Icons.shield_rounded,
                  size: 110,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.local_fire_department_rounded, size: 40, color: AppColors.warn),
                  const SizedBox(width: 10),
                  Text('1', style: AppType.display.copyWith(fontSize: 62, height: 1)),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'A fresh start',
                style: AppType.display.copyWith(fontSize: 30, height: 1.1),
              ),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  text: 'Your $lost-day streak ended. Today is day one again, ',
                  style: AppType.body.copyWith(fontSize: 14.5, height: 1.5, color: AppColors.inkSoft),
                  children: [
                    TextSpan(
                      text: '+10 XP',
                      style: AppType.body.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.warn,
                      ),
                    ),
                    TextSpan(
                      text: ' for showing up.',
                      style: AppType.body.copyWith(fontSize: 14.5, height: 1.5, color: AppColors.inkSoft),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (index) {
                  final day = startOfWeek.add(Duration(days: index));
                  final isToday = day.day == today.day && day.month == today.month;
                  final isPast = day.isBefore(DateTime(today.year, today.month, today.day));
                  final kept = isToday;
                  return Column(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kept
                              ? AppColors.warn
                              : (isPast ? Colors.transparent : Colors.transparent),
                          border: Border.all(
                            color: kept
                                ? AppColors.warn
                                : (isPast ? AppColors.warn : AppColors.lineStrong),
                            width: 1.4,
                          ),
                        ),
                        child: kept
                            ? const Icon(Icons.local_fire_department_rounded,
                                size: 20, color: Colors.white)
                            : (isPast
                                ? Icon(Icons.close_rounded, size: 16, color: AppColors.warn)
                                : null),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        letters[index],
                        style: AppType.small.copyWith(
                          fontSize: 11,
                          color: AppColors.inkSoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  );
                }),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.card_giftcard_rounded, size: 15, color: AppColors.inkSoft),
                  const SizedBox(width: 8),
                  Text(
                    'Day 7 reward in 6 days',
                    style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
                  ),
                ],
              ),
              const Spacer(flex: 3),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  ),
                  onPressed: () async {
                    await store.claimFreshStart();
                    await Notify.freshStart();
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: Text(
                    'Start again',
                    style: AppType.body.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
