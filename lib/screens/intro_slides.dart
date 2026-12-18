import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'notification_screen.dart';

/// The five slides before the questions: why any of this matters.
class IntroSlides extends StatefulWidget {
  const IntroSlides({super.key});

  @override
  State<IntroSlides> createState() => _IntroSlidesState();
}

class _IntroSlidesState extends State<IntroSlides> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = <({String image, String title, String line})>[
    (
      image: 'assets/onboarding/slide-1.webp',
      title: 'Lost potential',
      line: 'Your ideal physique and confidence wait behind inaction.',
    ),
    (
      image: 'assets/onboarding/slide-2.webp',
      title: 'Mental decline',
      line: 'Low mood and anxiety grow in physical stagnation.',
    ),
    (
      image: 'assets/onboarding/slide-3.webp',
      title: 'Heart health risk',
      line: 'Cardiovascular disease builds quietly in a still body.',
    ),
    (
      image: 'assets/onboarding/slide-5.webp',
      title: 'Chronic fatigue',
      line: 'Untapped energy fades a little with every inactive day.',
    ),
    (
      image: 'assets/onboarding/slide-4.webp',
      title: 'Time to change',
      line: 'Every journey begins with one step. Take yours now.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < _slides.length - 1) {
      _controller.nextPage(duration: pageDuration, curve: pageCurve);
      return;
    }
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: pageDuration,
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: const NotificationScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_page];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (index) => setState(() => _page = index),
            itemBuilder: (context, index) => Image.asset(
              _slides[index].image,
              fit: BoxFit.cover,
            ),
          ),
          // the picture sinks into the page so the words stay readable
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.canvas.withValues(alpha: 0.10),
                  AppColors.canvas.withValues(alpha: 0.55),
                  AppColors.canvas,
                ],
                stops: const [0.0, 0.55, 0.82],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: pageDuration,
                    child: Column(
                      key: ValueKey(_page),
                      children: [
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: AppType.display.copyWith(fontSize: 34, height: 1.1),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          slide.line,
                          textAlign: TextAlign.center,
                          style: AppType.body.copyWith(
                            fontSize: 14.5,
                            height: 1.5,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (index) {
                      final active = index == _page;
                      return AnimatedContainer(
                        duration: pageDuration,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 9 : 8,
                        height: active ? 9 : 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active ? AppColors.accent : AppColors.lineStrong,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      ),
                      onPressed: _next,
                      child: Text(
                        _page == _slides.length - 1 ? 'Get started' : 'Next',
                        style: AppType.body.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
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
}
