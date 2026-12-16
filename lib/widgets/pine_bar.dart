import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The bar: pine green, the active room in white, and a scan that stands above
/// the rest. It animates only the pill, never the whole bar.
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

  static const _items = <({IconData icon, String label})>[
    (icon: Icons.home_rounded, label: 'Today'),
    (icon: Icons.alt_route_rounded, label: 'Gates'),
    (icon: Icons.fitness_center_rounded, label: 'Workout'),
    (icon: Icons.article_outlined, label: 'Plan'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          height: 62,
          decoration: BoxDecoration(
            color: AppColors.pine,
            borderRadius: BorderRadius.circular(40),
            boxShadow: const [
              BoxShadow(
                color: Color(0x332C4A38),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              _tab(0, context),
              _tab(1, context),
              _scan(context),
              _tab(2, context),
              _tab(3, context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(int position, BuildContext context) {
    final active = index == position;
    final item = _items[position];

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(position),
        child: Center(
          child: AnimatedContainer(
            duration: pageDuration,
            curve: pageCurve,
            padding: EdgeInsets.symmetric(horizontal: active ? 14 : 8, vertical: 9),
            decoration: BoxDecoration(
              color: active ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  item.icon,
                  size: 20,
                  color: active ? AppColors.accent : Colors.white70,
                ),
                // the label only takes room when the room is open
                AnimatedSize(
                  duration: pageDuration,
                  curve: pageCurve,
                  child: active
                      ? Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            item.label,
                            style: AppType.body.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scan(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Center(
        child: Transform.translate(
          offset: const Offset(0, -10),
          child: GestureDetector(
            onTap: onScan,
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.pine, width: 4),
                boxShadow: const [
                  BoxShadow(color: Color(0x332C4A38), blurRadius: 16, offset: Offset(0, 8)),
                ],
              ),
              child: const Icon(Icons.qr_code_scanner_rounded, size: 26, color: AppColors.accent),
            ),
          ),
        ),
      ),
    );
  }
}
