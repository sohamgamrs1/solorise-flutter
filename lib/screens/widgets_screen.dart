import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';

/// The three streak cards, with a preview of each and how to place one.
class WidgetsScreen extends StatelessWidget {
  const WidgetsScreen({super.key});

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
        title: Text('Home screen widgets', style: AppType.display.copyWith(fontSize: 19)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text('Three streak cards,\none phone.', style: AppType.display.copyWith(fontSize: 26, height: 1.15)),
          const SizedBox(height: 8),
          Text(
            'Long press an empty spot on your home screen, pick Widgets, then Solorise.',
            style: AppType.body.copyWith(fontSize: 12.5, height: 1.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 20),
          _card(
            name: 'Light',
            subtitle: 'White card, pine accent',
            background: Colors.white,
            ink: const Color(0xFF10261A),
            accent: AppColors.accent,
            border: AppColors.line,
            streak: store.streak,
            level: store.level,
            cleared: store.cleared,
            total: store.total,
          ),
          const SizedBox(height: 12),
          _card(
            name: 'Dark',
            subtitle: 'Charcoal card, mint accent',
            background: const Color(0xFF12181A),
            ink: const Color(0xFFE8F1EC),
            accent: const Color(0xFF3FBF7F),
            border: const Color(0xFF1E2A24),
            streak: store.streak,
            level: store.level,
            cleared: store.cleared,
            total: store.total,
          ),
          const SizedBox(height: 12),
          _card(
            name: 'Crimson',
            subtitle: 'Oxblood card, ember accent',
            background: const Color(0xFF1A0F10),
            ink: const Color(0xFFF7E9E7),
            accent: const Color(0xFFC4553F),
            border: const Color(0xFF2A1717),
            streak: store.streak,
            level: store.level,
            cleared: store.cleared,
            total: store.total,
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.panel2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line),
            ),
            child: Text(
              'The cards read your record every thirty minutes, and the moment you open the app. '
              'Adding one is a home screen action — Android does not let an app place a widget by itself.',
              style: AppType.body.copyWith(fontSize: 12, height: 1.5, color: AppColors.inkSoft),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({
    required String name,
    required String subtitle,
    required Color background,
    required Color ink,
    required Color accent,
    required Color border,
    required int streak,
    required int level,
    required int cleared,
    required int total,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: AppType.display.copyWith(fontSize: 15)),
          Text(subtitle, style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('🔥', style: AppType.body.copyWith(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      '$streak',
                      style: AppType.display.copyWith(fontSize: 28, height: 1, color: ink),
                    ),
                    const Spacer(),
                    Text(
                      'LEVEL $level',
                      style: AppType.small.copyWith(
                        fontSize: 9,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '$cleared of $total kept today',
                  style: AppType.small.copyWith(fontSize: 10.5, color: ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
