import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';

/// Training music: audio files only, and nothing else gets in.
class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  final _player = AudioPlayer();
  String? _playing;
  String? _note;

  /// The only extensions a music picker should ever accept.
  static const allowed = ['mp3', 'm4a', 'aac', 'wav', 'ogg', 'opus', 'flac'];

  static bool _isMusic(String path) {
    final name = path.toLowerCase();
    final dot = name.lastIndexOf('.');
    if (dot == -1) return false;
    return allowed.contains(name.substring(dot + 1));
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final store = StoreScope.of(context);
    try {
      const group = XTypeGroup(label: 'Music', extensions: allowed);
      final picked = await openFile(acceptedTypeGroups: const [group]);
      if (picked == null) return;

      // the picker filters, but a wrong file is still refused here
      if (!_isMusic(picked.path)) {
        if (mounted) setState(() => _note = 'That is not a music file.');
        return;
      }

      // copied into the app folder so it cannot vanish with the cache
      var stored = picked.path;
      try {
        final folder = await getApplicationDocumentsDirectory();
        final name = picked.path.split('/').last;
        final target = File('${folder.path}/music-$name');
        await File(picked.path).copy(target.path);
        stored = target.path;
      } catch (_) {
        // keep the original path rather than losing the track
      }

      await store.addMusicTrack(stored, picked.name);
      if (mounted) setState(() => _note = 'Added: ${picked.name}');
    } catch (error) {
      if (mounted) setState(() => _note = 'Could not add: $error');
    }
  }

  Future<void> _toggle(String path) async {
    try {
      if (_playing == path) {
        await _player.pause();
        if (mounted) setState(() => _playing = null);
        return;
      }
      await _player.stop();
      await _player.setVolume(0.6);
      await _player.setReleaseMode(ReleaseMode.stop);
      // the file may have been copied, so check it is still there
      if (!await File(path).exists()) {
        if (mounted) setState(() => _note = 'That file is gone from this phone.');
        return;
      }
      await _player.setSource(DeviceFileSource(path));
      await _player.resume();
      if (mounted) setState(() => _playing = path);
    } catch (error) {
      if (mounted) setState(() => _note = 'This file will not play: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Workout music', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text('Your own tracks,\non your own session.',
              style: AppType.display.copyWith(fontSize: 26, height: 1.15)),
          const SizedBox(height: 8),
          Text(
            'Audio files only — ${allowed.join(', ')}. Anything else is refused.',
            style: AppType.body.copyWith(fontSize: 12.5, height: 1.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _add,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.library_music_rounded, size: 17, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    'Add music from files',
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
          if (_note != null) ...[
            const SizedBox(height: 10),
            Text(_note!, style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkSoft)),
          ],
          const SizedBox(height: 20),
          if (store.musicTracks.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Text(
                'No tracks yet. Add one and it stays on this phone.',
                style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
              ),
            )
          else
            ...store.musicTracks.map((track) {
              final path = track['path'] ?? '';
              final playing = _playing == path;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.panel2,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: playing ? AppColors.accent : AppColors.line),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _toggle(path),
                      child: Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        track['name'] ?? 'Track',
                        style: AppType.body.copyWith(fontSize: 12.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => store.removeMusicTrack(path),
                      child: Icon(Icons.close_rounded, size: 16, color: AppColors.inkFaint),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
