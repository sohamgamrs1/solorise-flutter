import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';
import '../widgets/quest_row.dart';
import 'coach_screen.dart';
import 'settings_screen.dart';
import 'share_screen.dart';

/// The room you open first: who you are, what is left, and one tap to start.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);

    return SafeArea(
      bottom: false,
      child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
              children: [
                _header(store),
                const SizedBox(height: 18),
                _identity(store),
                const SizedBox(height: 14),
                _clock(),
                const SizedBox(height: 14),
                _stats(store),
                const SizedBox(height: 12),
                _coachDoor(context),
                const SizedBox(height: 22),
                _questsHeader(store),
                const SizedBox(height: 12),
                ...store.quests.map(
                  (quest) => QuestRow(
                    key: ValueKey(quest.id),
                    quest: quest,
                    onToggle: () => store.toggle(quest.id),
                    onRemove: () => store.removeQuest(quest.id),
                  ),
                ),
                const SizedBox(height: 6),
                _addButton(store),
              ],
            ),
          );
  }

  Widget _header(Store store) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: AppColors.ink, width: 1.8),
          ),
          alignment: Alignment.center,
          child: Text('S', style: AppType.display.copyWith(fontSize: 14, height: 1)),
        ),
        const SizedBox(width: 9),
        Text('SOLORISE', style: AppType.wordmark.copyWith(fontSize: 12)),
        const Spacer(),
        IconButton(
          onPressed: () => Navigator.of(context).push(
            PageRouteBuilder(
              transitionDuration: pageDuration,
              pageBuilder: (_, animation, __) => FadeTransition(
                opacity: animation,
                child: const SettingsScreen(),
              ),
            ),
          ),
          icon: const Icon(Icons.tune_rounded, size: 18, color: AppColors.inkSoft),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).push(
            PageRouteBuilder(
              transitionDuration: pageDuration,
              pageBuilder: (_, animation, __) => FadeTransition(
                opacity: animation,
                child: const ShareScreen(),
              ),
            ),
          ),
          icon: const Icon(Icons.ios_share_rounded, size: 18, color: AppColors.inkSoft),
        ),
      ],
    );
  }

  Widget _identity(Store store) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.panel3,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  store.name.isEmpty ? '?' : store.name.characters.first.toUpperCase(),
                  style: AppType.display.copyWith(fontSize: 22),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.name.isEmpty ? 'Unnamed' : store.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.display.copyWith(fontSize: 26),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.line),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '🔥 ${store.streak} days',
                        style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.warn),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.panel3, width: 3),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _rankLetter(store.level),
                      style: AppType.display.copyWith(fontSize: 18, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'LEVEL ${store.level}',
                    style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkFaint),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: (store.xp / 1000).clamp(0, 1)),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 6,
                backgroundColor: AppColors.panel3,
                valueColor: const AlwaysStoppedAnimation(AppColors.accent),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _clock() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('RESETS IN', style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkFaint)),
              const SizedBox(height: 4),
              Text('00:00:00', style: AppType.display.copyWith(fontSize: 22, color: AppColors.accent)),
            ],
          ),
          const Spacer(),
          Text(
            'DAY ${_weekday()}',
            style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkFaint),
          ),
        ],
      ),
    );
  }

  Widget _coachDoor(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        PageRouteBuilder(
          transitionDuration: pageDuration,
          pageBuilder: (_, animation, __) => FadeTransition(
            opacity: animation,
            child: const CoachScreen(),
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            const Icon(Icons.auto_awesome_rounded, size: 18, color: AppColors.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Ask the coach',
                style: AppType.body.copyWith(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.accent),
          ],
        ),
      ),
    );
  }

  Widget _stats(Store store) {
    return Row(
      children: [
        Expanded(child: _stat('BATTERY', '${(75 + store.streak).clamp(0, 100)}%', 'STEADY')),
        const SizedBox(width: 12),
        Expanded(child: _stat('THE GAUNTLET', '${(store.cleared * 10).clamp(0, 100)}%', '${store.cleared}/${store.total}')),
      ],
    );
  }

  Widget _stat(String label, String value, String foot) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppType.small.copyWith(fontSize: 9, color: AppColors.inkFaint)),
          const SizedBox(height: 6),
          Text(value, style: AppType.display.copyWith(fontSize: 24)),
          const SizedBox(height: 4),
          Text(foot, style: AppType.small.copyWith(fontSize: 10, color: AppColors.accent)),
        ],
      ),
    );
  }

  Widget _questsHeader(Store store) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('DAILY QUESTS', style: AppType.display.copyWith(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              '${store.cleared} OF ${store.total} CLEARED',
              style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkFaint),
            ),
          ],
        ),
        const Spacer(),
        _miniAction(Icons.add_rounded, () => _addQuest(store), filled: true),
      ],
    );
  }

  Widget _miniAction(IconData icon, VoidCallback onTap, {bool filled = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
          color: filled ? AppColors.accent.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: filled ? AppColors.accent : AppColors.line),
        ),
        child: Icon(icon, size: 18, color: filled ? AppColors.accent : AppColors.inkSoft),
      ),
    );
  }

  Widget _addButton(Store store) {
    return GestureDetector(
      onTap: () => _addQuest(store),
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Text(
          'Add a quest',
          style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
        ),
      ),
    );
  }

  Future<void> _addQuest(Store store) async {
    final controller = TextEditingController();
    final title = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('A new quest', style: AppType.display.copyWith(fontSize: 22)),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              style: AppType.body.copyWith(fontSize: 16),
              decoration: InputDecoration(
                hintText: 'One line — e.g. Read 20 pages',
                hintStyle: AppType.body.copyWith(color: AppColors.inkFaint),
                filled: true,
                fillColor: AppColors.panel2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.line),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                ),
                onPressed: () => Navigator.pop(context, controller.text),
                child: Text(
                  'Add',
                  style: AppType.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (title != null && title.trim().isNotEmpty) {
      await store.addQuest(title, 'D', 1);
    }
  }

  Future<void> _rename(Store store) async {
    final controller = TextEditingController(text: store.name);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.canvas,
        title: Text('Your name', style: AppType.display.copyWith(fontSize: 20)),
        content: TextField(controller: controller, style: AppType.body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Save')),
        ],
      ),
    );
    if (value != null) await store.saveName(value);
  }


  static String _rankLetter(int level) {
    if (level >= 55) return 'S';
    if (level >= 40) return 'A';
    if (level >= 28) return 'B';
    if (level >= 18) return 'C';
    if (level >= 8) return 'D';
    return 'E';
  }

  static String _weekday() {
    const days = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'];
    return days[DateTime.now().weekday - 1];
  }
}

