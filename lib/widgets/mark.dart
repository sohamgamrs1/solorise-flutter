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
        color: filled ? AppColors.pine : Colors.transparent,
        borderRadius: BorderRadius.circular(size * 0.30),
        border: filled ? null : Border.all(color: AppColors.ink, width: size * 0.07),
      ),
      alignment: Alignment.center,
      child: Text(
        'S',
        style: AppTheme.build().textTheme.titleMedium?.copyWith(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w600,
              fontSize: size * 0.56,
              height: 1,
              color: filled ? Colors.white : AppColors.ink,
            ),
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
