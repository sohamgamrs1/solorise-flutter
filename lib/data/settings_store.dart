import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The small switches, and which plan the person is on.
class SettingsStore extends ChangeNotifier {
  SettingsStore._(this._prefs);

  static const _key = 'solorise-settings';

  final SharedPreferences _prefs;

  bool questPictures = false;
  bool voiceCoach = true;
  bool reminder = false;
  bool pro = false;

  static Future<SettingsStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    final store = SettingsStore._(prefs);
    store._load();
    return store;
  }

  void _load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      questPictures = map['questPictures'] as bool? ?? false;
      voiceCoach = map['voiceCoach'] as bool? ?? true;
      reminder = map['reminder'] as bool? ?? false;
      pro = map['pro'] as bool? ?? false;
    } catch (_) {
      // a broken record is not a reason to lose the switches
    }
  }

  Future<void> set({bool? questPictures, bool? voiceCoach, bool? reminder, bool? pro}) async {
    if (questPictures != null) this.questPictures = questPictures;
    if (voiceCoach != null) this.voiceCoach = voiceCoach;
    if (reminder != null) this.reminder = reminder;
    if (pro != null) this.pro = pro;
    notifyListeners();
    await _prefs.setString(
      _key,
      jsonEncode({
        'questPictures': this.questPictures,
        'voiceCoach': this.voiceCoach,
        'reminder': this.reminder,
        'pro': this.pro,
      }),
    );
  }
}

class SettingsScope extends InheritedNotifier<SettingsStore> {
  const SettingsScope({
    super.key,
    required SettingsStore store,
    required Widget child,
  }) : super(notifier: store, child: child);

  static SettingsStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope?.notifier != null, 'SettingsScope is missing above this widget');
    return scope!.notifier!;
  }
}
