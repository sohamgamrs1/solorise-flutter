import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A page's picture, sitting far behind the content at a whisper of opacity.
class ArtBackdrop extends StatelessWidget {
  const ArtBackdrop({super.key, required this.art, required this.child});

  /// The file name without the extension, e.g. 'home', 'gate', 'focus'.
  final String art;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.68,
              child: Image.asset(
                'assets/art/$art.webp',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (context, error, stack) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        // the page colour comes back over the picture, so text stays readable
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.canvas.withValues(alpha: 0.18),
                    AppColors.canvas.withValues(alpha: 0.42),
                    AppColors.canvas.withValues(alpha: 0.82),
                  ],
                  stops: const [0.0, 0.52, 0.96],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
