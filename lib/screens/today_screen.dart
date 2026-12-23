import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/notify.dart';
import '../data/settings_store.dart';
import '../data/store.dart';
import '../models/quest.dart';
import '../theme/app_theme.dart';
import '../widgets/reveal.dart';
import '../widgets/section_label.dart';
import '../widgets/mark.dart';
import '../widgets/quest_history_sheet.dart';
import '../widgets/quest_row.dart';
import 'coach_screen.dart';
import 'gates_screen.dart';
import 'settings_screen.dart';
import 'share_screen.dart';

/// The room you open first: who you are, what is left, and one tap to start.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  /// 0 as entered, 1 by rank (heaviest first), 2 A to Z.
  int _sort = 0;

  int _show = 0; // 0 all, 1 habits, 2 to-dos (mirrors the store)
  bool _viewLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewLoaded) return;
    final store = StoreScope.of(context);
    _sort = store.questSort;
    _show = store.questShow;
    _viewLoaded = true;
  }

  void _openSort(BuildContext context, Store store) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Sort and filter', style: AppType.display.copyWith(fontSize: 24)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(sheetContext),
                    child: Icon(Icons.close_rounded, size: 20, color: AppColors.inkSoft),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'SHOW',
                style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.3, color: AppColors.inkFaint),
              ),
              const SizedBox(height: 8),
              _sheetSeg(sheetContext, ['All', 'Habits', 'To-dos'], store.questShow, (index) {
                setSheet(() => _show = index);
                store.setQuestView(show: index);
                setState(() {});
              }),
              const SizedBox(height: 18),
              Text(
                'ORDER',
                style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.3, color: AppColors.inkFaint),
              ),
              const SizedBox(height: 8),
              _sheetSeg(sheetContext, ['My order', 'Most XP', 'A to Z'], store.questSort, (index) {
                setSheet(() => _sort = index);
                store.setQuestView(sort: index);
                setState(() {});
              }),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openReorder(context, store);
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.panel2,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Icon(Icons.drag_indicator_rounded, size: 18, color: AppColors.inkSoft),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Reorder quests', style: AppType.display.copyWith(fontSize: 15)),
                            const SizedBox(height: 2),
                            Text(
                              'Drag the handles, then tap Done',
                              style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.inkSoft),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_rounded, size: 17, color: AppColors.inkSoft),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Tip: hold any quest to drag it, or double-tap it to cross it off.',
                style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkFaint),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetSeg(BuildContext context, List<String> labels, int active, ValueChanged<int> onPick) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final on = active == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onPick(index),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? AppColors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  labels[index],
                  style: AppType.body.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: on ? Colors.white : AppColors.inkSoft,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  void _openReorder(BuildContext context, Store store) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        builder: (sheetContext, controller) => Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Reorder quests', style: AppType.display.copyWith(fontSize: 22)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(sheetContext),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Done',
                        style: AppType.body.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ReorderableListView.builder(
                  itemCount: store.quests.length,
                  onReorder: (oldIndex, newIndex) => store.reorderQuests(oldIndex, newIndex),
                  itemBuilder: (context, index) {
                    final quest = store.quests[index];
                    return Container(
                      key: ValueKey(quest.id),
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.panel2,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.drag_indicator_rounded, size: 18, color: AppColors.inkFaint),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(quest.title, style: AppType.body.copyWith(fontSize: 13.5)),
                          ),
                          Text(
                            '+${quest.xp} xp',
                            style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.warn),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Quest> _sorted(List<Quest> quests) {
    var list = List<Quest>.from(quests);

    final show = _show != 0 ? _show : 0;
    if (show == 1) {
      list = list.where((quest) => quest.frequency == 'Every day').toList();
    } else if (show == 2) {
      list = list.where((quest) => quest.frequency != 'Every day').toList();
    }

    switch (_sort) {
      case 1:
        list.sort((a, b) => b.xp.compareTo(a.xp));
        break;
      case 2:
        list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
    }
    return list;
  }
  Timer? _tick;
  String _left = '--:--:--';

  @override
  void initState() {
    super.initState();
    _left = _untilMidnight();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = _untilMidnight();
      if (next != _left && mounted) setState(() => _left = next);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  static String _untilMidnight() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    final gap = midnight.difference(now);
    final hours = gap.inHours.toString().padLeft(2, '0');
    final minutes = (gap.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (gap.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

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
                Reveal(delay: const Duration(milliseconds: 60), child: _stats(store)),
                Reveal(delay: const Duration(milliseconds: 120), child: _rushCard(store)),
                Reveal(delay: const Duration(milliseconds: 180), child: _rewardCard(store)),
                const SizedBox(height: 12),
                _coachDoor(context),
                const SizedBox(height: 22),
                Reveal(delay: const Duration(milliseconds: 240), child: _questsHeader(store)),
                const SizedBox(height: 12),
                ..._sorted(store.quests).asMap().entries.map(
                  (entry) {
                    final quest = entry.value;
                    final step = 300 + entry.key * 40;
                    return Reveal(
                      key: ValueKey('reveal-${quest.id}'),
                      delay: Duration(milliseconds: step > 640 ? 640 : step),
                      child: QuestRow(
                        key: ValueKey(quest.id),
                        quest: quest,
                        onToggle: () async {
                          await store.toggle(quest.id);
                          if (store.cleared == store.total && store.total > 0) {
                            await Notify.dayKept(store.streak, store.cleared);
                          }
                        },
                        onRemove: () => store.removeQuest(quest.id),
                        onEdit: () => _editQuest(store, quest),
                        showImage: SettingsScope.of(context).questPictures,
                      ),
                    );
                  },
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
        const SoloriseWordmark(),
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
          icon: Icon(Icons.tune_rounded, size: 18, color: AppColors.inkSoft),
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
          icon: Icon(Icons.ios_share_rounded, size: 18, color: AppColors.inkSoft),
        ),
        Builder(
          builder: (context) => IconButton(
            onPressed: () => Scaffold.of(context).openEndDrawer(),
            icon: Icon(Icons.menu_rounded, size: 20, color: AppColors.inkSoft),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
          ),
        ),
      ],
    );
  }

  /// Twelve faces, kept on the phone. Tapping one saves it.
  Future<void> _pickAvatar(Store store) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.panel2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheet) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pick a face', style: AppType.display.copyWith(fontSize: 17)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: List<Widget>.generate(12, (index) {
                    final id = (index + 1).toString().padLeft(2, '0');
                    final active = store.avatar == id;
                    return GestureDetector(
                      onTap: () => Navigator.pop(sheet, id),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.panel3,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active ? AppColors.accent : AppColors.line,
                            width: active ? 2 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/avatars/$id.webp',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => Center(
                            child: Text(id, style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkFaint)),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null && mounted) await store.saveAvatar(picked);
  }

  /// The name, kept to letters, two to twelve of them.
  Future<void> _editName(Store store) async {
    final controller = TextEditingController(text: store.name);
    final typed = await showDialog<String>(
      context: context,
      builder: (dialog) {
        return AlertDialog(
          backgroundColor: AppColors.panel2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text('Your name', style: AppType.display.copyWith(fontSize: 18)),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            style: AppType.body.copyWith(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Letters only, 2 to 12',
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.accent),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text('Cancel', style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, controller.text.trim()),
              child: Text(
                'Save',
                style: AppType.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.accent),
              ),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (!mounted || typed == null) return;
    final name = typed.trim();
    if (!RegExp(r'^[A-Za-z]{2,12}$').hasMatch(name)) return;
    await store.saveName(name);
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
              GestureDetector(
                onTap: () => _pickAvatar(store),
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.panel3,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  child: Image.asset(
                    'assets/avatars/${store.avatar}.webp',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Center(
                      child: Text(
                        store.name.isEmpty ? '?' : store.name.characters.first.toUpperCase(),
                        style: AppType.display.copyWith(fontSize: 22),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            store.name.isEmpty ? 'Unnamed' : store.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.display.copyWith(fontSize: 26),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => _editName(store),
                          child: Icon(Icons.edit_rounded, size: 15, color: AppColors.inkFaint),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.line),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.local_fire_department_rounded, size: 13, color: AppColors.warn),
                          const SizedBox(width: 3),
                          Text(
                            '${store.streak} days',
                            style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.warn),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.ac_unit_rounded, size: 13, color: AppColors.accent),
                          const SizedBox(width: 3),
                          Text(
                            '${store.freezers}',
                            style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.inkSoft),
                          ),
                        ],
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
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      'assets/ranks/${_rankLetter(store.level)}.webp',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => Center(
                        child: Text(
                          _rankLetter(store.level),
                          style: AppType.display.copyWith(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Row(
                children: [
                  CountUp(
                    value: store.xp,
                    style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
                  ),
                  Text(
                    '/1000',
                    style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                'LEVEL ${store.level}',
                style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
              ),
            ],
          ),
          const SizedBox(height: 6),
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
                valueColor: AlwaysStoppedAnimation(AppColors.accent),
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
              const SectionLabel('Resets in'),
              const SizedBox(height: 4),
              Text(_left, style: AppType.display.copyWith(fontSize: 22, color: AppColors.accent)),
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
            Icon(Icons.auto_awesome_rounded, size: 18, color: AppColors.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Ask the coach',
                style: AppType.body.copyWith(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ),
            Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.accent),
          ],
        ),
      ),
    );
  }

  Widget _rushCard(Store store) {
    final joined = store.xpRushJoined;
    final left = 7 - DateTime.now().weekday;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.bolt_rounded, size: 20, color: AppColors.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This week · $left ${left == 1 ? 'day' : 'days'} left',
                  style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
                ),
                const SizedBox(height: 2),
                Text('XP Rush', style: AppType.display.copyWith(fontSize: 16)),
                const SizedBox(height: 2),
                Text(
                  joined ? 'Joined · +50 xp paid' : 'Join for +50 XP',
                  style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: joined ? null : () => store.joinXpRush(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: joined ? AppColors.panel3 : AppColors.accent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                joined ? 'Joined' : 'Join',
                style: AppType.body.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: joined ? AppColors.inkSoft : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rewardCard(Store store) {
    final milestone = store.nextReward;
    if (milestone == null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () async {
        final bonus = await store.claimReward();
        if (!mounted || bonus == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Day $milestone reward: +$bonus xp and a freezer.',
              style: AppType.body.copyWith(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: AppColors.ink,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.accent),
        ),
        child: Row(
          children: [
            Icon(Icons.card_giftcard_rounded, size: 20, color: AppColors.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Day $milestone reward is ready — tap to claim',
                style: AppType.body.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.accent),
          ],
        ),
      ),
    );
  }

  Widget _stats(Store store) {
    final battery = _battery(store);
    final gauntlet = store.total == 0 ? 0 : ((store.cleared / store.total) * 100).round();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _stat('BATTERY', '$battery%', _batteryWord(battery), onTap: () => _askSleep(store)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _stat('THE GAUNTLET', '$gauntlet%', '${store.cleared}/${store.total}'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            _sleep == null ? 'Tap battery to say how you slept' : 'Slept $_sleep hours',
            style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
          ),
        ),
      ],
    );
  }

  int? _sleep;

  int _battery(Store store) {
    final sleepPart = _sleep == null ? 20 : ((_sleep! / 8) * 40).clamp(0, 40);
    final streakPart = (store.streak * 3).clamp(0, 30);
    final platePart = store.total == 0 ? 0 : ((store.cleared / store.total) * 30).round();
    return (sleepPart + streakPart + platePart).clamp(0, 100).round();
  }

  String _batteryWord(int value) {
    if (value >= 75) return 'FULL';
    if (value >= 50) return 'STEADY';
    if (value >= 30) return 'LOW';
    return 'EMPTY';
  }

  Future<void> _askSleep(Store store) async {
    final choice = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.canvas,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How did you sleep?', style: AppType.display.copyWith(fontSize: 22)),
            const SizedBox(height: 6),
            Text(
              'The battery is sleep, streak and the plate together.',
              style: AppType.body.copyWith(fontSize: 12, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 16),
            Row(
              children: [5, 6, 7, 8, 9].map((hours) {
                final active = _sleep == hours;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context, hours),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? AppColors.accent.withValues(alpha: 0.12) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: active ? AppColors.accent : AppColors.line),
                        ),
                        child: Text(
                          '${hours}h',
                          style: AppType.body.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: active ? AppColors.accent : AppColors.inkSoft,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
    if (choice != null && mounted) setState(() => _sleep = choice);
  }

  Widget _stat(String label, String value, String foot, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            const SectionLabel('Daily quests'),
            const SizedBox(height: 4),
            Text(
              '${store.cleared} OF ${store.total} CLEARED',
              style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkFaint),
            ),
          ],
        ),
        const Spacer(),
        _miniAction(Icons.tune_rounded, () => _openSort(context, store), filled: false),
        const SizedBox(width: 6),
        _miniAction(
          Icons.route_rounded,
          () => Navigator.of(context).push(
            PageRouteBuilder(
              transitionDuration: pageDuration,
              pageBuilder: (_, animation, __) => FadeTransition(
                opacity: animation,
                child: Scaffold(
                  backgroundColor: AppColors.canvas,
                  body: const GatesScreen(),
                ),
              ),
            ),
          ),
          filled: false,
        ),
        const SizedBox(width: 6),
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

  Widget _moveButton(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.inkSoft),
            const SizedBox(width: 5),
            Text(label, style: AppType.body.copyWith(fontSize: 11.5)),
          ],
        ),
      ),
    );
  }

  Future<void> _addQuest(Store store) async {
    final controller = TextEditingController();
    final description = TextEditingController();
    var rank = 'D';
    var category = 'Mind';
    final title = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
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
                hintText: 'Title — e.g. Read 20 pages',
                hintStyle: AppType.body.copyWith(color: AppColors.inkFaint),
                filled: true,
                fillColor: AppColors.panel2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.line),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: description,
              maxLines: 2,
              style: AppType.body.copyWith(fontSize: 13.5),
              decoration: InputDecoration(
                hintText: 'Description — why this one matters',
                hintStyle: AppType.body.copyWith(fontSize: 13, color: AppColors.inkFaint),
                filled: true,
                fillColor: AppColors.panel2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.line),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('RANK', style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.2, color: AppColors.inkFaint)),
            const SizedBox(height: 6),
            Row(
              children: ['E', 'D', 'C', 'B', 'A', 'S'].map((letter) {
                final active = rank == letter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setSheet(() => rank = letter),
                    child: Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? AppColors.accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: active ? AppColors.accent : AppColors.line),
                      ),
                      child: Text(
                        letter,
                        style: AppType.display.copyWith(
                          fontSize: 12,
                          color: active ? Colors.white : AppColors.inkSoft,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Text('CATEGORY', style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.2, color: AppColors.inkFaint)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: ['Mind', 'Body', 'Money', 'Work', 'People', 'Spirit'].map((item) {
                final active = category == item;
                return GestureDetector(
                  onTap: () => setSheet(() => category = item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: active ? AppColors.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: active ? AppColors.accent : AppColors.line),
                    ),
                    child: Text(
                      item,
                      style: AppType.body.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : AppColors.inkSoft,
                      ),
                    ),
                  ),
                );
              }).toList(),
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
      ),
    );
    if (title != null && title.trim().isNotEmpty) {
      await store.addQuest(
        title,
        rank,
        1,
        description: description.text.trim(),
        category: category,
      );
    }
  }

  Future<void> _editQuest(Store store, Quest quest) async {
    final title = TextEditingController(text: quest.title);
    final target = TextEditingController(text: '${quest.target}');
    var frequency = quest.frequency;
    var difficulty = quest.difficulty;
    var picture = quest.image;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Edit the quest', style: AppType.display.copyWith(fontSize: 22)),
                const SizedBox(height: 14),
                TextField(
                  controller: title,
                  style: AppType.body.copyWith(fontSize: 16),
                  decoration: InputDecoration(
                    labelText: 'Name',
                    filled: true,
                    fillColor: AppColors.panel2,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'HOW OFTEN',
                  style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.2, color: AppColors.inkFaint),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: ['Every day', '3× a week', '5× a week'].map((option) {
                    final active = frequency == option;
                    return GestureDetector(
                      onTap: () => setSheet(() => frequency = option),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: active ? AppColors.accent : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: active ? AppColors.accent : AppColors.line),
                        ),
                        child: Text(
                          option,
                          style: AppType.body.copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : AppColors.inkSoft,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    showQuestHistory(context, quest);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.insights_rounded, size: 14, color: AppColors.accent),
                        const SizedBox(width: 6),
                        Text('History and streak', style: AppType.body.copyWith(fontSize: 11.5)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'ORDER',
                  style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.2, color: AppColors.inkFaint),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _moveButton('Move up', Icons.arrow_upward_rounded, () {
                      final index = store.quests.indexWhere((item) => item.id == quest.id);
                      if (index > 0) store.reorderQuests(index, index - 1);
                    }),
                    const SizedBox(width: 8),
                    _moveButton('Move down', Icons.arrow_downward_rounded, () {
                      final index = store.quests.indexWhere((item) => item.id == quest.id);
                      if (index >= 0 && index < store.quests.length - 1) {
                        store.reorderQuests(index, index + 2);
                      }
                    }),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: target,
                  keyboardType: TextInputType.number,
                  style: AppType.body.copyWith(fontSize: 16),
                  decoration: InputDecoration(
                    labelText: 'Target',
                    filled: true,
                    fillColor: AppColors.panel2,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 900,
                          imageQuality: 70,
                        );
                        if (picked != null) setSheet(() => picture = picked.path);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.image_outlined, size: 15, color: AppColors.inkSoft),
                            const SizedBox(width: 6),
                            Text('Picture', style: AppType.body.copyWith(fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (picture != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: picture!.startsWith('assets/')
                              ? Image.asset(picture!, fit: BoxFit.cover)
                              : Image.file(File(picture!), fit: BoxFit.cover, errorBuilder: (context, error, stack) => Container(color: AppColors.panel3)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Rank', style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint)),
                const SizedBox(height: 8),
                Row(
                  children: ['E', 'D', 'C', 'B', 'A', 'S'].map((rank) {
                    final active = difficulty == rank;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () => setSheet(() => difficulty = rank),
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active ? AppColors.accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: active ? AppColors.accent : AppColors.line),
                          ),
                          child: Text(
                            rank,
                            style: AppType.display.copyWith(
                              fontSize: 14,
                              color: active ? Colors.white : AppColors.inkSoft,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(
                      'Save',
                      style: AppType.body.copyWith(fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true) {
      await store.updateQuest(
        quest.id,
        title: title.text,
        difficulty: difficulty,
        target: int.tryParse(target.text) ?? quest.target,
        image: picture,
        frequency: frequency,
      );
    }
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

