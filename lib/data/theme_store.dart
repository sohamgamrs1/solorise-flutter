import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../theme/palettes.dart';

/// Which room the app is in, and which rooms a rank has opened.
class ThemeStore extends ChangeNotifier {
  ThemeStore._(this._prefs, this.current);

  static const _key = 'solorise-theme';

  final SharedPreferences _prefs;
  Palette current;

  static Future<ThemeStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_key) ?? meadow.id;
    final palette = palettes.firstWhere(
      (item) => item.id == id,
      orElse: () => meadow,
    );
    AppColors.apply(palette);
    return ThemeStore._(prefs, palette);
  }

  /// A room is open when its rank lock is met, or it has none.
  bool unlocked(Palette palette, String rank) {
    final lock = palette.rankLock;
    if (lock == null) return true;
    const order = ['E', 'D', 'C', 'B', 'A', 'S'];
    return order.indexOf(rank) >= order.indexOf(lock);
  }

  Future<void> pick(Palette palette) async {
    current = palette;
    AppColors.apply(palette);
    notifyListeners();
    await _prefs.setString(_key, palette.id);
  }
}

class ThemeScope extends InheritedNotifier<ThemeStore> {
  const ThemeScope({
    super.key,
    required ThemeStore store,
    required Widget child,
  }) : super(notifier: store, child: child);

  static ThemeStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope?.notifier != null, 'ThemeScope is missing above this widget');
    return scope!.notifier!;
  }
}
