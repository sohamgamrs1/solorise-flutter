import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The six body focuses, as pictures. Tapping one narrows the plans.
class BodyFocusRail extends StatelessWidget {
  const BodyFocusRail({super.key, required this.selected, required this.onPick});

  final String selected;
  final ValueChanged<String> onPick;

  static const focuses = <({String id, String label})>[
    (id: 'full-body', label: 'Full Body'),
    (id: 'abs', label: 'Abs'),
    (id: 'arm', label: 'Arm'),
    (id: 'butt-leg', label: 'Butt & Leg'),
    (id: 'chest', label: 'Chest'),
    (id: 'shoulder', label: 'Shoulder'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: focuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final focus = focuses[index];
          final active = selected == focus.id;
          return GestureDetector(
            onTap: () => onPick(active ? '' : focus.id),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: active ? AppColors.accent : AppColors.line,
                      width: active ? 2.2 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset('assets/focus/${focus.id}.webp', fit: BoxFit.cover),
                ),
                const SizedBox(height: 6),
                Text(
                  focus.label,
                  style: AppType.small.copyWith(
                    fontSize: 10,
                    color: active ? AppColors.accent : AppColors.inkSoft,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
