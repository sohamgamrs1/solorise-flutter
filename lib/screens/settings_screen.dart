import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backup.dart';
import '../data/pro_code.dart';
import '../data/settings_store.dart';
import '../data/store.dart';
import '../theme/app_theme.dart';

/// The switches, the backup, and the door to Pro.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _code = TextEditingController();
  String? _note;
  String? _backupNote;
  int _triesLeft = ProCode.maxTries;
  Duration _cooldownLeft = Duration.zero;

  @override
  void initState() {
    super.initState();
    _refreshTries();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _refreshTries() async {
    final state = await ProCode.state();
    if (!mounted) return;
    setState(() {
      _triesLeft = state.triesLeft;
      _cooldownLeft = state.cooldownLeft;
    });
  }

  Future<void> _redeem(SettingsStore settings) async {
    final error = await ProCode.redeem(_code.text);
    await _refreshTries();
    if (!mounted) return;
    if (error == null) {
      await settings.set(pro: true);
      setState(() => _note = 'Pro is open. Welcome in.');
      _code.clear();
    } else {
      setState(() => _note = error);
    }
  }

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
          _section('Preferences', [
            _switchRow('Quest pictures', 'Show the art behind each quest.', settings.questPictures, (value) => settings.set(questPictures: value)),
            _switchRow('Voice coach', 'Short spoken cues during a workout.', settings.voiceCoach, (value) => settings.set(voiceCoach: value)),
            _switchRow('Daily reminder', 'One notification at 8pm, if the day is open.', settings.reminder, (value) => settings.set(reminder: value)),
          ]),
          _section('Backup', [
            _action('Back up to Drive', 'A single file, through the share sheet.', () async {
              final name = await Backup.share();
              if (!mounted) return;
              setState(() => _backupNote = 'Sent: $name');
            }),
            _action('Copy a backup code', 'Small enough to paste into a message.', () async {
              final text = await Backup.code();
              if (!mounted) return;
              setState(() => _backupNote = 'Code ready (${text.length} characters). Paste it somewhere safe.');
            }),
            _action('Restore from a code', 'Paste a code you saved earlier.', () => _restore()),
            if (_backupNote != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_backupNote!, style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkSoft)),
              ),
          ]),
          _section('Solorise Pro', [
            _action('Unlock with a code', '₹${ProCode.price}/month · message @${ProCode.handle}', () => _openPro()),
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
            activeColor: AppColors.accent,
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
            const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.inkFaint),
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

  Future<void> _openPro() async {
    final settings = SettingsScope.of(context);
    final controller = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Solorise Pro', style: AppType.display.copyWith(fontSize: 22)),
                  const Spacer(),
                  Text('₹${ProCode.price}/month', style: AppType.small.copyWith(fontSize: 12, color: AppColors.inkSoft)),
                ],
              ),
              const SizedBox(height: 10),
              ...['Unlimited quests', 'Cloud backup', '10 AI calorie scans a day', 'AI coach'].map(
                (line) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.check_rounded, size: 14, color: AppColors.ok),
                      const SizedBox(width: 6),
                      Text(line, style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  onPressed: () => launchUrl(Uri.parse(ProCode.dm), mode: LaunchMode.externalApplication),
                  child: Text(
                    'Message @${ProCode.handle}',
                    style: AppType.body.copyWith(fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                style: AppType.body.copyWith(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Your code — letters and numbers',
                  hintStyle: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkFaint),
                  filled: true,
                  fillColor: AppColors.panel2,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.lineStrong),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  onPressed: () async {
                    final error = await ProCode.redeem(controller.text);
                    await _refreshTries();
                    if (!context.mounted) return;
                    if (error == null) {
                      await settings.set(pro: true);
                      Navigator.pop(context);
                      if (!mounted) return;
                      setState(() => _note = 'Pro is open. Welcome in.');
                    } else {
                      setSheet(() {});
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
                    }
                  },
                  child: Text(
                    'Unlock',
                    style: AppType.body.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _cooldownLeft > Duration.zero
                    ? 'Too many tries. Try again in ${_cooldownLeft.inMinutes}:${(_cooldownLeft.inSeconds % 60).toString().padLeft(2, '0')}.'
                    : '$_triesLeft of ${ProCode.maxTries} tries left. No symbols, no spaces.',
                style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkFaint),
              ),
              if (_note != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(_note!, style: AppType.small.copyWith(fontSize: 11, color: AppColors.accent)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
