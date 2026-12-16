import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/pine_bar.dart';
import 'gates_screen.dart';
import 'scan_screen.dart';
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

  void _openScan(BuildContext context) {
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
      bottomNavigationBar: PineBar(
        index: _index,
        onSelect: (next) => setState(() => _index = next),
        onScan: () => _openScan(context),
      ),
    );
  }
}

/// A room that is not built yet. It says so plainly.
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
              Text(
                title.toUpperCase(),
                style: AppType.small.copyWith(fontSize: 10, letterSpacing: 2),
              ),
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
