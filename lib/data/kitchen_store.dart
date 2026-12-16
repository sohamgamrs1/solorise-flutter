import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/food.dart';

/// What was eaten, by day, kept on the device.
class KitchenStore extends ChangeNotifier {
  KitchenStore._(this._prefs);

  static const _key = 'solorise-kitchen';

  final SharedPreferences _prefs;
  Map<String, List<Meal>> log = const {};

  static String todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  List<Meal> get today => log[todayKey()] ?? const [];
  Totals get totals => Totals.of(today);

  static Future<KitchenStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    final store = KitchenStore._(prefs);
    store._load();
    return store;
  }

  void _load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      log = map.map(
        (key, value) => MapEntry(
          key,
          (value as List<dynamic>)
              .map((item) => Meal.fromJson(item as Map<String, dynamic>))
              .toList(growable: false),
        ),
      );
    } catch (_) {
      log = const {};
    }
  }

  Future<void> add(Food food, {int portions = 1}) async {
    final day = todayKey();
    final meal = Meal(
      id: 'm-${DateTime.now().microsecondsSinceEpoch}',
      name: food.name,
      serving: portions == 1 ? food.serving : '$portions × ${food.serving}',
      kcal: (food.kcal * portions).round(),
      protein: double.parse((food.protein * portions).toStringAsFixed(1)),
      carbs: double.parse((food.carbs * portions).toStringAsFixed(1)),
      fat: double.parse((food.fat * portions).toStringAsFixed(1)),
      portions: portions,
      base: food,
    );

    log = {
      ...log,
      day: [...(log[day] ?? const <Meal>[]), meal],
    };
    notifyListeners();
    await _save();
  }

  Future<void> changePortions(String id, int delta) async {
    final day = todayKey();
    final meals = (log[day] ?? const <Meal>[])
        .map((meal) => meal.id == id ? meal.withPortions(meal.portions + delta) : meal)
        .toList(growable: false);
    log = {...log, day: meals};
    notifyListeners();
    await _save();
  }

  Future<void> remove(String id) async {
    final day = todayKey();
    final meals = (log[day] ?? const <Meal>[])
        .where((meal) => meal.id != id)
        .toList(growable: false);
    log = {...log, day: meals};
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    await _prefs.setString(
      _key,
      jsonEncode(log.map(
        (key, value) => MapEntry(key, value.map((meal) => meal.toJson()).toList()),
      )),
    );
  }
}

/// Hands the kitchen to the screens.
class KitchenScope extends InheritedNotifier<KitchenStore> {
  const KitchenScope({
    super.key,
    required KitchenStore store,
    required Widget child,
  }) : super(notifier: store, child: child);

  static KitchenStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<KitchenScope>();
    assert(scope?.notifier != null, 'KitchenScope is missing above this widget');
    return scope!.notifier!;
  }
}
