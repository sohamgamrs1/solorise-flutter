import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The mark: a pine square, soft corners, a white S. One widget, used in the
/// header, the landing screen and the launcher icon, so they can never drift.
class SoloriseMark extends StatelessWidget {
  const SoloriseMark({super.key, this.size = 26, this.filled = true});

  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: filled ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(
          color: filled ? AppColors.accent.withValues(alpha: 0.35) : AppColors.ink,
          width: size * 0.06,
        ),
      ),
      alignment: Alignment.center,
      child: Padding(
        padding: EdgeInsets.all(size * 0.12),
        child: Image.asset('assets/icon/mark.png', fit: BoxFit.contain),
      ),
    );
  }
}

/// The mark and the name, the way it sits at the top of every room.
class SoloriseWordmark extends StatelessWidget {
  const SoloriseWordmark({super.key, this.markSize = 24, this.fontSize = 12});

  final double markSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SoloriseMark(size: markSize),
        SizedBox(width: markSize * 0.38),
        Text('SOLORISE', style: AppType.wordmark.copyWith(fontSize: fontSize)),
      ],
    );
  }
}
