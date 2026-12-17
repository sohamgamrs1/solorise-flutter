import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/pro_code.dart';
import '../data/settings_store.dart';
import '../theme/app_theme.dart';

/// One door to Pro, used from the coach, the settings and anywhere else that
/// needs it. Same code, same five tries, same five minutes.
Future<void> showProSheet(BuildContext context) async {
  final settings = SettingsScope.of(context);
  final controller = TextEditingController();
  var note = '';
  var tries = ProCode.maxTries;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.canvas,
    isScrollControlled: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheet) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Solorise Pro', style: AppType.display.copyWith(fontSize: 22)),
                const Spacer(),
                Text(
                  '₹${ProCode.price}/month',
                  style: AppType.small.copyWith(fontSize: 12, color: AppColors.inkSoft),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...['Unlimited quests', 'Cloud backup', '10 AI calorie scans a day', 'AI coach'].map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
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
                  final state = await ProCode.state();
                  if (!sheetContext.mounted) return;
                  if (error == null) {
                    await settings.set(pro: true);
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                    return;
                  }
                  setSheet(() {
                    note = error;
                    tries = state.triesLeft;
                  });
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
              note.isEmpty ? '$tries of ${ProCode.maxTries} tries left. No symbols, no spaces.' : note,
              style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkFaint),
            ),
          ],
        ),
      ),
    ),
  );
}
