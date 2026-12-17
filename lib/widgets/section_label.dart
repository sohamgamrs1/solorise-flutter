import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The small caps line above a section: tight, underlined, never shouting.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text.toUpperCase(),
          style: AppType.small.copyWith(
            fontSize: 10,
            letterSpacing: 0.6,
            fontWeight: FontWeight.w600,
            color: AppColors.inkFaint,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 26,
          height: 1.5,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ],
    );
  }
}
