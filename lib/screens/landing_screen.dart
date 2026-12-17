import 'package:flutter/material.dart';

import 'intro_slides.dart';
import '../theme/app_theme.dart';
import '../widgets/mark.dart';

/// The first screen: one promise, one button. Everything fades up on its own
/// beat, once, and never again while the app is open.
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  Animation<double> _step(double begin, double end) => CurvedAnimation(
        parent: _controller,
        curve: Interval(begin, end, curve: Curves.easeOutCubic),
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/opening.webp', fit: BoxFit.cover, gaplessPlayback: true),
          // the picture fades into the page instead of ending on a hard line
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.canvas.withValues(alpha: 0.30),
                  AppColors.canvas.withValues(alpha: 0.72),
                  AppColors.canvas,
                ],
                stops: const [0.0, 0.62, 0.94],
              ),
            ),
          ),
          SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fade(_step(0, 0.4), const _Header()),
              const Spacer(),
              _fade(
                _step(0.15, 0.7),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'One month · real quests · ranks',
                      style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Rise quietly.\nLevel up daily.',
                      style: AppType.display.copyWith(fontSize: 40, height: 1.05),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'A private system that turns the habits you keep into quests, '
                      'ranks and gates — and shows you the record, not a scoreboard.',
                      style: AppType.body.copyWith(
                        fontSize: 14.5,
                        height: 1.55,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              _fade(
                _step(0.35, 0.9),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    onPressed: () => Navigator.of(context).push(
                      PageRouteBuilder(
                        transitionDuration: pageDuration,
                        pageBuilder: (_, animation, __) => FadeTransition(
                          opacity: animation,
                          child: const IntroSlides(),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Begin',
                          style: AppType.body.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _fade(
                _step(0.5, 1),
                Center(
                  child: Text(
                    'Everything stays on this device',
                    style: AppType.small.copyWith(fontSize: 11.5, color: AppColors.inkFaint),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
    ),
    );
  }

  Widget _fade(Animation<double> animation, Widget child) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(animation),
        child: child,
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SoloriseWordmark(markSize: 26, fontSize: 15),
      ],
    );
  }
}

