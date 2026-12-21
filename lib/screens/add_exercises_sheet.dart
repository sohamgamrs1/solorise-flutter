import 'package:flutter/material.dart';

import '../data/store.dart';
import '../data/workout_library.dart';
import '../theme/app_theme.dart';

/// The library: every movement the app ships with, with its own picture.
Future<void> showAddExercises(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.canvas,
    isScrollControlled: true,
    builder: (context) => const _AddExercises(),
  );
}

class _AddExercises extends StatefulWidget {
  const _AddExercises();

  @override
  State<_AddExercises> createState() => _AddExercisesState();
}

class _AddExercisesState extends State<_AddExercises> {
  String _area = 'All';
  String _query = '';
  final _picked = <String>{};

  Future<void> _create() async {
    final name = TextEditingController();
    String area = 'Chest';
    const areas = ['Chest', 'Abs', 'Arm', 'Butt & Leg', 'Shoulder', 'Cardio', 'Full Body'];

    final made = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          backgroundColor: AppColors.canvas,
          title: Text('Your own exercise', style: AppType.display.copyWith(fontSize: 18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                style: AppType.body.copyWith(fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'Name it',
                  hintStyle: AppType.body.copyWith(fontSize: 13, color: AppColors.inkFaint),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'FOCUS AREA',
                style: AppType.small.copyWith(fontSize: 9, letterSpacing: 1.2, color: AppColors.inkFaint),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: areas.map((option) {
                  final active = area == option;
                  return GestureDetector(
                    onTap: () => setDialog(() => area = option),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: active ? AppColors.accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: active ? AppColors.accent : AppColors.line),
                      ),
                      child: Text(
                        option,
                        style: AppType.body.copyWith(
                          fontSize: 10.5,
                          color: active ? Colors.white : AppColors.inkSoft,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: AppType.body.copyWith(fontSize: 13)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Save', style: AppType.body.copyWith(fontSize: 13, color: AppColors.accent)),
            ),
          ],
        ),
      ),
    );

    if (made != true || name.text.trim().isEmpty || !mounted) return;
    await StoreScope.of(context).addCustomExercise(name.text, area);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final shown = workoutLibrary
        .where((item) => _area == 'All' || item.area == _area)
        .where((item) => _query.isEmpty || item.name.toLowerCase().contains(_query.toLowerCase()))
        .toList(growable: false);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      builder: (context, controller) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Add exercises', style: AppType.display.copyWith(fontSize: 20)),
                const Spacer(),
                GestureDetector(
                  onTap: _create,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.accent),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.add_rounded, size: 13, color: AppColors.accent),
                        const SizedBox(width: 5),
                        Text(
                          'Create',
                          style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.accent),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close_rounded, size: 20, color: AppColors.inkSoft),
                ),
              ],
            ),
            if (store.customExercises.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'YOUR OWN',
                style: AppType.small.copyWith(fontSize: 9, letterSpacing: 1.2, color: AppColors.inkFaint),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: store.customExercises.map((item) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.panel2,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Text(
                      '${item['name']} · ${item['area']}',
                      style: AppType.body.copyWith(fontSize: 10.5),
                    ),
                  );
                }).toList(),
              ),
            ],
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
            const SizedBox(height: 8),
            Text(
              '${shown.length} movements · ${_picked.length} picked',
              style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
            ),
            const SizedBox(height: 4),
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
                      padding: const EdgeInsets.all(8),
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
                              width: 52,
                              height: 52,
                              child: Image.asset(item.image, fit: BoxFit.cover),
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
                                  item.area,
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
                  _picked.isEmpty ? 'Close' : 'Add ${_picked.length}',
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
