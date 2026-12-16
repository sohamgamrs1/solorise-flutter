import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'gates_screen.dart';
import 'today_screen.dart';

/// Four rooms and one bar. The rooms are kept alive in an IndexedStack, so
/// switching tabs never rebuilds a screen you already scrolled.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: IndexedStack(
        index: _index,
        children: const [
          TodayScreen(),
          GatesScreen(),
          _Soon(title: 'Workout', line: 'Seven plans, a guided session, a hundred moves.'),
          _Soon(title: 'Plan', line: 'Targets, the kitchen, and the plate scan.'),
        ],
      ),
      bottomNavigationBar: PineBarHost(
        index: _index,
        onSelect: (next) => setState(() => _index = next),
      ),
    );
  }
}

/// The bar, wrapped so the shell stays readable.
class PineBarHost extends StatelessWidget {
  const PineBarHost({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          height: 62,
          child: _Bar(index: index, onSelect: onSelect),
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  static const _items = <({IconData icon, String label})>[
    (icon: Icons.home_rounded, label: 'Today'),
    (icon: Icons.alt_route_rounded, label: 'Gates'),
    (icon: Icons.fitness_center_rounded, label: 'Workout'),
    (icon: Icons.article_outlined, label: 'Plan'),
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.pine,
            borderRadius: BorderRadius.circular(40),
            boxShadow: const [
              BoxShadow(color: Color(0x332C4A38), blurRadius: 24, offset: Offset(0, 10)),
            ],
          ),
          child: Row(
            children: [
              _tab(context, 0),
              _tab(context, 1),
              const SizedBox(width: 76),
              _tab(context, 2),
              _tab(context, 3),
            ],
          ),
        ),
        Positioned(
          top: -10,
          left: 0,
          right: 0,
          child: Center(
            child: GestureDetector(
              onTap: () => _scan(context),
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
      ],
    );
  }

  Widget _tab(BuildContext context, int position) {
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
            padding: EdgeInsets.symmetric(horizontal: active ? 13 : 8, vertical: 9),
            decoration: BoxDecoration(
              color: active ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.icon, size: 20, color: active ? AppColors.accent : Colors.white70),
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

  void _scan(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: pageDuration,
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: const ScanScreen(),
        ),
      ),
    );
  }
}

class _Soon extends StatelessWidget {
  const _Soon({required this.title, required this.line});

  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title.toUpperCase(), style: AppType.small.copyWith(fontSize: 10, letterSpacing: 2)),
              const SizedBox(height: 10),
              Text(title, style: AppType.display.copyWith(fontSize: 28)),
              const SizedBox(height: 8),
              Text(
                line,
                textAlign: TextAlign.center,
                style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
