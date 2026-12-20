import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Terms and privacy, in plain words, with a way back.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.kind});

  /// 'terms' or 'privacy'.
  final String kind;

  @override
  Widget build(BuildContext context) {
    final terms = kind == 'terms';
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          terms ? 'Terms of service' : 'Privacy policy',
          style: AppType.display.copyWith(fontSize: 19),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text(
            terms ? 'The terms,\nin plain words.' : 'Your data,\nin plain words.',
            style: AppType.display.copyWith(fontSize: 28, height: 1.1),
          ),
          const SizedBox(height: 16),
          ...(terms
              ? const [
                  ('What this is', 'Solorise is a personal habit and training record. It is not medical advice, and it does not replace a doctor or a trainer.'),
                  ('Who may use it', 'Anyone thirteen years or older. If you are under eighteen, use it with a guardian knowing about it.'),
                  ('Your record', 'Your quests, workouts, measurements and photographs are stored on your device. We do not have an account for you and we do not hold a copy.'),
                  ('Payments', 'Pro is unlocked with a code. There is no subscription taken inside the app.'),
                  ('Changes', 'These terms may change as the app changes. The date at the top of this page is the version you accepted.'),
                ]
              : const [
                  ('What is stored', 'Your name, age, height, weight, avatar, quests, workouts, meals and photographs. All of it stays on this phone.'),
                  ('What leaves the phone', 'Nothing, unless you tap share. Sharing a card sends it wherever you send it, and nowhere else.'),
                  ('The coach', 'If you use the coach, your question is sent to the model provider to answer it. Nothing else is sent.'),
                  ('Your control', 'Settings has a full export and a full delete. Deleting removes everything from the device immediately.'),
                  ('No tracking', 'No analytics, no advertising identifiers, no third-party trackers.'),
                ]).map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.$1, style: AppType.display.copyWith(fontSize: 16)),
                  const SizedBox(height: 6),
                  Text(
                    item.$2,
                    style: AppType.body.copyWith(fontSize: 13, height: 1.6, color: AppColors.inkSoft),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.lineStrong),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () => Navigator.pop(context),
              child: Text('Back', style: AppType.body.copyWith(fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }
}
