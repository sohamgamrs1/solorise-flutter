import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/store.dart';
import '../data/workout_store.dart';
import '../theme/app_theme.dart';
import '../widgets/share_card.dart';

/// The cards: one at a time, drifting on their own, saved straight from the
/// widget tree — no screenshot library, no waiting on a picture.
class ShareScreen extends StatefulWidget {
  const ShareScreen({super.key});

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  final _boundary = GlobalKey();
  final _scroll = ScrollController();

  ShareVariant _variant = ShareVariant.medal;
  bool _busy = false;
  String? _note;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  ShareData _data(Store store) {
    final workout = WorkoutScope.of(context);
    return ShareData(
      name: store.name.isEmpty ? 'Apex' : store.name,
      level: store.level,
      rank: _rankLetter(store.level),
      quests: store.questsTotal,
      streak: store.streak,
      longest: store.longest,
      days: store.days,
      gates: store.gates,
      workouts: workout.totalDone,
    );
  }

  Future<void> _save({required bool share}) async {
    setState(() {
      _busy = true;
      _note = null;
    });
    try {
      final boundary = _boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('no card');
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('no bytes');

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/solorise-${_variant.name}.png');
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);

      if (share) {
        await SharePlus.instance.share(
          ShareParams(files: [XFile(file.path)], text: 'Solorise'),
        );
        if (mounted) setState(() => _note = 'Shared');
      } else {
        if (mounted) setState(() => _note = 'Saved to ${file.path.split('/').last}');
      }
    } catch (error) {
      if (mounted) setState(() => _note = 'Could not save: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final data = _data(store);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Share', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text('THE CARDS', style: AppType.small.copyWith(fontSize: 10, letterSpacing: 2, color: AppColors.inkFaint)),
          const SizedBox(height: 8),
          Text('Six ways\nto say it.', style: AppType.display.copyWith(fontSize: 30, height: 1.08)),
          const SizedBox(height: 16),

          // the rail
          SizedBox(
            height: 42,
            child: ListView.separated(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              itemCount: ShareVariant.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final variant = ShareVariant.values[index];
                final active = variant == _variant;
                return GestureDetector(
                  onTap: () => setState(() => _variant = variant),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: active ? AppColors.accent.withValues(alpha: 0.12) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: active ? AppColors.accent : AppColors.line),
                    ),
                    child: Text(
                      variant.label.toUpperCase(),
                      style: AppType.body.copyWith(
                        fontSize: 10.5,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w600,
                        color: active ? AppColors.accent : AppColors.inkSoft,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // the card itself
          Center(
            child: SizedBox(
              width: 320,
              child: RepaintBoundary(
                key: _boundary,
                child: ShareCard(variant: _variant, data: data),
              ),
            ),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    onPressed: _busy ? null : () => _save(share: false),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.download_rounded, size: 16, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          _busy ? 'Working' : 'Save',
                          style: AppType.body.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.accent),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    onPressed: _busy ? null : () => _save(share: true),
                    child: Text(
                      'Share',
                      style: AppType.body.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_note != null) ...[
            const SizedBox(height: 12),
            Text(
              _note!,
              textAlign: TextAlign.center,
              style: AppType.small.copyWith(fontSize: 11.5, color: AppColors.inkSoft),
            ),
          ],
        ],
      ),
    );
  }

  static String _rankLetter(int level) {
    if (level >= 55) return 'S';
    if (level >= 40) return 'A';
    if (level >= 28) return 'B';
    if (level >= 18) return 'C';
    if (level >= 8) return 'D';
    return 'E';
  }
}
