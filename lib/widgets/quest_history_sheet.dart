import 'package:flutter/material.dart';

import '../data/store.dart';
import '../models/quest.dart';
import '../theme/app_theme.dart';

/// A quest's own record: streak, best, and the calendar behind it.
Future<void> showQuestHistory(BuildContext context, Quest quest) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.canvas,
    isScrollControlled: true,
    builder: (context) => _QuestHistory(quest: quest),
  );
}

class _QuestHistory extends StatefulWidget {
  const _QuestHistory({required this.quest});

  final Quest quest;

  @override
  State<_QuestHistory> createState() => _QuestHistoryState();
}

class _QuestHistoryState extends State<_QuestHistory> {
  int _tab = 0; // 0 week, 1 month, 2 year

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final quest = widget.quest;
    final today = DateTime.now();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.86,
      maxChildSize: 0.94,
      builder: (context, controller) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.lineStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.panel2,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.checklist_rounded, size: 20, color: AppColors.accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(quest.title, style: AppType.display.copyWith(fontSize: 20)),
                      const SizedBox(height: 2),
                      Text(
                        '${quest.frequency} · ${quest.difficulty} rank · +${quest.xp} xp',
                        style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.inkSoft),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.lineStrong),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 13, color: AppColors.accent),
                        const SizedBox(width: 5),
                        Text('Edit', style: AppType.body.copyWith(fontSize: 12, color: AppColors.accent)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _stat(Icons.local_fire_department_rounded, '${quest.cleared ? store.streak : 0}', 'Streak now'),
                _divider(),
                _stat(Icons.emoji_events_rounded, '${store.longest}', 'Best'),
                _divider(),
                _stat(Icons.check_rounded, '${store.cleared}', 'Done this year'),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.panel2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _seg('Week', 0),
                  _seg('Month', 1),
                  _seg('Year', 2),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView(
                controller: controller,
                children: [
                  if (_tab == 1) _monthGrid(today) else _strip(today),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _key(AppColors.accent, 'Done'),
                      const SizedBox(width: 14),
                      _key(AppColors.warn, 'Missed'),
                      const SizedBox(width: 14),
                      _key(AppColors.lineStrong, 'Coming up'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _seg(String label, int index) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            style: AppType.body.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.inkSoft,
            ),
          ),
        ),
      ),
    );
  }

  Widget _strip(DateTime today) {
    final start = today.subtract(Duration(days: today.weekday % 7));
    const letters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Last 7 days', style: AppType.display.copyWith(fontSize: 16)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (index) {
            final day = start.add(Duration(days: index));
            final isToday = day.day == today.day && day.month == today.month;
            final isPast = day.isBefore(DateTime(today.year, today.month, today.day));
            return Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isToday
                          ? AppColors.accent
                          : (isPast ? AppColors.warn : AppColors.lineStrong),
                      width: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(letters[index], style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft)),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _monthGrid(DateTime today) {
    final first = DateTime(today.year, today.month, 1);
    final days = DateTime(today.year, today.month + 1, 0).day;
    final leading = (first.weekday + 6) % 7;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${_monthName(today.month)} ${today.year}',
              style: AppType.display.copyWith(fontSize: 16),
            ),
            const Spacer(),
            Text('0% kept', style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkSoft)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((letter) {
            return Expanded(
              child: Center(
                child: Text(letter, style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint)),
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
            for (var day = 1; day <= days; day++)
              Builder(builder: (context) {
                final date = DateTime(today.year, today.month, day);
                final isToday = day == today.day;
                final isPast = date.isBefore(DateTime(today.year, today.month, today.day));
                return Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: isToday
                          ? AppColors.accent
                          : (isPast ? AppColors.warn : AppColors.line),
                      width: isToday ? 1.8 : 1,
                    ),
                  ),
                  child: Text(
                    '$day',
                    style: AppType.body.copyWith(
                      fontSize: 11.5,
                      color: isPast ? AppColors.warn : AppColors.inkSoft,
                    ),
                  ),
                );
              }),
          ],
        ),
      ],
    );
  }

  static String _monthName(int month) {
    const names = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return names[month - 1];
  }

  Widget _stat(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: AppColors.warn),
              const SizedBox(width: 5),
              Text(value, style: AppType.display.copyWith(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkSoft)),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 34, color: AppColors.line);

  Widget _key(Color colour, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft)),
      ],
    );
  }
}
