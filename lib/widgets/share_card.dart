import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The six cards, drawn rather than photographed: no images, no loading, no
/// waiting for a picture before the card can be saved.
enum ShareVariant { medal, record, spine, month, streakRank, ledger }

extension ShareVariantLabel on ShareVariant {
  String get label => switch (this) {
        ShareVariant.medal => 'Rank',
        ShareVariant.record => 'Record',
        ShareVariant.spine => 'Spine',
        ShareVariant.month => 'Month',
        ShareVariant.streakRank => 'Streak',
        ShareVariant.ledger => 'Ledger',
      };
}

class ShareData {
  const ShareData({
    required this.name,
    required this.level,
    required this.rank,
    required this.quests,
    required this.streak,
    required this.longest,
    required this.days,
    required this.gates,
    required this.workouts,
  });

  final String name;
  final int level;
  final String rank;
  final int quests;
  final int streak;
  final int longest;
  final int days;
  final int gates;
  final int workouts;
}

/// One card, 4:5, in the app's own colours.
class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.variant, required this.data});

  final ShareVariant variant;
  final ShareData data;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.canvas,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: switch (variant) {
            ShareVariant.medal => _medal(),
            ShareVariant.record => _record(),
            ShareVariant.spine => _spine(),
            ShareVariant.month => _month(),
            ShareVariant.streakRank => _streakRank(),
            ShareVariant.ledger => _ledger(),
          },
        ),
      ),
    );
  }

  Widget _top(String label) => Text(
        label.toUpperCase(),
        style: AppType.small.copyWith(fontSize: 9, letterSpacing: 2.6, color: AppColors.inkFaint),
      );

  Widget _name(double size) => Text(
        data.name.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppType.display.copyWith(fontSize: size),
      );

  Widget _foot() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('SOLORISE', style: AppType.wordmark.copyWith(fontSize: 8)),
          Text(
            'LEVEL ${data.level} · ${data.rank}',
            style: AppType.small.copyWith(fontSize: 8, color: AppColors.inkFaint),
          ),
        ],
      );

  Widget _medal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _top('Rank'),
        const SizedBox(height: 8),
        _RankDisc(rank: data.rank, size: 118),
        const SizedBox(height: 12),
        _name(24),
        const SizedBox(height: 4),
        Text(
          'Level ${data.level} · ${data.rank} rank',
          style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${data.streak}',
              style: AppType.display.copyWith(fontSize: 22),
            ),
            const SizedBox(width: 6),
            Text('day streak', style: AppType.body.copyWith(fontSize: 11, color: AppColors.inkSoft)),
          ],
        ),
        const Spacer(),
        _foot(),
      ],
    );
  }

  Widget _record() {
    final rows = <(String, String)>[
      ('quests cleared', '${data.quests}'),
      ('days kept', '${data.days}'),
      ('gates closed', '${data.gates}'),
      ('workouts', '${data.workouts}'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _top('The record'),
        const SizedBox(height: 6),
        _name(24),
        const SizedBox(height: 12),
        ...rows.map((row) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(row.$1, style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.inkSoft)),
                  Text(row.$2, style: AppType.display.copyWith(fontSize: 16)),
                ],
              ),
            )),
        const Spacer(),
        _foot(),
      ],
    );
  }

  Widget _spine() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _top('The spine'),
        const SizedBox(height: 6),
        _name(24),
        const Spacer(),
        ...List.generate(14, (index) {
          final kept = index < data.streak.clamp(0, 14);
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: kept ? AppColors.accent : AppColors.panel3,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 6,
                  width: kept ? 120 : 60,
                  decoration: BoxDecoration(
                    color: kept ? AppColors.accent.withValues(alpha: 0.35) : AppColors.panel3,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          );
        }),
        const Spacer(),
        _foot(),
      ],
    );
  }

  Widget _month() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _top('The month'),
        const SizedBox(height: 6),
        _name(22),
        const SizedBox(height: 14),
        Expanded(
          child: GridView.count(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            physics: const NeverScrollableScrollPhysics(),
            children: List.generate(28, (index) {
              final kept = index < data.days.clamp(0, 28);
              return Container(
                decoration: BoxDecoration(
                  color: kept ? AppColors.accent.withValues(alpha: 0.7) : AppColors.panel3,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 10),
        _foot(),
      ],
    );
  }

  Widget _streakRank() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _top('Streak'),
        const Spacer(),
        Text('${data.streak}', style: AppType.display.copyWith(fontSize: 72, height: 1)),
        Text('days in a row', style: AppType.body.copyWith(fontSize: 12, color: AppColors.inkSoft)),
        const SizedBox(height: 14),
        _RankDisc(rank: data.rank, size: 64),
        const SizedBox(height: 10),
        Text(
          'longest ${data.longest}',
          style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
        ),
        const Spacer(),
        _foot(),
      ],
    );
  }

  Widget _ledger() {
    final rows = <(String, String)>[
      ('quests', '${data.quests}'),
      ('days', '${data.days}'),
      ('gates', '${data.gates}'),
      ('workouts', '${data.workouts}'),
      ('longest', '${data.longest}'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _top('The ledger'),
        const SizedBox(height: 6),
        _name(22),
        const SizedBox(height: 10),
        ...rows.map((row) => Container(
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.line)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(row.$1, style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint)),
                  Text(row.$2, style: AppType.display.copyWith(fontSize: 15)),
                ],
              ),
            )),
        const Spacer(),
        _foot(),
      ],
    );
  }
}

/// The rank mark, drawn: a shape per rank, no image to load.
class _RankDisc extends StatelessWidget {
  const _RankDisc({required this.rank, required this.size});

  final String rank;
  final double size;

  Color get _colour => switch (rank) {
        'S' => const Color(0xFF7A5BD6),
        'A' => const Color(0xFFB4402F),
        'B' => const Color(0xFFC08A22),
        'C' => const Color(0xFF1F7A78),
        'D' => const Color(0xFF4A5568),
        _ => const Color(0xFF6B7280),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_colour.withValues(alpha: 0.9), _colour.withValues(alpha: 0.55)],
        ),
        border: Border.all(color: Colors.white, width: size * 0.03),
        boxShadow: [
          BoxShadow(color: _colour.withValues(alpha: 0.28), blurRadius: size * 0.22, offset: const Offset(0, 8)),
        ],
      ),
      child: Text(
        rank,
        style: AppType.display.copyWith(fontSize: size * 0.42, color: Colors.white),
      ),
    );
  }
}
