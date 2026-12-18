import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';
import '../widgets/rank_badge.dart';

/// The six bands, and where the record sits today.
class RankScreen extends StatelessWidget {
  const RankScreen({super.key});

  static const _bands = <({String rank, String name, int level})>[
    (rank: 'E', name: 'Awakening', level: 1),
    (rank: 'D', name: 'Discipline', level: 8),
    (rank: 'C', name: 'Momentum', level: 18),
    (rank: 'B', name: 'Command', level: 28),
    (rank: 'A', name: 'Ascendant', level: 40),
    (rank: 'S', name: 'Sovereign', level: 55),
  ];

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final current = _bands.lastWhere((band) => store.level >= band.level, orElse: () => _bands.first);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Rank', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text('Six medals,\nsix bands.', style: AppType.display.copyWith(fontSize: 30, height: 1.1)),
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                RankBadge(rank: current.rank, size: 120),
                const SizedBox(height: 8),
                Text(current.name, style: AppType.display.copyWith(fontSize: 20)),
                Text(
                  'LEVEL ${store.level}',
                  style: AppType.small.copyWith(fontSize: 10.5, letterSpacing: 1.2, color: AppColors.inkFaint),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ..._bands.map((band) {
            final reached = store.level >= band.level;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.panel2,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: reached ? AppColors.accent : AppColors.line),
              ),
              child: Row(
                children: [
                  Opacity(opacity: reached ? 1 : 0.35, child: RankBadge(rank: band.rank, size: 44)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(band.name, style: AppType.title.copyWith(fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(
                          'from level ${band.level}',
                          style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
                        ),
                      ],
                    ),
                  ),
                  if (reached)
                    Icon(Icons.check_circle_rounded, size: 18, color: AppColors.accent)
                  else
                    Text(
                      '${band.level - store.level} levels',
                      style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
