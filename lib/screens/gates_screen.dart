import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/store.dart';
import '../models/gate.dart';
import '../theme/app_theme.dart';
import '../widgets/section_label.dart';

/// The roads: each one a run of days, with its own picture and its own quests.
class GatesScreen extends StatefulWidget {
  const GatesScreen({super.key});

  @override
  State<GatesScreen> createState() => _GatesScreenState();
}

class _GatesScreenState extends State<GatesScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
        children: [
          const SectionLabel('Gates'),
          const SizedBox(height: 10),
          Text(
            _tab == 0 ? 'A road of days,\nthen a boss.' : 'Dungeons\nworth taking.',
            style: AppType.display.copyWith(fontSize: 32, height: 1.08),
          ),
          const SizedBox(height: 10),
          Text(
            _tab == 0
                ? 'Every gate is a run of days you keep, and the quests that carry it.'
                : 'Ready-made roads. Take one up and its quests join Today.',
            style: AppType.body.copyWith(fontSize: 13.5, height: 1.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _pill('My gates', _tab == 0, () => setState(() => _tab = 0)),
              const SizedBox(width: 8),
              _pill('Explore', _tab == 1, () => setState(() => _tab = 1)),
            ],
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => _forge(context, store),
            child: Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    'Forge a gate',
                    style: AppType.body.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (_tab == 0 && store.gatesList.isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No gates yet', style: AppType.title.copyWith(fontSize: 15)),
                  const SizedBox(height: 6),
                  Text(
                    'Open Explore and take up a dungeon, or forge one of your own.',
                    style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
          if (_tab == 0)
          ...store.gatesList.map((gate) => _GateCard(
                key: ValueKey(gate.id),
                gate: gate,
                onTick: () => store.tickGate(gate.id),
                onRemove: () => store.removeGate(gate.id),
                onAddQuests: () => _pushQuests(store, gate),
                onOpen: () => _openGate(context, store, gate),
              )),
          if (_tab == 1)
            ...starterGates
                .where((gate) => !store.gatesList.any((mine) => mine.id == gate.id))
                .map((gate) => _GateCard(
                      key: ValueKey(gate.id),
                      gate: gate,
                      onTick: () => store.addGate(
                        gate.title,
                        gate.days,
                        line: gate.line,
                        rank: gate.rank,
                        image: gate.image,
                        tasks: gate.tasks,
                      ),
                      onRemove: () {},
                      onAddQuests: () {},
                      onOpen: () => _openGate(context, store, gate),
                    )),
        ],
      ),
    );
  }

  Future<void> _pushQuests(Store store, Gate gate) async {
    if (gate.tasks.isEmpty) return;
    for (final task in gate.tasks) {
      await store.addQuest(task, gate.rank, 1);
    }
    if (store.quests.isEmpty) return;
  }

  Future<void> _openGate(BuildContext context, Store store, Gate gate) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(gate.title, style: AppType.display.copyWith(fontSize: 24)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    gate.rank,
                    style: AppType.display.copyWith(fontSize: 12, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(gate.line, style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft)),
            const SizedBox(height: 12),
            Text(
              '${gate.done} of ${gate.days} days · ${gate.tasks.length} quests',
              style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkFaint),
            ),
            const SizedBox(height: 14),
            ...gate.tasks.map((task) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 6, color: AppColors.accent),
                      const SizedBox(width: 8),
                      Expanded(child: Text(task, style: AppType.body.copyWith(fontSize: 13))),
                    ],
                  ),
                )),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () async {
                  await _pushQuests(store, gate);
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                },
                child: Text(
                  gate.tasks.isEmpty ? 'No quests on this gate' : 'Add its quests to Today',
                  style: AppType.body.copyWith(fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _forge(BuildContext context, Store store) async {
    final title = TextEditingController();
    final line = TextEditingController();
    final task = TextEditingController();
    final tasks = <String>[];
    var days = 21;
    var rank = 'D';
    String? image;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Forge a gate', style: AppType.display.copyWith(fontSize: 24)),
                const SizedBox(height: 12),
                TextField(
                  controller: title,
                  autofocus: true,
                  style: AppType.body.copyWith(fontSize: 15),
                  decoration: _field('Name — e.g. No sugar'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: line,
                  style: AppType.body.copyWith(fontSize: 13.5),
                  maxLines: 2,
                  decoration: _field('What is this road about?'),
                ),
                const SizedBox(height: 14),
                Text('Days', style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint)),
                const SizedBox(height: 8),
                Row(
                  children: [7, 14, 21, 30].map((value) {
                    final active = days == value;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setSheet(() => days = value),
                        child: _chip('$value', active),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Text('Rank', style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint)),
                const SizedBox(height: 8),
                Row(
                  children: ['E', 'D', 'C', 'B', 'A'].map((value) {
                    final active = rank == value;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setSheet(() => rank = value),
                        child: _chip(value, active),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 900,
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
                          children: [
                            Icon(Icons.image_outlined, size: 15, color: AppColors.inkSoft),
                            const SizedBox(width: 6),
                            Text('Background', style: AppType.body.copyWith(fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (image != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: Image.file(File(image!), fit: BoxFit.cover),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Quests for this gate', style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: task,
                        style: AppType.body.copyWith(fontSize: 13.5),
                        decoration: _field('One line — e.g. No sugar in tea'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        final text = task.text.trim();
                        if (text.isEmpty) return;
                        setSheet(() {
                          tasks.add(text);
                          task.clear();
                        });
                      },
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.accent),
                        ),
                        child: Icon(Icons.add_rounded, size: 18, color: AppColors.accent),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...tasks.asMap().entries.map((entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(entry.value, style: AppType.body.copyWith(fontSize: 12.5)),
                          ),
                          GestureDetector(
                            onTap: () => setSheet(() => tasks.removeAt(entry.key)),
                            child: Icon(Icons.close_rounded, size: 15, color: AppColors.inkFaint),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 16),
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
                      'Forge and add its quests',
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

    if (saved == true && title.text.trim().isNotEmpty) {
      await store.addGate(
        title.text.trim(),
        days,
        line: line.text.trim(),
        rank: rank,
        image: image,
        tasks: tasks,
      );
    }
  }

  Widget _pill(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.accent.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? AppColors.accent : AppColors.line),
        ),
        child: Text(
          label,
          style: AppType.body.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: active ? AppColors.accent : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }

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

  Widget _chip(String label, bool active) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.accent.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? AppColors.accent : AppColors.line),
        ),
        child: Text(
          label,
          style: AppType.body.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: active ? AppColors.accent : AppColors.inkSoft,
          ),
        ),
      );
}

class _GateCard extends StatelessWidget {
  const _GateCard({
    super.key,
    required this.gate,
    required this.onTick,
    required this.onRemove,
    required this.onAddQuests,
    required this.onOpen,
  });

  final Gate gate;
  final VoidCallback onTick;
  final VoidCallback onRemove;
  final VoidCallback onAddQuests;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final closed = gate.closed;
    final ready = gate.bossOpen;

    return RepaintBoundary(
      child: GestureDetector(
        onTap: onOpen,
        child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: ready ? AppColors.accent : AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (gate.image != null)
              SizedBox(
                height: 110,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    gate.image!.startsWith('assets/')
                        ? Image.asset(gate.image!, fit: BoxFit.cover)
                        : Image.file(File(gate.image!), fit: BoxFit.cover),
                    Container(color: Colors.black.withValues(alpha: 0.22)),
                    Positioned(
                      left: 14,
                      bottom: 10,
                      child: Text(
                        gate.title,
                        style: AppType.display.copyWith(fontSize: 20, color: Colors.white),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          gate.rank,
                          style: AppType.display.copyWith(fontSize: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (gate.image == null)
                    Text(gate.title, style: AppType.title.copyWith(fontSize: 16)),
                  if (gate.line.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      gate.line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.inkSoft),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: gate.progress),
                            duration: const Duration(milliseconds: 420),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) => LinearProgressIndicator(
                              value: value,
                              minHeight: 6,
                              backgroundColor: AppColors.panel3,
                              valueColor: AlwaysStoppedAnimation(
                                closed ? AppColors.ok : AppColors.accent,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${gate.done}/${gate.days}',
                        style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkSoft),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (gate.tasks.isNotEmpty)
                        GestureDetector(
                          onTap: onAddQuests,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Text(
                              'Add ${gate.tasks.length} quests',
                              style: AppType.body.copyWith(fontSize: 11, color: AppColors.inkSoft),
                            ),
                          ),
                        ),
                      const Spacer(),
                      if (!closed)
                        GestureDetector(
                          onTap: onTick,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: ready ? AppColors.accent : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: ready ? AppColors.accent : AppColors.lineStrong),
                            ),
                            child: Icon(
                              ready ? Icons.local_fire_department_rounded : Icons.check_rounded,
                              size: 16,
                              color: ready ? Colors.white : AppColors.inkSoft,
                            ),
                          ),
                        ),
                      GestureDetector(
                        onTap: onRemove,
                        child: Padding(
                          padding: EdgeInsets.only(left: 10),
                          child: Icon(Icons.delete_outline_rounded, size: 17, color: AppColors.inkFaint),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
