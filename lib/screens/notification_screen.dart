import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'onboarding_screen.dart';

/// The card that appears once the slides are done: the system says you qualify.
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  void _accept(BuildContext context) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: pageDuration,
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: const OnboardingScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.panel2,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 30),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline_rounded, size: 19, color: AppColors.ink),
                    const SizedBox(width: 8),
                    Text(
                      'NOTIFICATION',
                      style: AppType.display.copyWith(fontSize: 19, letterSpacing: 0.6),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text.rich(
                  TextSpan(
                    text: 'You have acquired the qualifications to be a ',
                    style: AppType.body.copyWith(fontSize: 14, height: 1.5, color: AppColors.inkSoft),
                    children: [
                      TextSpan(
                        text: 'Player',
                        style: AppType.body.copyWith(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: AppColors.accent,
                        ),
                      ),
                      TextSpan(
                        text: '. Will you accept?',
                        style: AppType.body.copyWith(fontSize: 14, color: AppColors.inkSoft),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: 190,
                  height: 52,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.lineStrong),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => _accept(context),
                    child: Text(
                      'ACCEPT',
                      style: AppType.display.copyWith(fontSize: 14, letterSpacing: 1.2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
