import 'package:flutter/material.dart';

import '../screens/coach_screen.dart';
import '../screens/pro_sheet.dart';
import '../screens/settings_screen.dart';
import '../screens/themes_screen.dart';
import '../screens/share_screen.dart';
import '../theme/app_theme.dart';
import 'mark.dart';

/// The drawer: everything that is not a daily room, one tap away.
class SideMenu extends StatelessWidget {
  const SideMenu({super.key, required this.onPick});

  /// Called with the tab index for the rooms that live in the shell.
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.canvas,
      width: 300,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: const SoloriseWordmark(markSize: 26, fontSize: 13),
            ),
            Divider(height: 1, color: AppColors.line),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _room(context, Icons.home_rounded, 'Today', () {
                    Navigator.pop(context);
                    onPick(0);
                  }),
                  _room(context, Icons.alt_route_rounded, 'Gates', () {
                    Navigator.pop(context);
                    onPick(1);
                  }),
                  _room(context, Icons.fitness_center_rounded, 'Workout', () {
                    Navigator.pop(context);
                    onPick(2);
                  }),
                  _room(context, Icons.article_outlined, 'Plan', () {
                    Navigator.pop(context);
                    onPick(3);
                  }),
                  Divider(height: 20, color: AppColors.line),
                  _room(context, Icons.ios_share_rounded, 'Share cards', () {
                    Navigator.pop(context);
                    _push(context, const ShareScreen());
                  }),
                  _room(context, Icons.auto_awesome_rounded, 'The coach', () {
                    Navigator.pop(context);
                    _push(context, const CoachScreen());
                  }),
                  _room(context, Icons.palette_outlined, 'Themes', () {
                    Navigator.pop(context);
                    _push(context, const ThemesScreen());
                  }),
                  _room(context, Icons.tune_rounded, 'Settings', () {
                    Navigator.pop(context);
                    _push(context, const SettingsScreen());
                  }),
                  Divider(height: 20, color: AppColors.line),
                  _room(context, Icons.workspace_premium_rounded, 'Solorise Pro', () {
                    Navigator.pop(context);
                    showProSheet(context);
                  }),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Everything stays on this device',
                style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _room(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, size: 19, color: AppColors.inkSoft),
      title: Text(label, style: AppType.body.copyWith(fontSize: 14)),
      dense: true,
      visualDensity: VisualDensity.compact,
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: pageDuration,
        pageBuilder: (_, animation, __) => FadeTransition(opacity: animation, child: page),
      ),
    );
  }
}
