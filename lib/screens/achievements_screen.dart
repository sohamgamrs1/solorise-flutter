import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';

/// What the work left behind: badges, some still locked.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);

    final badges = <({String name, String line, bool earned})>[
      (name: 'First quest', line: 'One kept promise', earned: store.cleared >= 1),
      (name: 'Ten kept', line: 'Ten quests cleared', earned: store.cleared >= 10),
      (name: 'Fifty kept', line: 'Fifty quests cleared', earned: store.cleared >= 50),
      (name: 'Streak of three', line: 'Three days running', earned: store.streak >= 3),
      (name: 'Streak of seven', line: 'A full week', earned: store.streak >= 7),
      (name: 'Streak of thirty', line: 'A month', earned: store.streak >= 30),
      (name: 'Gate walker', line: 'One gate accepted', earned: store.gatesList.isNotEmpty),
      (name: 'Forger', line: 'One road made by hand', earned: store.gatesList.any((g) => g.accepted)),
      (name: 'Vault holder', line: 'A freezer in hand', earned: store.freezers > 0),
      (name: 'Level ten', line: 'Level ten reached', earned: store.level >= 10),
      (name: 'Level thirty', line: 'Level thirty reached', earned: store.level >= 30),
      (name: 'No penalty', line: 'A clean record', earned: store.penalties == 0),
    ];

    final earned = badges.where((badge) => badge.earned).length;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Achievements', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text('What the work\nleft behind.', style: AppType.display.copyWith(fontSize: 30, height: 1.1)),
          const SizedBox(height: 8),
          Text(
            '$earned of ${badges.length} earned.',
            style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.86,
            children: badges.map((badge) {
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.panel2,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: badge.earned ? AppColors.accent : AppColors.line),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Opacity(
                      opacity: badge.earned ? 1 : 0.35,
                      child: Icon(
                        badge.earned ? Icons.military_tech_rounded : Icons.lock_outline_rounded,
                        size: 26,
                        color: badge.earned ? AppColors.warn : AppColors.inkFaint,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      badge.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: AppType.body.copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      badge.line,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: AppType.small.copyWith(fontSize: 8.5, color: AppColors.inkFaint),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
