import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/ai.dart';
import '../data/kitchen_store.dart';
import '../data/settings_store.dart';
import '../models/food.dart';
import '../theme/app_theme.dart';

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
          _busy = false;
          _note = 'The camera is not available: $error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final kitchen = KitchenScope.of(context);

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
          Text('THE PLATE', style: AppType.small.copyWith(fontSize: 10, letterSpacing: 2, color: AppColors.inkFaint)),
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
                ? Image.file(_photo!, fit: BoxFit.cover)
                : const Center(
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
          const SizedBox(height: 18),
          Text(
            'Without a connected model, use the kitchen list on the Plan tab. '
            'The photo still counts as one scan.',
            style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
          ),
        ],
      ),
    );
  }
}
