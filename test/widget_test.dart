import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:solorise/data/kitchen_store.dart';
import 'package:solorise/data/settings_store.dart';
import 'package:solorise/data/theme_store.dart';
import 'package:solorise/data/store.dart';
import 'package:solorise/data/workout_store.dart';
import 'package:solorise/main.dart';
import 'package:solorise/screens/home_shell.dart';
import 'package:solorise/widgets/pine_bar.dart';

void main() {
  setUp(() {
    // a fresh install: no name, no record
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('a first run opens the landing screen', (WidgetTester tester) async {
    final store = await Store.open();
    final workout = await WorkoutStore.open();
    final kitchen = await KitchenStore.open();
    final settings = await SettingsStore.open();
    final themes = await ThemeStore.open();
    await tester.pumpWidget(SoloriseApp(store: store, workout: workout, kitchen: kitchen, settings: settings, themes: themes));
    await tester.pumpAndSettle();

    expect(find.text('Rise quietly.\nLevel up daily.'), findsOneWidget);
    expect(find.text('Begin'), findsOneWidget);
  });

  testWidgets('a saved name opens the home shell', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'solorise-profile': 'Apex'});
    final store = await Store.open();
    final workout = await WorkoutStore.open();
    final kitchen = await KitchenStore.open();
    final settings = await SettingsStore.open();
    final themes = await ThemeStore.open();
    await tester.pumpWidget(SoloriseApp(store: store, workout: workout, kitchen: kitchen, settings: settings, themes: themes));
    await tester.pumpAndSettle();

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.byType(PineBar), findsOneWidget);
    // the name sits at the top of Today, so it is always built; the quests
    // header further down is inside a lazy list and may not be yet
    expect(find.text('Apex'), findsWidgets);
  });

  testWidgets('ticking a quest adds its xp', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'solorise-profile': 'Apex'});
    final store = await Store.open();
    final before = store.xp;

    await store.toggle(store.quests.first.id);

    expect(store.xp, greaterThan(before));
    expect(store.cleared, 1);
  });
}
