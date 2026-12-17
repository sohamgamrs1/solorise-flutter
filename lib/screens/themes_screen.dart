import 'package:flutter/material.dart';

import '../data/store.dart';
import '../data/theme_store.dart';
import '../theme/app_theme.dart';
import '../theme/palettes.dart';
import '../widgets/section_label.dart';

/// The rooms, with the ones a rank has not opened yet still visible.
class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final themes = ThemeScope.of(context);
    final rank = _rankLetter(store.level);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Themes', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          const SectionLabel('Rooms'),
          const SizedBox(height: 10),
          Text('Ten rooms.\nOne record.', style: AppType.display.copyWith(fontSize: 30, height: 1.08)),
          const SizedBox(height: 16),
          ...palettes.map((palette) {
            final open = themes.unlocked(palette, rank);
            final active = themes.current.id == palette.id;
            return GestureDetector(
              onTap: open ? () => themes.pick(palette) : null,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.panel2,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: active ? palette.accent : palette.border,
                    width: active ? 1.8 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [palette.accent, palette.panel3],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            palette.name,
                            style: AppType.title.copyWith(fontSize: 14, color: palette.ink),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            palette.line,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.small.copyWith(fontSize: 10.5, color: palette.inkFaint),
                          ),
                        ],
                      ),
                    ),
                    if (!open)
                      Row(
                        children: [
                          Icon(Icons.lock_outline_rounded, size: 14, color: palette.inkFaint),
                          const SizedBox(width: 4),
                          Text(
                            palette.rankLock ?? '',
                            style: AppType.display.copyWith(fontSize: 12, color: palette.inkFaint),
                          ),
                        ],
                      )
                    else if (active)
                      Icon(Icons.check_circle_rounded, size: 18, color: palette.accent),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          Text(
            'A locked room opens when your rank reaches its letter.',
            style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
          ),
        ],
      ),
    );
  }

  static String _rankLetter(int level) {
    if (level >= 55) return 'S';
    if (level >= 40) return 'A';
    if (level >= 28) return 'B';
    if (level >= 18) return 'C';
    if (level >= 8) return 'D';
    return 'E';
  }
}
