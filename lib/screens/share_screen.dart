import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';
import '../widgets/share_card.dart';

/// One card. The whole record on it, in the colour you pick.
class ShareScreen extends StatefulWidget {
  const ShareScreen({super.key});

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  final _boundary = GlobalKey();
  int _palette = 0;
  bool _busy = false;
  String? _note;

  RankCardData _data(Store store) {
    return RankCardData(
      name: store.name.isEmpty ? 'Apex' : store.name,
      level: store.level,
      rank: _rankFor(store.level),
      streak: store.streak,
      longest: store.longest,
      quests: store.cleared,
      days: store.dayLog.values.where((kept) => kept).length,
      gates: store.gatesList.length,
    );
  }

  static String _rankFor(int level) {
    if (level >= 30) return 'S';
    if (level >= 22) return 'A';
    if (level >= 16) return 'B';
    if (level >= 11) return 'C';
    if (level >= 6) return 'D';
    return 'E';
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
      final file = File('${dir.path}/solorise-rank-card.png');
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);

      if (share) {
        await Share.shareXFiles([XFile(file.path)], text: 'Solorise');
        if (mounted) setState(() => _note = 'Shared');
      } else {
        try {
          await Gal.putImage(file.path, album: 'Solorise');
          if (mounted) setState(() => _note = 'Saved to your gallery');
        } catch (_) {
          await Share.shareXFiles([XFile(file.path)], text: 'Solorise');
          if (mounted) setState(() => _note = 'Save it from the sheet');
        }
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
    final palette = rankPalettes[_palette];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Share card', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(
            child: SizedBox(
              width: 330,
              child: RepaintBoundary(
                key: _boundary,
                child: ShareCard(data: data, palette: palette),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(rankPalettes.length, (index) {
                final item = rankPalettes[index];
                final active = index == _palette;
                return GestureDetector(
                  onTap: () => setState(() => _palette = index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active ? AppColors.accent : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [item.top, item.bottom]),
                        border: Border.all(color: AppColors.line),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              palette.name,
              style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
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
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.lineStrong),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                    ),
                    onPressed: _busy ? null : () => _save(share: true),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.ios_share_rounded, size: 15, color: AppColors.accent),
                        const SizedBox(width: 8),
                        Text(
                          'Share',
                          style: AppType.body.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_note != null) ...[
            const SizedBox(height: 10),
            Center(
              child: Text(
                _note!,
                style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkSoft),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
