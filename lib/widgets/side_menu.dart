import 'package:flutter/material.dart';

import '../data/store.dart';
import '../data/theme_store.dart';
import '../screens/achievements_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/coach_screen.dart';
import '../screens/discover_screen.dart';
import '../screens/mirror_screen.dart';
import '../screens/pact_screen.dart';
import '../screens/penalty_screen.dart';
import '../screens/progress_screen.dart';
import '../screens/weekly_goal_screen.dart';
import '../screens/widgets_screen.dart';
import '../screens/pro_sheet.dart';
import '../screens/rank_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/share_screen.dart';
import '../screens/themes_screen.dart';
import '../screens/you_screen.dart';
import '../theme/app_theme.dart';

/// The drawer, the way the old app had it: who you are at the top, the band you
/// are in, then one row per page.
class SideMenu extends StatelessWidget {
  const SideMenu({super.key, required this.onPick});

  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);

    return Drawer(
      backgroundColor: AppColors.canvas,
      width: 320,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: Image.asset(
                        'assets/avatars/${store.avatar}.webp',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => Container(color: AppColors.panel3),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.name.isEmpty ? 'Unnamed' : store.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.display.copyWith(fontSize: 18),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'LEVEL ${store.level}',
                          style: AppType.small.copyWith(
                            fontSize: 10,
                            letterSpacing: 1.2,
                            color: AppColors.inkFaint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, size: 20, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.line),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'E',
                      style: AppType.display.copyWith(fontSize: 11, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'E RANK',
                    style: AppType.small.copyWith(
                      fontSize: 10.5,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.line),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 6),
                children: [
                  _row(context, Icons.explore_outlined, 'Discover', 'Find a session by what you train',
                      const DiscoverScreen()),
                  _row(context, Icons.track_changes_rounded, 'Weekly goal', 'Days a week and week start',
                      const WeeklyGoalScreen()),
                  _row(context, Icons.widgets_outlined, 'Widgets', 'Three streak cards for the home screen',
                      const WidgetsScreen()),
                  _row(context, Icons.insights_rounded, 'Progress', 'Week, month and year',
                      const ProgressScreen()),
                  _row(context, Icons.calendar_month_outlined, 'Progress calendar', 'The month, kept',
                      const CalendarScreen()),
                  _row(context, Icons.verified_user_outlined, 'Penalty', 'What a missed day costs',
                      const PenaltyScreen()),
                  _row(context, Icons.share_outlined, 'Share progress', 'A card for the record',
                      const ShareScreen()),
                  _row(context, Icons.auto_awesome_rounded, 'The coach', 'One thing, then two',
                      const CoachScreen()),
                  _row(context, Icons.balance_rounded, 'The mirror', 'Weekly check-in, kept',
                      const MirrorScreen()),
                  _row(context, Icons.handshake_outlined, 'The pact', 'One friend, no feed',
                      const PactScreen()),
                  _row(context, Icons.emoji_events_outlined, 'Achievements', 'What the work left behind',
                      const AchievementsScreen()),
                  _row(context, Icons.person_outline_rounded, 'You', 'Your details and titles',
                      const YouScreen()),
                  _row(context, Icons.palette_outlined, 'Rank', 'Six medals, six bands',
                      const RankScreen()),
                  _row(context, Icons.settings_outlined, 'Settings', 'Theme, sound, data',
                      const SettingsScreen()),
                  Divider(height: 20, color: AppColors.line),
                  _row(context, Icons.palette_rounded, 'Themes', 'Seven rooms', const ThemesScreen()),
                  _row(context, Icons.workspace_premium_rounded, 'Solorise Pro', 'Everything, unlocked',
                      null, onTap: () => showProSheet(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    IconData icon,
    String title,
    String line,
    Widget? page, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: () {
        if (onTap != null) {
          onTap();
          return;
        }
        Navigator.pop(context);
        if (page == null) return;
        Navigator.of(context).push(
          PageRouteBuilder(
            transitionDuration: pageDuration,
            pageBuilder: (_, animation, __) => FadeTransition(opacity: animation, child: page),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.line),
              ),
              child: Icon(icon, size: 17, color: AppColors.accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppType.display.copyWith(fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(
                    line,
                    style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
