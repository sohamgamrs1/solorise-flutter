import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Everything the card prints.
class RankCardData {
  const RankCardData({
    required this.name,
    required this.level,
    required this.rank,
    required this.streak,
    required this.longest,
    required this.quests,
    required this.days,
    required this.gates,
  });

  final String name;
  final int level;
  final String rank;
  final int streak;
  final int longest;
  final int quests;
  final int days;
  final int gates;
}

/// The colours a card can wear.
class RankPalette {
  const RankPalette({
    required this.name,
    required this.top,
    required this.bottom,
    required this.ink,
    required this.accent,
    required this.line,
    required this.light,
  });

  final String name;
  final Color top;
  final Color bottom;
  final Color ink;
  final Color accent;
  final Color line;
  final bool light;
}

const rankPalettes = <RankPalette>[
  RankPalette(
    name: 'Midnight',
    top: Color(0xFF1B1233),
    bottom: Color(0xFF07060F),
    ink: Color(0xFFF3F1FF),
    accent: Color(0xFF8F7BFF),
    line: Color(0xFF4B3F7A),
    light: false,
  ),
  RankPalette(
    name: 'Pine',
    top: Color(0xFF10261A),
    bottom: Color(0xFF06120C),
    ink: Color(0xFFEAF6EE),
    accent: Color(0xFF4FD08A),
    line: Color(0xFF2C5340),
    light: false,
  ),
  RankPalette(
    name: 'Crimson',
    top: Color(0xFF2A1113),
    bottom: Color(0xFF0C0506),
    ink: Color(0xFFF9E9E6),
    accent: Color(0xFFE0664A),
    line: Color(0xFF5C2A26),
    light: false,
  ),
  RankPalette(
    name: 'Ivory',
    top: Color(0xFFFBFAF5),
    bottom: Color(0xFFEDEAE0),
    ink: Color(0xFF17251C),
    accent: Color(0xFF2F6B4A),
    line: Color(0xFFCFCBBD),
    light: true,
  ),
];

/// One card, the whole record on it.
class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.data, required this.palette});

  final RankCardData data;
  final RankPalette palette;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [palette.line, palette.top],
          ),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [palette.top, palette.bottom],
            ),
          ),
          child: Column(
            children: [
              _title(),
              const SizedBox(height: 14),
              Expanded(child: Center(child: _badge())),
              const SizedBox(height: 8),
              Text(
                'LEVEL ${data.level}  ·  ${data.rank} RANK',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                  fontFamily: AppType.display.fontFamily,
                ),
              ),
              const SizedBox(height: 16),
              _streak(),
              const SizedBox(height: 16),
              _stats(),
              const SizedBox(height: 14),
              _footer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _title() {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: palette.line)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'RANK',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 3.4,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
        ),
        Expanded(child: Container(height: 1, color: palette.line)),
      ],
    );
  }

  Widget _badge() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 168,
          height: 168,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                palette.accent.withValues(alpha: 0.30),
                palette.accent.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
        Image.asset(
          'assets/ranks/${data.rank}.webp',
          height: 150,
          errorBuilder: (context, error, stack) => Container(
            width: 130,
            height: 130,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: palette.accent, width: 2),
            ),
            child: Text(
              data.rank,
              style: TextStyle(
                fontSize: 54,
                fontWeight: FontWeight.w700,
                color: palette.ink,
                fontFamily: AppType.display.fontFamily,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _streak() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.local_fire_department_rounded, size: 30, color: palette.accent),
            const SizedBox(width: 8),
            Text(
              '${data.streak}',
              style: TextStyle(
                fontSize: 44,
                height: 1,
                fontWeight: FontWeight.w700,
                color: palette.ink,
                fontFamily: AppType.display.fontFamily,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'day streak',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: palette.ink,
                fontFamily: AppType.display.fontFamily,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'LONGEST ${data.longest}',
          style: TextStyle(
            fontSize: 10.5,
            letterSpacing: 1.8,
            fontWeight: FontWeight.w700,
            color: palette.accent,
          ),
        ),
      ],
    );
  }

  Widget _stats() {
    return Row(
      children: [
        _stat(Icons.assignment_turned_in_outlined, '${data.quests}', 'QUESTS'),
        _rule(),
        _stat(Icons.calendar_month_outlined, '${data.days}', 'DAYS KEPT'),
        _rule(),
        _stat(Icons.sports_score_rounded, '${data.gates}', 'GATES'),
      ],
    );
  }

  Widget _stat(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 19, color: palette.ink.withValues(alpha: 0.85)),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              height: 1,
              fontWeight: FontWeight.w700,
              color: palette.ink,
              fontFamily: AppType.display.fontFamily,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 8.5,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w700,
              color: palette.ink.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rule() {
    return Container(width: 1, height: 42, color: palette.line);
  }

  Widget _footer() {
    return Row(
      children: [
        Image.asset(
          'assets/icon/mark.png',
          height: 15,
          errorBuilder: (context, error, stack) => const SizedBox.shrink(),
        ),
        const SizedBox(width: 6),
        Text(
          'SOLORISE',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 3,
            fontWeight: FontWeight.w700,
            color: palette.ink,
            fontFamily: AppType.display.fontFamily,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 1, color: palette.line)),
        const SizedBox(width: 10),
        Text(
          data.name.toUpperCase(),
          style: TextStyle(
            fontSize: 10.5,
            letterSpacing: 1.8,
            fontWeight: FontWeight.w700,
            color: palette.ink,
          ),
        ),
      ],
    );
  }
}
