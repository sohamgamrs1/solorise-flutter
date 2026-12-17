import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/pine_bar.dart';
import '../widgets/side_menu.dart';
import 'gates_screen.dart';
import 'plan_screen.dart';
import 'scan_screen.dart';
import 'today_screen.dart';
import 'workout_screen.dart';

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
      endDrawer: SideMenu(onPick: (index) => setState(() => _index = index)),
      body: IndexedStack(
        index: _index,
        children: const [
          TodayScreen(),
          GatesScreen(),
          WorkoutScreen(),
          PlanScreen(),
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

