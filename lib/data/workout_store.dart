import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout.dart';

/// What has been trained, kept beside the record.
class WorkoutStore extends ChangeNotifier {
  WorkoutStore._(this._prefs);

  static const _key = 'solorise-workout';

  final SharedPreferences _prefs;
  Map<String, PlanProgress> progress = const {};

  int get totalDone => progress.values.fold(0, (sum, item) => sum + item.done);

  static Future<WorkoutStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    final store = WorkoutStore._(prefs);
    store._load();
    return store;
  }

  void _load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      progress = map.map(
        (key, value) => MapEntry(key, PlanProgress.fromJson(value as Map<String, dynamic>)),
      );
    } catch (_) {
      progress = const {};
    }
  }

  /// Marks today's session for a plan as done. One day per calendar day.
  Future<bool> finishDay(String planId, String dayKey) async {
    final current = progress[planId];
    if (current != null && current.lastDay == dayKey) return false;

    progress = {
      ...progress,
      planId: PlanProgress(done: (current?.done ?? 0) + 1, lastDay: dayKey),
    };
    notifyListeners();
    await _prefs.setString(
      _key,
      jsonEncode(progress.map((key, value) => MapEntry(key, value.toJson()))),
    );
    return true;
  }
}

/// Hands the workout store to the screens.
class WorkoutScope extends InheritedNotifier<WorkoutStore> {
  const WorkoutScope({
    super.key,
    required WorkoutStore store,
    required Widget child,
  }) : super(notifier: store, child: child);

  static WorkoutStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WorkoutScope>();
    assert(scope?.notifier != null, 'WorkoutScope is missing above this widget');
    return scope!.notifier!;
  }
}
