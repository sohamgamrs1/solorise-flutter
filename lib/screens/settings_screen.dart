import 'dart:io';
import 'package:flutter/material.dart';

import '../data/backup.dart';
import '../data/notify.dart';
import 'music_screen.dart';
import '../data/pro_code.dart';
import '../data/settings_store.dart';
import 'package:share_plus/share_plus.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';
import 'pro_sheet.dart';
import 'themes_screen.dart';

/// The switches, the backup, and the door to Pro.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _backupNote;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final settings = SettingsScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Settings', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          _section('You', [
            _row('Name', store.name.isEmpty ? 'Unnamed' : store.name, trailing: Icons.edit_outlined, onTap: () => _rename(store)),
          ]),
          _section('Appearance', [
            _switch(
              'System notifications',
              store.notificationsOn
                  ? 'On · reminders and kept days'
                  : 'Tap to allow notifications',
              store.notificationsOn,
              (value) async {
                if (value) {
                  final granted = await Notify.ask();
                  if (!context.mounted) return;
                  if (!granted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Notifications are blocked in the system settings.',
                          style: AppType.body.copyWith(fontSize: 13, color: Colors.white),
                        ),
                        backgroundColor: AppColors.ink,
                      ),
                    );
                    return;
                  }
                  await store.setNotifications(true);
                  await Notify.dailyReminder();
                } else {
                  await store.setNotifications(false);
                  await Notify.stopReminders();
                }
                if (mounted) setState(() {});
              },
            ),
            _action('Import a backup', 'Paste a sealed Solorise file — anything else is refused', () async {
              final controller = TextEditingController();
              final text = await showDialog<String>(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: AppColors.canvas,
                  title: Text('Import a backup', style: AppType.display.copyWith(fontSize: 17)),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Paste the whole contents of your .solorise file. Files that were not made by Solorise are refused.',
                        style: AppType.body.copyWith(fontSize: 12, height: 1.5, color: AppColors.inkSoft),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: controller,
                        maxLines: 5,
                        style: AppType.body.copyWith(fontSize: 11),
                        decoration: InputDecoration(
                          hintText: 'S1:…',
                          hintStyle: AppType.body.copyWith(fontSize: 11, color: AppColors.inkFaint),
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel', style: AppType.body.copyWith(fontSize: 13)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, controller.text),
                      child: Text(
                        'Restore',
                        style: AppType.body.copyWith(fontSize: 13, color: AppColors.accent),
                      ),
                    ),
                  ],
                ),
              );
              if (text == null || text.trim().isEmpty) return;
              final ok = await store.importJson(text.trim());
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Backup restored.'
                        : 'That is not a Solorise backup. Nothing was changed.',
                    style: AppType.body.copyWith(fontSize: 13, color: Colors.white),
                  ),
                  backgroundColor: AppColors.ink,
                ),
              );
            }),
            _action('Export a backup', 'Sealed file — not readable or editable', () async {
              final file = File('${Directory.systemTemp.path}/solorise-backup.solorise');
              await file.writeAsString(store.exportJson());
              await Share.shareXFiles([XFile(file.path)], subject: 'Solorise backup');
            }),
            _action('Themes', 'Seven rooms. Some open with rank.', () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  transitionDuration: pageDuration,
                  pageBuilder: (_, animation, __) => FadeTransition(
                    opacity: animation,
                    child: const ThemesScreen(),
                  ),
                ),
              );
            }),
          ]),
          _section('Preferences', [
            _switchRow('Quest pictures', 'Show the art behind each quest.', settings.questPictures, (value) => settings.set(questPictures: value)),
            _switchRow('Voice coach', 'Short spoken cues during a workout.', settings.voiceCoach, (value) => settings.set(voiceCoach: value)),
            _switchRow('Daily reminder', 'One notification at 8pm, if the day is open.', settings.reminder, (value) => settings.set(reminder: value)),
          ]),
          _section('About', [
            _action('Solorise 2.0.0', 'Built for one phone, kept on it.', () {}),
            _action('Workout music', '${store.musicTracks.length} tracks added', () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  transitionDuration: pageDuration,
                  pageBuilder: (_, animation, __) => FadeTransition(
                    opacity: animation,
                    child: const MusicScreen(),
                  ),
                ),
              );
            }),
          ]),
          _section('Solorise Pro', [
            _action('Unlock with a code', '₹${ProCode.price}/month · message @${ProCode.handle}', () => showProSheet(context)),
            if (settings.pro)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Pro is on: unlimited quests, cloud backup, 10 scans a day, the coach.',
                    style: AppType.small.copyWith(fontSize: 11, color: AppColors.accent)),
              ),
          ]),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Solorise 1.8 · everything stays on this device',
              style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
            ),
          ),
        ],
      ),
    );
  }

  Widget _switch(String title, String line, bool value, ValueChanged<bool> onChanged) {
    // the same box the other rows use, so the button lines up with them
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppType.body.copyWith(fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(line, style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: value ? AppColors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: value ? AppColors.accent : AppColors.lineStrong),
              ),
              child: Text(
                value ? 'On' : 'Allow',
                style: AppType.small.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: value ? Colors.white : AppColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 2, color: AppColors.inkFaint)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.panel2,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {IconData? trailing, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Text(label, style: AppType.body.copyWith(fontSize: 14)),
            const Spacer(),
            Text(value, style: AppType.small.copyWith(fontSize: 12, color: AppColors.inkSoft)),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              Icon(trailing, size: 16, color: AppColors.inkFaint),
            ],
          ],
        ),
      ),
    );
  }

  Widget _switchRow(String title, String line, bool value, ValueChanged<bool> onChange) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppType.body.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text(line, style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChange,
            activeThumbColor: AppColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _action(String title, String line, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppType.body.copyWith(fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(line, style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.inkFaint),
          ],
        ),
      ),
    );
  }

  Future<void> _rename(Store store) async {
    final controller = TextEditingController(text: store.name);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.canvas,
        title: Text('Your name', style: AppType.display.copyWith(fontSize: 20)),
        content: TextField(controller: controller, style: AppType.body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Save')),
        ],
      ),
    );
    if (value != null) await store.saveName(value);
  }

  Future<void> _restore() async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.canvas,
        title: Text('Paste the code', style: AppType.display.copyWith(fontSize: 20)),
        content: TextField(controller: controller, maxLines: 4, style: AppType.small.copyWith(fontSize: 12)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Restore')),
        ],
      ),
    );
    if (code == null || code.trim().isEmpty) return;
    try {
      final count = await Backup.restoreFromCode(code);
      if (!mounted) return;
      setState(() => _backupNote = '$count records restored. Reopen the app.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _backupNote = 'That code did not work: $error');
    }
  }

}
