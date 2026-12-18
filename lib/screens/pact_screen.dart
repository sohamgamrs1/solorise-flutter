import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// One friend, no feed: a promise made out loud.
class PactScreen extends StatelessWidget {
  const PactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('The pact', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text('One friend,\nno feed.', style: AppType.display.copyWith(fontSize: 30, height: 1.1)),
          const SizedBox(height: 10),
          Text(
            'Tell one person what you are keeping this month. Not a post, not a story — '
            'a person who will ask you about it.',
            style: AppType.body.copyWith(fontSize: 13.5, height: 1.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 20),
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
                Text('YOUR PACT', style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.2, color: AppColors.inkFaint)),
                const SizedBox(height: 10),
                Text(
                  'I keep my daily quests for thirty days, and I tell one person when I miss.',
                  style: AppType.body.copyWith(fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.people_outline_rounded, size: 16, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Text('Shared with nobody yet', style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'There is no feed here and there never will be. The record stays on this device.',
            style: AppType.small.copyWith(fontSize: 11, height: 1.5, color: AppColors.inkFaint),
          ),
        ],
      ),
    );
  }
}
