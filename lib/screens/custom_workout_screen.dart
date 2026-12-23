import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/store.dart';
import '../data/workout_library.dart';
import '../models/ai_plan.dart';
import '../models/workout.dart';
import '../theme/app_theme.dart';
import 'workout_player_screen.dart';

/// Building your own session: pick from the library, name it, then move the
/// pieces around until the order is right.
class CustomWorkoutScreen extends StatefulWidget {
  const CustomWorkoutScreen({super.key});

  @override
  State<CustomWorkoutScreen> createState() => _CustomWorkoutScreenState();
}

class _CustomWorkoutScreenState extends State<CustomWorkoutScreen> {
  final _name = TextEditingController(text: 'My workout');
  final _picked = <({String area, String name, String image})>[];
  String _area = 'All';
  String _query = '';
  bool _naming = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  List<({String area, String name, String image})> get _shown => workoutLibrary
      .where((item) => _area == 'All' || item.area == _area)
      .where((item) => _query.isEmpty || item.name.toLowerCase().contains(_query.toLowerCase()))
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Custom workout', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: _naming ? _buildOrder() : _buildPick(),
    );
  }

  // ── step one: the library ───────────────────────────────────────────────────

  Widget _buildPick() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pick your movements', style: AppType.display.copyWith(fontSize: 24)),
              const SizedBox(height: 4),
              Text(
                '${_picked.length} chosen. Tap one to add it.',
                style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 12),
              TextField(
                onChanged: (value) => setState(() => _query = value),
                style: AppType.body.copyWith(fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'Search exercises',
                  hintStyle: AppType.body.copyWith(fontSize: 13, color: AppColors.inkFaint),
                  prefixIcon: Icon(Icons.search_rounded, size: 18, color: AppColors.inkFaint),
                  filled: true,
                  fillColor: AppColors.panel2,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.line),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: workoutAreas.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 7),
                  itemBuilder: (context, index) {
                    final area = index == 0 ? 'All' : workoutAreas[index - 1];
                    final active = _area == area;
                    return GestureDetector(
                      onTap: () => setState(() => _area = area),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? AppColors.accent : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: active ? AppColors.accent : AppColors.line),
                        ),
                        child: Text(
                          area,
                          style: AppType.body.copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : AppColors.inkSoft,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            itemCount: _shown.length,
            itemBuilder: (context, index) {
              final item = _shown[index];
              final count = _picked.where((picked) => picked.name == item.name).length;
              return GestureDetector(
                onTap: () => setState(() => _picked.add(item)),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: count > 0 ? AppColors.accent : AppColors.line),
                    color: count > 0 ? AppColors.accent.withValues(alpha: 0.08) : Colors.transparent,
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Image.asset(item.image, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: AppType.body.copyWith(fontSize: 13.5)),
                            Text(
                              item.area,
                              style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
                            ),
                          ],
                        ),
                      ),
                      if (count > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '×$count',
                            style: AppType.small.copyWith(fontSize: 10, color: Colors.white),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Icon(Icons.add_rounded, size: 18, color: AppColors.accent),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _picked.isEmpty ? AppColors.panel3 : AppColors.accent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _picked.isEmpty ? null : () => setState(() => _naming = true),
              child: Text(
                _picked.isEmpty ? 'Pick at least one' : 'Next · name it',
                style: AppType.body.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _picked.isEmpty ? AppColors.inkSoft : Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── step two: the order ─────────────────────────────────────────────────────

  Widget _buildOrder() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Name and order', style: AppType.display.copyWith(fontSize: 24)),
              const SizedBox(height: 10),
              TextField(
                controller: _name,
                style: AppType.body.copyWith(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Training name',
                  filled: true,
                  fillColor: AppColors.panel2,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.line),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Drag to reorder. Tap the swap arrow to replace a movement.',
                style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
              ),
            ],
          ),
        ),
        Expanded(
          child: Builder(
            builder: (context) {
              // three push-ups are one line that says x3, not three lines
              final grouped = _grouped();
              return ReorderableListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                itemCount: grouped.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) newIndex -= 1;
                    final moved = grouped.removeAt(oldIndex);
                    grouped.insert(newIndex, moved);
                    final flat = <({String area, String name, String image})>[];
                    for (final group in grouped) {
                      for (var i = 0; i < group.count; i++) {
                        flat.add((area: group.area, name: group.name, image: group.image));
                      }
                    }
                    _picked
                      ..clear()
                      ..addAll(flat);
                  });
                },
                itemBuilder: (context, index) {
                  final group = grouped[index];
                  return Container(
                    key: ValueKey('${group.name}-${group.image}'),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.drag_indicator_rounded, size: 18, color: AppColors.inkFaint),
                        const SizedBox(width: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Image.asset(group.image, fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(group.name, style: AppType.body.copyWith(fontSize: 13)),
                        ),
                        if (group.count > 1)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'x${group.count}',
                              style: AppType.small.copyWith(fontSize: 10, color: Colors.white),
                            ),
                          ),
                        IconButton(
                          onPressed: () => _replaceFirst(group.name, group.image),
                          icon: Icon(Icons.swap_horiz_rounded, size: 18, color: AppColors.accent),
                        ),
                        IconButton(
                          onPressed: () => setState(() {
                            _picked.removeWhere((item) => item.name == group.name && item.image == group.image);
                          }),
                          icon: Icon(Icons.close_rounded, size: 16, color: AppColors.inkFaint),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.lineStrong),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => setState(() => _naming = false),
                    child: Text('Back', style: AppType.body.copyWith(fontSize: 14)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 52,
                width: 52,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.lineStrong),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: _pickPicture,
                  child: Icon(
                    Icons.image_outlined,
                    size: 19,
                    color: StoreScope.of(context).customPlanImage == null
                        ? AppColors.inkSoft
                        : AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 52,
                width: 52,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.lineStrong),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: _save,
                  child: Icon(Icons.bookmark_add_outlined, size: 19, color: AppColors.accent),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _start,
                    child: Text(
                      'Start training',
                      style: AppType.body.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<({String area, String name, String image, int count})> _grouped() {
    final out = <({String area, String name, String image, int count})>[];
    for (final item in _picked) {
      final at = out.indexWhere((group) => group.name == item.name && group.image == item.image);
      if (at < 0) {
        out.add((area: item.area, name: item.name, image: item.image, count: 1));
      } else {
        final old = out[at];
        out[at] = (area: old.area, name: old.name, image: old.image, count: old.count + 1);
      }
    }
    return out;
  }

  Future<void> _replaceFirst(String name, String image) async {
    final at = _picked.indexWhere((item) => item.name == name && item.image == image);
    if (at >= 0) await _replace(at);
  }

  Future<void> _replace(int index) async {
    final replacement = await showModalBottomSheet<({String area, String name, String image})>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        builder: (context, controller) => ListView.builder(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
          itemCount: workoutLibrary.length,
          itemBuilder: (context, i) {
            final item = workoutLibrary[i];
            return GestureDetector(
              onTap: () => Navigator.pop(context, item),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Image.asset(item.image, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(item.name, style: AppType.body.copyWith(fontSize: 13))),
                    Text(item.area, style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    if (replacement != null && mounted) {
      setState(() => _picked[index] = replacement);
    }
  }

  Future<void> _pickPicture() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 72,
    );
    if (picked == null) return;
    await StoreScope.of(context).saveCustomPlanImage(picked.path);
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    final moves = _picked
        .map((item) => AiMove(name: item.name, sets: 1, reps: '40 sec', seconds: 40, rest: 20))
        .toList(growable: false);
    await StoreScope.of(context).saveCustomPlan(moves);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved to your Workout section.',
          style: AppType.body.copyWith(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: AppColors.ink,
      ),
    );
  }

  void _start() {
    final day = PlanDay(
      title: _name.text.trim().isEmpty ? 'My workout' : _name.text.trim(),
      moves: _picked
          .map((item) => Move(name: item.name, reps: '40 sec', seconds: 40, rest: 20))
          .toList(growable: false),
    );
    final plan = Plan(
      id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
      name: day.title,
      rank: 'E',
      line: 'Built by hand',
      days: [day],
      image: _picked.isEmpty ? null : _picked.first.image,
    );

    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: pageDuration,
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: WorkoutPlayerScreen(plan: plan, dayIndex: 0),
        ),
      ),
    );
  }
}
