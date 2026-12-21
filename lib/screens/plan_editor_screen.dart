import 'package:flutter/material.dart';

import '../data/store.dart';
import '../data/workout_library.dart';
import '../models/workout.dart';
import '../theme/app_theme.dart';

/// Editing a day: move the pieces, change the clock, swap a movement.
class PlanEditorScreen extends StatefulWidget {
  const PlanEditorScreen({
    super.key,
    required this.plan,
    required this.dayIndex,
  });

  final Plan plan;
  final int dayIndex;

  @override
  State<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _PlanEditorScreenState extends State<PlanEditorScreen> {
  late List<Move> _moves;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _moves = List<Move>.from(widget.plan.days[widget.dayIndex].moves);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // the saved version wins over the built-in one
    final saved = StoreScope.of(context).dayMoves(widget.plan.id, widget.dayIndex);
    if (saved != null && !_dirty) {
      _moves = List<Move>.from(saved);
    }
  }

  int get _minutes {
    final seconds = _moves.fold<int>(0, (sum, move) => sum + move.seconds + move.rest);
    return (seconds / 60).ceil();
  }

  Future<void> _replace(int index) async {
    final picked = await showModalBottomSheet<({String area, String name, String image})>(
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

    if (picked == null || !mounted) return;
    setState(() {
      final old = _moves[index];
      _moves[index] = Move(
        name: picked.name,
        reps: old.reps,
        seconds: old.seconds,
        rest: old.rest,
      );
      _dirty = true;
    });
  }

  void _bump(int index, int delta) {
    setState(() {
      final old = _moves[index];
      final seconds = (old.seconds + delta).clamp(10, 180);
      _moves[index] = Move(
        name: old.name,
        reps: '${seconds} sec',
        seconds: seconds,
        rest: old.rest,
      );
      _dirty = true;
    });
  }

  Future<void> _save() async {
    await StoreScope.of(context).saveDayMoves(widget.plan.id, widget.dayIndex, _moves);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Day ${widget.dayIndex + 1}',
          style: AppType.display.copyWith(fontSize: 20),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await StoreScope.of(context).resetDay(widget.plan.id, widget.dayIndex);
              if (!mounted) return;
              setState(() {
                _moves = List<Move>.from(widget.plan.days[widget.dayIndex].moves);
                _dirty = false;
              });
            },
            child: Text('Reset', style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.accent)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: Row(
              children: [
                Text(
                  '${_moves.length} movements · $_minutes min',
                  style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
                ),
                const Spacer(),
                Text(
                  widget.plan.name,
                  style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _moves.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex -= 1;
                  final item = _moves.removeAt(oldIndex);
                  _moves.insert(newIndex, item);
                  _dirty = true;
                });
              },
              itemBuilder: (context, index) {
                final move = _moves[index];
                return Container(
                  key: ValueKey('${move.name}-$index'),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.panel2,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.drag_indicator_rounded, size: 17, color: AppColors.inkFaint),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(move.name, style: AppType.body.copyWith(fontSize: 13)),
                            Text(
                              '${move.seconds}s work · ${move.rest}s rest',
                              style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
                            ),
                          ],
                        ),
                      ),
                      _step(Icons.remove_rounded, () => _bump(index, -5)),
                      SizedBox(
                        width: 38,
                        child: Text(
                          '${move.seconds}',
                          textAlign: TextAlign.center,
                          style: AppType.small.copyWith(fontSize: 11.5, color: AppColors.ink),
                        ),
                      ),
                      _step(Icons.add_rounded, () => _bump(index, 5)),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: () => _replace(index),
                        icon: Icon(Icons.swap_horiz_rounded, size: 17, color: AppColors.accent),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _save,
                child: Text(
                  'Save this day',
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
    );
  }

  Widget _step(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line),
        ),
        child: Icon(icon, size: 13, color: AppColors.inkSoft),
      ),
    );
  }
}
