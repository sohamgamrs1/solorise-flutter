import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';

/// What a missed day costs, and where a freezer is bought with XP.
class PenaltyScreen extends StatelessWidget {
  const PenaltyScreen({super.key});

  static const _cost = 250;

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
        title: Text('Penalty', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text('What a missed\nday costs.', style: AppType.display.copyWith(fontSize: 30, height: 1.1)),
          const SizedBox(height: 10),
          Text(
            'A quest left unticked is a penalty the next morning, unless a freezer is '
            'spent to hold the streak.',
            style: AppType.body.copyWith(fontSize: 13.5, height: 1.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _box('PENALTIES', '${store.penalties}', 'on record')),
              const SizedBox(width: 12),
              Expanded(child: _box('FREEZERS', '${store.freezers}', 'in the vault')),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.panel2,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('A missed quest', style: AppType.title.copyWith(fontSize: 15)),
                const SizedBox(height: 8),
                _line('−50 xp from the record'),
                _line('the streak breaks without a freezer'),
                _line('one freezer is spent automatically if you have one'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('THE VAULT', style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.3, color: AppColors.inkFaint)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.panel2,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.ac_unit_rounded, size: 18, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Text('Streak freezer', style: AppType.title.copyWith(fontSize: 15)),
                    const Spacer(),
                    Text('$_cost xp', style: AppType.display.copyWith(fontSize: 14, color: AppColors.warn)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Holds one missed day without breaking the streak. You have ${store.freezers}.',
                  style: AppType.body.copyWith(fontSize: 12, color: AppColors.inkSoft),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: store.canAfford(_cost) ? AppColors.accent : AppColors.panel3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () async {
                      final bought = await store.buyFreezer(cost: _cost);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            bought ? 'A freezer is in the vault.' : 'Not enough xp yet.',
                            style: AppType.body.copyWith(fontSize: 13, color: Colors.white),
                          ),
                          backgroundColor: AppColors.ink,
                        ),
                      );
                    },
                    child: Text(
                      store.canAfford(_cost) ? 'Buy a freezer' : 'Need ${_cost - store.xp} more xp',
                      style: AppType.body.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: store.canAfford(_cost) ? Colors.white : AppColors.inkSoft,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (store.missedDays.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'MISSED DAYS',
              style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.3, color: AppColors.inkFaint),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.panel2,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: store.missedDays.take(10).map((day) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(Icons.close_rounded, size: 14, color: AppColors.warn),
                        const SizedBox(width: 10),
                        Text(day, style: AppType.body.copyWith(fontSize: 12.5)),
                        const Spacer(),
                        Text('−50 xp', style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.warn)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'Freezers also arrive as rewards along the roads, so a long gate is worth keeping.',
            style: AppType.small.copyWith(fontSize: 11, height: 1.5, color: AppColors.inkFaint),
          ),
        ],
      ),
    );
  }

  Widget _box(String label, String value, String foot) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.2, color: AppColors.inkFaint)),
          const SizedBox(height: 6),
          Text(value, style: AppType.display.copyWith(fontSize: 26)),
          Text(foot, style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft)),
        ],
      ),
    );
  }

  Widget _line(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Icon(Icons.circle, size: 5, color: AppColors.accent),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft))),
        ],
      ),
    );
  }
}
