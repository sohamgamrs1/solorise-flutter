import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';
import '../widgets/art_backdrop.dart';
import '../widgets/pine_bar.dart';
import '../widgets/side_menu.dart';
import 'fresh_start_screen.dart';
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

  @override
  void initState() {
    super.initState();
    // a missed day is answered the moment the app opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!StoreScope.of(context).needsFreshStart) return;
      Navigator.of(context).push(
        PageRouteBuilder(
          transitionDuration: pageDuration,
          pageBuilder: (_, animation, __) => FadeTransition(
            opacity: animation,
            child: const FreshStartScreen(),
          ),
        ),
      );
    });
  }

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
      body: Builder(
        builder: (context) {
          // the key carries the room's name, so a theme change rebuilds every
          // screen at once instead of on the third tap
          final room = AppColors.palette.id;
          const arts = ['home', 'gate', 'focus', 'progress'];
          return ArtBackdrop(
            art: arts[_index % arts.length],
            child: IndexedStack(
            index: _index,
            children: [
              TodayScreen(key: ValueKey('today-$room')),
              GatesScreen(key: ValueKey('gates-$room')),
              WorkoutScreen(key: ValueKey('workout-$room')),
              PlanScreen(key: ValueKey('plan-$room')),
            ],
            ),
          );
        },
      ),
      bottomNavigationBar: PineBar(
        index: _index,
        onSelect: (next) => setState(() => _index = next),
        onScan: () => _openScan(context),
      ),
    );
  }
}

