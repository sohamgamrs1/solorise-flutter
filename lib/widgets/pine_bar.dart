import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The bar: a straight run of icons, one white pill for the room you are in,
/// and the scan standing a little taller in the middle. No words — the icons
/// are the words.
class PineBar extends StatelessWidget {
  const PineBar({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onScan,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onScan;

  static const _items = <IconData>[
    Icons.home_rounded,
    Icons.alt_route_rounded,
    Icons.fitness_center_rounded,
    Icons.article_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.pine,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              _tab(0),
              _tab(1),
              _scan(),
              _tab(2),
              _tab(3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(int position) {
    final active = index == position;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(position),
        child: Center(
          child: AnimatedContainer(
            duration: pageDuration,
            curve: pageCurve,
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: active ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _items[position],
              size: 21,
              color: active ? AppColors.accent : Colors.white.withValues(alpha: 0.78),
            ),
          ),
        ),
      ),
    );
  }

  Widget _scan() {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onScan,
        child: Center(
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.accent, width: 2),
            ),
            child: Icon(Icons.qr_code_scanner_rounded, size: 25, color: AppColors.accent),
          ),
        ),
      ),
    );
  }
}
