import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';

/// Your details, and the titles the record has earned.
class YouScreen extends StatelessWidget {
  const YouScreen({super.key});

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
        title: Text('You', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: Image.asset('assets/avatars/${store.avatar}.webp', fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.name.isEmpty ? 'Unnamed' : store.name,
                      style: AppType.display.copyWith(fontSize: 24),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'LEVEL ${store.level} · ${store.xp} xp',
                      style: AppType.small.copyWith(fontSize: 10.5, letterSpacing: 1, color: AppColors.inkFaint),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _group('DETAILS', [
            _row('Age', '${store.age}'),
            _row('Height', '${store.heightCm} cm'),
            _row('Weight', '${store.weightKg} kg'),
            _row('Gender', store.gender),
            _row('Goal', store.goal),
            _row('Training', store.experience),
            _row('Days a week', '${store.daysPerWeek}'),
            _row('Focus', store.focus),
            _row('Motivation', store.motivation),
          ]),
          const SizedBox(height: 18),
          _group('TITLES', [
            _title('First light', store.streak > 0),
            _title('Seven kept', store.streak >= 7),
            _title('Thirty kept', store.streak >= 30),
            _title('A hundred quests', store.cleared >= 100),
            _title('Freezer holder', store.freezers > 0),
          ]),
        ],
      ),
    );
  }

  Widget _group(String label, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.3, color: AppColors.inkFaint)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.panel2,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Text(label, style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft)),
          const Spacer(),
          Text(value, style: AppType.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _title(String name, bool earned) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(
            earned ? Icons.workspace_premium_rounded : Icons.lock_outline_rounded,
            size: 15,
            color: earned ? AppColors.warn : AppColors.inkFaint,
          ),
          const SizedBox(width: 8),
          Text(name, style: AppType.body.copyWith(fontSize: 13)),
          const Spacer(),
          if (earned)
            Text('earned', style: AppType.small.copyWith(fontSize: 10, color: AppColors.accent))
          else
            Text('locked', style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint)),
        ],
      ),
    );
  }
}
