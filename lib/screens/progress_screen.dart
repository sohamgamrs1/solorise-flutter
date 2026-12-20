import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';

/// Week, month and year of the record, from the day log.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _tab = 0; // 0 week, 1 month, 2 year

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final today = DateTime.now();

    final kept = store.dayLog.entries.where((entry) => entry.value).length;
    final total = store.dayLog.length;
    final percent = total == 0 ? 0 : ((kept / total) * 100).round();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Progress', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text('The record,\ncounted.', style: AppType.display.copyWith(fontSize: 30, height: 1.1)),
          const SizedBox(height: 8),
          Text(
            '$kept days kept · $percent% of the days on record',
            style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _stat('STREAK', '${store.streak}', 'days')),
              const SizedBox(width: 12),
              Expanded(child: _stat('BEST', '${store.longest}', 'days')),
              const SizedBox(width: 12),
              Expanded(child: _stat('CLEARED', '${store.cleared}', 'quests')),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            height: 44,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.panel2,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [_seg('Week', 0), _seg('Month', 1), _seg('Year', 2)],
            ),
          ),
          const SizedBox(height: 16),
          if (_tab == 0) _week(store, today),
          if (_tab == 1) _month(store, today),
          if (_tab == 2) _year(store, today),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _key(AppColors.accent, 'Kept'),
              const SizedBox(width: 14),
              _key(AppColors.warn, 'Missed'),
              const SizedBox(width: 14),
              _key(AppColors.panel3, 'No record'),
            ],
          ),
        ],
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

  Widget _week(Store store, DateTime today) {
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
            final key = '${day.year}-${day.month}-${day.day}';
            final kept = store.dayLog[key];
            return Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: kept == true ? AppColors.accent : Colors.transparent,
                    border: Border.all(
                      color: kept == false
                          ? AppColors.warn
                          : (kept == true ? AppColors.accent : AppColors.lineStrong),
                      width: 1.5,
                    ),
                  ),
                  child: kept == true
                      ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                      : null,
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

  Widget _month(Store store, DateTime today) {
    final days = DateTime(today.year, today.month + 1, 0).day;
    final leading = (DateTime(today.year, today.month, 1).weekday + 6) % 7;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${_monthName(today.month)} ${today.year}', style: AppType.display.copyWith(fontSize: 16)),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          children: [
            for (var i = 0; i < leading; i++) const SizedBox.shrink(),
            for (var day = 1; day <= days; day++) _cell(store, today.year, today.month, day),
          ],
        ),
      ],
    );
  }

  Widget _year(Store store, DateTime today) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${today.year}', style: AppType.display.copyWith(fontSize: 16)),
        const SizedBox(height: 10),
        for (var month = 1; month <= 12; month++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6, top: 8),
            child: Text(
              _monthName(month),
              style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1, color: AppColors.inkFaint),
            ),
          ),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: List.generate(DateTime(today.year, month + 1, 0).day, (index) {
              final day = index + 1;
              final key = '${today.year}-$month-$day';
              final kept = store.dayLog[key];
              return Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: kept == true
                      ? AppColors.accent
                      : (kept == false ? AppColors.warn.withValues(alpha: 0.45) : AppColors.panel3),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }

  Widget _cell(Store store, int year, int month, int day) {
    final key = '$year-$month-$day';
    final kept = store.dayLog[key];
    final today = DateTime.now();
    final isToday = today.year == year && today.month == month && today.day == day;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        color: kept == true ? AppColors.accent : Colors.transparent,
        border: Border.all(
          color: isToday
              ? AppColors.ink
              : (kept == false ? AppColors.warn : AppColors.line),
          width: isToday ? 1.8 : 1,
        ),
      ),
      child: Text(
        '$day',
        style: AppType.body.copyWith(
          fontSize: 11.5,
          fontWeight: kept == true ? FontWeight.w700 : FontWeight.w500,
          color: kept == true ? Colors.white : AppColors.inkSoft,
        ),
      ),
    );
  }

  static String _monthName(int month) {
    const names = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return names[month - 1];
  }

  Widget _stat(String label, String value, String foot) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppType.small.copyWith(fontSize: 9, letterSpacing: 1.1, color: AppColors.inkFaint)),
          const SizedBox(height: 6),
          Text(value, style: AppType.display.copyWith(fontSize: 22)),
          Text(foot, style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkSoft)),
        ],
      ),
    );
  }

  Widget _key(Color colour, String label) {
    return Row(
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(color: colour, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 5),
        Text(label, style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft)),
      ],
    );
  }
}
