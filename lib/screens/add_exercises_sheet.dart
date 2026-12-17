import 'package:flutter/material.dart';

import '../data/move_art.dart';
import '../data/workout_data.dart';
import '../theme/app_theme.dart';

/// The library: every movement the plans use, with its picture and its time.
Future<void> showAddExercises(BuildContext context) async {
  final seen = <String>{};
  final library = <({String name, String detail})>[];
  for (final plan in plans) {
    for (final day in plan.days) {
      for (final move in day.moves) {
        if (seen.add(move.name)) {
          library.add((name: move.name, detail: move.reps));
        }
      }
    }
  }
  library.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.canvas,
    isScrollControlled: true,
    builder: (context) => _AddExercises(library: library),
  );
}

class _AddExercises extends StatefulWidget {
  const _AddExercises({required this.library});

  final List<({String name, String detail})> library;

  @override
  State<_AddExercises> createState() => _AddExercisesState();
}

class _AddExercisesState extends State<_AddExercises> {
  String _query = '';
  final _picked = <String>{};

  @override
  Widget build(BuildContext context) {
    final shown = widget.library
        .where((item) => _query.isEmpty || item.name.toLowerCase().contains(_query.toLowerCase()))
        .toList(growable: false);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.86,
      maxChildSize: 0.94,
      builder: (context, controller) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Add exercises', style: AppType.display.copyWith(fontSize: 20)),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close_rounded, size: 20, color: AppColors.inkSoft),
                ),
              ],
            ),
            const SizedBox(height: 10),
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
            Text(
              '${shown.length} movements · ${_picked.length} picked',
              style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: shown.length,
                itemBuilder: (context, index) {
                  final item = shown[index];
                  final picked = _picked.contains(item.name);
                  return GestureDetector(
                    onTap: () => setState(() {
                      picked ? _picked.remove(item.name) : _picked.add(item.name);
                    }),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: picked ? AppColors.accent : AppColors.line),
                        color: picked ? AppColors.accent.withValues(alpha: 0.08) : Colors.transparent,
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 46,
                              height: 46,
                              child: Image.asset(moveArt(item.name), fit: BoxFit.cover),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name, style: AppType.body.copyWith(fontSize: 13.5)),
                                const SizedBox(height: 2),
                                Text(
                                  item.detail,
                                  style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            picked ? Icons.check_circle_rounded : Icons.circle_outlined,
                            size: 18,
                            color: picked ? AppColors.accent : AppColors.inkFaint,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Close',
                  style: AppType.body.copyWith(fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
