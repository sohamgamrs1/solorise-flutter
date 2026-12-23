import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/dungeons.dart';
import '../data/store.dart';
import '../models/gate.dart';
import '../theme/app_theme.dart';
import '../widgets/reveal.dart';
import 'boss_screen.dart';

/// The gates: a goal with an end, a weight, a reward, and its own quests.
/// Two rooms — the roads you have taken, and the ones you can take.
class GatesScreen extends StatefulWidget {
  const GatesScreen({super.key});

  @override
  State<GatesScreen> createState() => _GatesScreenState();
}

class _GatesScreenState extends State<GatesScreen> {
  int _tab = 0;
  String _category = 'All';

  List<Gate> _accepted(Store store) =>
      store.gatesList.where((gate) => gate.accepted).toList(growable: false);

  List<Gate> _explore(Store store) {
    final mine = store.gatesList.map((gate) => gate.id).toSet();
    return exploreDungeons
        .where((gate) => !mine.contains(gate.id))
        .where((gate) => _category == 'All' || gate.category == _category)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final accepted = _accepted(store);
    final explore = _explore(store);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 130),
        children: [
          const SizedBox(height: 4),
          Text(
            'Gates',
            style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.4, color: AppColors.inkFaint),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              text: 'The long ',
              style: AppType.display.copyWith(fontSize: 32, height: 1.05),
              children: [
                TextSpan(
                  text: 'roads',
                  style: AppType.display.copyWith(
                    fontSize: 32,
                    height: 1.05,
                    fontStyle: FontStyle.italic,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'A gate is a goal with an end. Take a challenge, or forge one of your own.',
            style: AppType.body.copyWith(fontSize: 13.5, height: 1.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 16),
          _segmented(),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => _createDungeon(context, store),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.auto_fix_high_rounded, size: 17, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    'Create custom dungeon',
                    style: AppType.body.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (_tab == 0) ..._myGates(context, store, accepted) else ..._exploreTab(context, store, explore),
        ],
      ),
    );
  }

  Widget _segmented() {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _segment('My gates', 0),
          _segment('Explore', 1),
        ],
      ),
    );
  }

  Widget _segment(String label, int index) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            style: AppType.body.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.inkSoft,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _myGates(BuildContext context, Store store, List<Gate> accepted) {
    return [
      Row(
        children: [
          Text(
            'ACCEPTED',
            style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.4, color: AppColors.inkFaint),
          ),
          const Spacer(),
          Text(
            '${accepted.length} RUNNING',
            style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.2, color: AppColors.inkFaint),
          ),
        ],
      ),
      const SizedBox(height: 10),
      if (accepted.isEmpty)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Text(
            'Nothing running yet. Take a road from Explore.',
            style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
          ),
        )
      else
        SizedBox(
          height: 412,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: accepted.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final gate = accepted[index];
              final step = 80 + index * 70;
              return Reveal(
                key: ValueKey('gate-${gate.id}'),
                delay: Duration(milliseconds: step > 520 ? 520 : step),
                child: _DungeonCard(
                  gate: gate,
                  running: true,
                  onTap: () => _openGate(context, store, gate),
                  onLongPress: () => _editDungeon(context, store, gate),
                ),
              );
            },
          ),
        ),
      const SizedBox(height: 22),
      Row(
        children: [
          Text(
            'YOUR OWN ROADS',
            style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.4, color: AppColors.inkFaint),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _createDungeon(context, store),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  Icon(Icons.add_rounded, size: 14, color: AppColors.inkSoft),
                  const SizedBox(width: 4),
                  Text('New', style: AppType.body.copyWith(fontSize: 12)),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('No roads yet.', style: AppType.display.copyWith(fontSize: 16)),
            const SizedBox(height: 6),
            Text(
              'A gate is a goal with an end — a boss at the last step.',
              style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _exploreTab(BuildContext context, Store store, List<Gate> explore) {
    return [
      SizedBox(
        height: 34,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: dungeonCategories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final category = dungeonCategories[index];
            final active = _category == category;
            return GestureDetector(
              onTap: () => setState(() => _category = category),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? AppColors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: active ? AppColors.accent : AppColors.line),
                ),
                child: Text(
                  category,
                  style: AppType.body.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AppColors.inkSoft,
                  ),
                ),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 14),
      if (explore.isEmpty)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Text(
            'Every road here is already yours.',
            style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
          ),
        )
      else
        SizedBox(
          height: 412,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: explore.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final gate = explore[index];
              final step = 80 + index * 70;
              return Reveal(
                key: ValueKey('gate-${gate.id}'),
                delay: Duration(milliseconds: step > 520 ? 520 : step),
                child: _DungeonCard(
                  gate: gate,
                  running: false,
                  onTap: () => _openGate(context, store, gate),
                  onLongPress: () => _editDungeon(context, store, gate),
                ),
              );
            },
          ),
        ),
    ];
  }

  // ── the sheet for a road ────────────────────────────────────────────────────

  Future<void> _openGate(BuildContext context, Store store, Gate gate) async {
    final running = store.gatesList.any((item) => item.id == gate.id && item.accepted);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _rankPill(gate.rank),
                const SizedBox(width: 8),
                _daysPill(gate.days),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(sheetContext),
                  child: Icon(Icons.close_rounded, size: 20, color: AppColors.inkSoft),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(gate.title, style: AppType.display.copyWith(fontSize: 24, height: 1.15)),
            const SizedBox(height: 6),
            Text(gate.line, style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft)),
            if (gate.benefits.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'BENEFITS',
                style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.2, color: AppColors.inkFaint),
              ),
              const SizedBox(height: 6),
              ...gate.benefits.map((benefit) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Icon(Icons.check_rounded, size: 13, color: AppColors.accent),
                        const SizedBox(width: 6),
                        Text(benefit, style: AppType.body.copyWith(fontSize: 12.5)),
                      ],
                    ),
                  )),
            ],
            const SizedBox(height: 12),
            Text(
              'QUESTS · ${gate.tasks.length}',
              style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.2, color: AppColors.inkFaint),
            ),
            const SizedBox(height: 6),
            ...gate.tasks.map((task) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 5, color: AppColors.accent),
                      const SizedBox(width: 8),
                      Expanded(child: Text(task, style: AppType.body.copyWith(fontSize: 12.5))),
                    ],
                  ),
                )),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  '+${gate.xp} xp',
                  style: AppType.display.copyWith(fontSize: 14, color: AppColors.warn),
                ),
                const Spacer(),
                if (running)
                  Text(
                    '${gate.done}/${gate.days} days',
                    style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkSoft),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (running && gate.bossOpen)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.accent),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          transitionDuration: pageDuration,
                          pageBuilder: (_, animation, __) => FadeTransition(
                            opacity: animation,
                            child: BossScreen(gate: gate),
                          ),
                        ),
                      );
                    },
                    child: Text(
                      'The boss is awake · fight',
                      style: AppType.body.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () async {
                  if (!running) await store.acceptDungeon(gate);
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                },
                child: Text(
                  running ? 'Its quests are on the home page' : 'Accept this road',
                  style: AppType.body.copyWith(
                    fontSize: 13.5,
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
  }

  // ── creating a road ─────────────────────────────────────────────────────────

  Future<void> _createDungeon(BuildContext context, Store store) async {
    final title = TextEditingController();
    final line = TextEditingController();
    final benefit = TextEditingController();
    final quest = TextEditingController();

    final benefits = <String>[];
    final quests = <String>[];
    var category = 'Mind';
    var days = 21;
    var weight = 'E';
    String? image;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).viewInsets.bottom + 18),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Create dungeon', style: AppType.display.copyWith(fontSize: 26)),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(Icons.close_rounded, size: 20, color: AppColors.inkSoft),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Name the thing, give it a length, and it becomes a road you can walk.',
                  style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () async {
                    final picked = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                      maxWidth: 1200,
                      imageQuality: 72,
                    );
                    if (picked == null) return;
                    setSheet(() => image = picked.path);
                  },
                  child: Container(
                    height: 96,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.panel2,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: image == null ? AppColors.line : AppColors.accent),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: image == null
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image_outlined, size: 17, color: AppColors.accent),
                              const SizedBox(width: 8),
                              Text(
                                'Add a background picture',
                                style: AppType.body.copyWith(fontSize: 12.5),
                              ),
                            ],
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(File(image!), fit: BoxFit.cover, errorBuilder: (context, error, stack) => Container(color: AppColors.panel3)),
                              Positioned(
                                right: 8,
                                top: 8,
                                child: GestureDetector(
                                  onTap: () => setSheet(() => image = null),
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.close_rounded, size: 13, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.panel2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'REWARD',
                        style: AppType.small.copyWith(
                          fontSize: 9.5,
                          letterSpacing: 1.2,
                          color: AppColors.inkFaint,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '⭐ +${_xpFor(weight, days)} xp',
                        style: AppType.display.copyWith(fontSize: 14, color: AppColors.warn),
                      ),
                      const SizedBox(width: 10),
                      _rankPill(weight),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _label('DUNGEON NAME'),
                TextField(
                  controller: title,
                  style: AppType.body.copyWith(fontSize: 14),
                  decoration: _field('e.g. No sugar for 21 days'),
                ),
                const SizedBox(height: 14),
                _label('DESCRIPTION'),
                TextField(
                  controller: line,
                  maxLines: 2,
                  style: AppType.body.copyWith(fontSize: 13.5),
                  decoration: _field('What will you accomplish?'),
                ),
                const SizedBox(height: 14),
                _label('CATEGORY'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: dungeonCategories.where((item) => item != 'All').map((item) {
                    final active = category == item;
                    return GestureDetector(
                      onTap: () => setSheet(() => category = item),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                const SizedBox(height: 16),
                _label('LENGTH'),
                Row(
                  children: [7, 21, 30, 90].map((value) {
                    final active = days == value;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setSheet(() => days = value),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active ? AppColors.accent.withValues(alpha: 0.10) : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: active ? AppColors.accent : AppColors.line),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '$value',
                                  style: AppType.display.copyWith(
                                    fontSize: 16,
                                    color: active ? AppColors.accent : AppColors.ink,
                                  ),
                                ),
                                Text(
                                  'DAYS',
                                  style: AppType.small.copyWith(fontSize: 8.5, color: AppColors.inkFaint),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                _label('WEIGHT'),
                Row(
                  children: _allowedRanks(store).map((value) {
                    final active = weight == value;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setSheet(() => weight = value),
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active ? AppColors.accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: active ? AppColors.accent : AppColors.line),
                          ),
                          child: Text(
                            value,
                            style: AppType.display.copyWith(
                              fontSize: 13,
                              color: active ? Colors.white : AppColors.inkSoft,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                _label('BENEFITS'),
                TextField(
                  controller: benefit,
                  style: AppType.body.copyWith(fontSize: 13.5),
                  decoration: _field('e.g. Improved focus'),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    final text = benefit.text.trim();
                    if (text.isEmpty) return;
                    setSheet(() {
                      benefits.add(text);
                      benefit.clear();
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, size: 14, color: AppColors.inkSoft),
                        const SizedBox(width: 4),
                        Text('Add benefit', style: AppType.body.copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                if (benefits.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...benefits.asMap().entries.map((entry) => Row(
                        children: [
                          Expanded(child: Text(entry.value, style: AppType.body.copyWith(fontSize: 12))),
                          GestureDetector(
                            onTap: () => setSheet(() => benefits.removeAt(entry.key)),
                            child: Icon(Icons.close_rounded, size: 14, color: AppColors.inkFaint),
                          ),
                        ],
                      )),
                ],
                const SizedBox(height: 16),
                _label('QUESTS'),
                Text(
                  'Up to five. They arrive on the home page.',
                  style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.inkSoft),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: quest,
                        style: AppType.body.copyWith(fontSize: 13.5),
                        decoration: _field('One line'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        final text = quest.text.trim();
                        if (text.isEmpty || quests.length >= 5) return;
                        setSheet(() {
                          quests.add(text);
                          quest.clear();
                        });
                      },
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.accent),
                        ),
                        child: Icon(Icons.add_rounded, size: 18, color: AppColors.accent),
                      ),
                    ),
                  ],
                ),
                if (quests.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...quests.asMap().entries.map((entry) => Row(
                        children: [
                          Expanded(child: Text(entry.value, style: AppType.body.copyWith(fontSize: 12))),
                          GestureDetector(
                            onTap: () => setSheet(() => quests.removeAt(entry.key)),
                            child: Icon(Icons.close_rounded, size: 14, color: AppColors.inkFaint),
                          ),
                        ],
                      )),
                ],
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () async {
                    final picked = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                      maxWidth: 1000,
                      imageQuality: 70,
                    );
                    if (picked != null) setSheet(() => image = picked.path);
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
                        Icon(Icons.image_outlined, size: 15, color: AppColors.inkSoft),
                        const SizedBox(width: 6),
                        Text('Background picture', style: AppType.body.copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                if (image != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: 70,
                      width: double.infinity,
                      child: Image.file(File(image!), fit: BoxFit.cover, errorBuilder: (context, error, stack) => Container(color: AppColors.panel3)),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(
                      'Forge it',
                      style: AppType.body.copyWith(
                        fontSize: 14,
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
      ),
    );

    if (saved != true) return;

    // a dungeon without a name or without a single task is a dead road:
    // it would show 0/0 and never put anything on Today
    if (title.text.trim().isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Give the dungeon a name first.',
              style: AppType.body.copyWith(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: AppColors.ink,
          ),
        );
      }
      return;
    }
    if (quests.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Add at least one task, or the road has nothing to walk.',
              style: AppType.body.copyWith(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: AppColors.ink,
          ),
        );
      }
      return;
    }

    final length = days < 1 ? 21 : days;

    final gateId = await store.addGate(
      title.text.trim(),
      length,
      line: line.text.trim().isEmpty ? 'A road of my own' : line.text.trim(),
      rank: weight,
      image: image,
      tasks: quests,
      xp: _xpFor(weight, length),
    );
    for (final task in quests) {
      await store.addQuest(task, weight, 1, gateId: gateId);
    }
  }

  static const _rankOrder = ['E', 'D', 'C', 'B', 'A', 'S'];

  static String _rankOf(int level) {
    if (level >= 55) return 'S';
    if (level >= 40) return 'A';
    if (level >= 28) return 'B';
    if (level >= 18) return 'C';
    if (level >= 8) return 'D';
    return 'E';
  }

  /// A road may be forged two weights above your own and no higher, so an E
  /// rank walks E, D and C, and a D rank walks E up to B.
  static List<String> _allowedRanks(Store store) {
    final mine = _rankOrder.indexOf(_rankOf(store.level));
    final top = (mine + 2).clamp(0, _rankOrder.length - 1);
    return _rankOrder.sublist(0, top + 1);
  }

  static int _xpFor(String weight, int days) {
    final perDay = switch (weight) {
      'S' => 450,
      'A' => 350,
      'B' => 300,
      'C' => 250,
      'D' => 200,
      _ => 150,
    };
    return perDay * days;
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.3, color: AppColors.inkFaint),
        ),
      );

  InputDecoration _field(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkFaint),
        filled: true,
        fillColor: AppColors.panel2,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.line),
        ),
      );

  Widget _rankPill(String rank) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: AppColors.lineStrong),
      ),
      child: Text(
        '$rank-RANK',
        style: AppType.small.copyWith(
          fontSize: 9,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w700,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }

  Widget _daysPill(int days) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today_rounded, size: 10, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            '$days DAYS',
            style: AppType.small.copyWith(
              fontSize: 9,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// The card the reference uses: picture on top, cream panel underneath.
class _DungeonCard extends StatelessWidget {
  const _DungeonCard({required this.gate, required this.running, required this.onTap, this.onLongPress});

  final Gate gate;
  final bool running;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: 264,
        decoration: BoxDecoration(
          color: AppColors.panel2,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 232,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (gate.image != null)
                    gate.image!.startsWith('assets/')
                        ? Image.asset(gate.image!, fit: BoxFit.cover)
                        : Image.file(File(gate.image!), fit: BoxFit.cover, errorBuilder: (context, error, stack) => Container(color: AppColors.panel3))
                  else
                    Container(color: AppColors.panel3),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.32),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        '${gate.rank}-RANK',
                        style: AppType.small.copyWith(
                          fontSize: 9,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.32),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 10, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            '${gate.days} DAYS',
                            style: AppType.small.copyWith(
                              fontSize: 9,
                              letterSpacing: 0.6,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gate.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.display.copyWith(fontSize: 16, height: 1.2),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      gate.line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body.copyWith(fontSize: 11.5, height: 1.45, color: AppColors.inkSoft),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          '⭐ +${gate.xp} xp',
                          style: AppType.display.copyWith(fontSize: 12.5, color: AppColors.warn),
                        ),
                        const Spacer(),
                        if (gate.tasks.isNotEmpty) ...[
                          Icon(Icons.route_rounded, size: 11, color: AppColors.accent),
                          const SizedBox(width: 3),
                          Text(
                            '${gate.tasks.length} quests',
                            style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkSoft),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.arrow_forward_rounded, size: 17, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Editing a road: name, line, length, picture. Everything else is kept.
Future<void> _editDungeon(BuildContext context, Store store, Gate gate) async {
  final title = TextEditingController(text: gate.title);
  final line = TextEditingController(text: gate.line);
  var days = gate.days;
  String? image = gate.image;

  InputDecoration field(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: AppType.body.copyWith(fontSize: 13, color: AppColors.inkFaint),
        filled: true,
        fillColor: AppColors.panel2,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.line),
        ),
      );

  Widget step(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: AppColors.line),
          ),
          child: Icon(icon, size: 14, color: AppColors.inkSoft),
        ),
      );

  final saved = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: AppColors.canvas,
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setSheet) => Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).viewInsets.bottom + 18),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Edit dungeon', style: AppType.display.copyWith(fontSize: 24)),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close_rounded, size: 20, color: AppColors.inkSoft),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(controller: title, style: AppType.body.copyWith(fontSize: 14), decoration: field('Name')),
              const SizedBox(height: 10),
              TextField(controller: line, style: AppType.body.copyWith(fontSize: 13), decoration: field('One line')),
              const SizedBox(height: 14),
              Text(
                'LENGTH · $days DAYS',
                style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.2, color: AppColors.inkFaint),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  step(Icons.remove_rounded, () => setSheet(() => days = (days - 7).clamp(7, 90))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text('$days', style: AppType.display.copyWith(fontSize: 18)),
                  ),
                  step(Icons.add_rounded, () => setSheet(() => days = (days + 7).clamp(7, 90))),
                ],
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () async {
                  if (image != null) {
                    setSheet(() => image = null);
                    return;
                  }
                  final picked = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 1200,
                    imageQuality: 72,
                  );
                  if (picked == null) return;
                  setSheet(() => image = picked.path);
                },
                child: Container(
                  height: 84,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.panel2,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: image == null ? AppColors.line : AppColors.accent),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: image == null
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_outlined, size: 16, color: AppColors.accent),
                            const SizedBox(width: 8),
                            Text('Add a picture', style: AppType.body.copyWith(fontSize: 12.5)),
                          ],
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(File(image!), fit: BoxFit.cover, errorBuilder: (context, error, stack) => Container(color: AppColors.panel3)),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.close_rounded, size: 12, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    'Save changes',
                    style: AppType.body.copyWith(
                      fontSize: 13.5,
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
    ),
  );

  if (saved != true) return;
  await store.updateGate(
    gate.id,
    title: title.text,
    line: line.text,
    days: days,
    image: image,
    clearImage: image == null,
  );
}
