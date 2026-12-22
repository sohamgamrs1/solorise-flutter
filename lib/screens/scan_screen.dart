import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/ai.dart';
import '../data/food_data.dart';
import '../data/kitchen_store.dart';
import '../data/settings_store.dart';
import '../models/food.dart';
import '../theme/app_theme.dart';
import '../widgets/section_label.dart';

/// The plate: a picture, then the closest food in the list.
///
/// Ten a day on Pro, three on Free.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  File? _photo;
  List<({String name, int kcal, double protein, double carbs, double fat})>? _guess;
  bool _busy = false;
  String? _note;

  static const _freeScans = 3;
  static const _proScans = 10;

  Future<void> _pick() async {
    final settings = SettingsScope.of(context);
    final limit = settings.pro ? _proScans : _freeScans;

    setState(() {
      _busy = true;
      _note = null;
    });

    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 900,
        imageQuality: 70,
      );
      if (picked == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      final file = File(picked.path);
      if (mounted) setState(() => _photo = file);

      if (!Ai.enabled) {
        if (mounted) {
          setState(() {
            _busy = false;
            _note = 'No model is connected. Pick the food from the list below — $limit scans a day on this plan.';
          });
        }
        return;
      }

      final items = await Ai.scan(file);
      if (!mounted) return;
      setState(() {
        _guess = items;
        _busy = false;
        _note = items == null || items.isEmpty
            ? 'The model could not read the plate. Pick it from the list.'
            : 'Tap a match to log it.';
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _note = 'The camera is not available: $error';
        });
      }
    } finally {
      // whatever happened, the buttons come back
      if (mounted && _busy) setState(() => _busy = false);
    }
  }

  String _group = 'All';
  String _query = '';
  int _limit = 12;

  /// A new room always starts small: twelve, then twenty four, then the rest.
  void _pickGroup(String group) {
    setState(() {
      _group = group;
      _limit = 12;
    });
  }

  @override
  Widget build(BuildContext context) {
    final kitchen = KitchenScope.of(context);
    final matching = foods
        .where((food) => _group == 'All' ? true : food.group == _group)
        .where((food) => _query.isEmpty ? true : food.name.toLowerCase().contains(_query.toLowerCase()))
        .toList(growable: false);
    // a search stays flat at twenty four; a section grows twelve, twenty four, all
    final ceiling = _query.isEmpty ? _limit : 24;
    final shown = matching.length > ceiling ? matching.sublist(0, ceiling) : matching;
    final remaining = matching.length - shown.length;
    final groups = <String>['All', ...foodGroups];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Scan', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          const SectionLabel('What you ate today'),
          const SizedBox(height: 8),
          if (kitchen.today.isEmpty)
            Text(
              'Nothing logged yet. Scan a plate or pick from the library below.',
              style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
            )
          else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.panel2,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: kitchen.today.map((meal) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(Icons.restaurant_rounded, size: 13, color: AppColors.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            meal.name,
                            style: AppType.body.copyWith(fontSize: 12.5),
                          ),
                        ),
                        Text(
                          '${meal.kcal} kcal',
                          style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${kitchen.today.fold<int>(0, (sum, meal) => sum + meal.kcal)} kcal today',
              style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
            ),
          ],
          const SizedBox(height: 18),
          const SectionLabel('What you ate today'),
          const SizedBox(height: 8),
          if (kitchen.today.isEmpty)
            Text(
              'Nothing logged yet. Scan a plate or pick from the library below.',
              style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
            )
          else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.panel2,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: kitchen.today.map((meal) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(Icons.restaurant_rounded, size: 13, color: AppColors.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(meal.name, style: AppType.body.copyWith(fontSize: 12.5)),
                        ),
                        Text(
                          '${meal.kcal} kcal',
                          style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkSoft),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${kitchen.today.fold<int>(0, (sum, meal) => sum + meal.kcal)} kcal today',
              style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
            ),
          ],
          const SizedBox(height: 18),

          const SectionLabel('The plate'),
          const SizedBox(height: 8),
          Text('A photo,\nthen the food.', style: AppType.display.copyWith(fontSize: 30, height: 1.08)),
          const SizedBox(height: 16),
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: AppColors.panel2,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: _photo != null
                ? Image.file(
                    _photo!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      color: AppColors.panel3,
                      alignment: Alignment.center,
                      child: Icon(Icons.broken_image_outlined, size: 26, color: AppColors.inkFaint),
                    ),
                  )
                : Center(
                    child: Icon(Icons.qr_code_scanner_rounded, size: 40, color: AppColors.inkFaint),
                  ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              onPressed: _busy ? null : _pick,
              child: Text(
                _busy ? 'Looking…' : (_photo == null ? 'Take a picture' : 'Again'),
                style: AppType.body.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          if (_note != null) ...[
            const SizedBox(height: 10),
            Text(_note!, style: AppType.small.copyWith(fontSize: 11.5, color: AppColors.inkSoft)),
          ],
          if (_guess != null && _guess!.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('MATCHES', style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 2, color: AppColors.inkFaint)),
            const SizedBox(height: 8),
            ..._guess!.map((item) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: AppType.body.copyWith(fontSize: 13)),
                            Text(
                              '${item.kcal} kcal · P${item.protein.toStringAsFixed(0)}',
                              style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => kitchen.add(
                          Food(
                            name: item.name,
                            serving: '1 serving',
                            kcal: item.kcal,
                            protein: item.protein,
                            carbs: item.carbs,
                            fat: item.fat,
                            group: 'Scanned',
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.accent),
                          ),
                          child: Text(
                            'Log',
                            style: AppType.body.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
          const SizedBox(height: 22),
          const SectionLabel('Food library'),
          const SizedBox(height: 10),
          TextField(
            onChanged: (value) => setState(() {
              _query = value;
              _limit = 12;
            }),
            style: AppType.body.copyWith(fontSize: 13.5),
            decoration: InputDecoration(
              hintText: 'Roti, dal, paneer, chai…',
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
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: groups.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final group = groups[index];
                final active = _group == group;
                return GestureDetector(
                  onTap: () => _pickGroup(group),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: active ? AppColors.accent.withValues(alpha: 0.12) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: active ? AppColors.accent : AppColors.line),
                    ),
                    child: Text(
                      group,
                      style: AppType.body.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: active ? AppColors.accent : AppColors.inkSoft,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          ...shown.map((food) => _FoodRow(
                key: ValueKey(food.name),
                food: food,
                onAdd: (portions) => kitchen.add(food, portions: portions),
              )),
          if (remaining > 0 && _query.isEmpty)
            GestureDetector(
              onTap: () => setState(() {
                _limit = _limit <= 12 ? 24 : matching.length;
              }),
              child: Container(
                height: 46,
                margin: const EdgeInsets.only(top: 2),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _limit <= 12 ? Icons.expand_more_rounded : Icons.unfold_more_rounded,
                      size: 17,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _limit <= 12 ? 'Show more' : 'Show even more',
                      style: AppType.body.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$remaining left',
                      style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}


class _FoodRow extends StatelessWidget {
  const _FoodRow({super.key, required this.food, required this.onAdd});

  final Food food;
  final ValueChanged<int> onAdd;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.panel2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name, style: AppType.body.copyWith(fontSize: 12.5)),
                  Text(
                    '${food.serving} · ${food.kcal} kcal',
                    style: AppType.small.copyWith(fontSize: 9.5, color: AppColors.inkFaint),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => onAdd(1),
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.accent),
                ),
                child: Icon(Icons.add_rounded, size: 16, color: AppColors.accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
