import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/kitchen_store.dart';
import 'data/settings_store.dart';
import 'data/store.dart';
import 'data/workout_store.dart';
import 'screens/landing_screen.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await Store.open();
  final workout = await WorkoutStore.open();
  final kitchen = await KitchenStore.open();
  final settings = await SettingsStore.open();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.canvas,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(SoloriseApp(store: store, workout: workout, kitchen: kitchen, settings: settings));
}

class SoloriseApp extends StatelessWidget {
  const SoloriseApp({
    super.key,
    required this.store,
    required this.workout,
    required this.kitchen,
    required this.settings,
  });

  final Store store;
  final WorkoutStore workout;
  final KitchenStore kitchen;
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: store,
      child: WorkoutScope(
        store: workout,
        child: KitchenScope(
          store: kitchen,
          child: SettingsScope(
            store: settings,
            child: MaterialApp(
        title: 'Solorise',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(),
        // the first screen depends on whether a name already exists
        home: store.ready ? const HomeShell() : const LandingScreen(),
        builder: (context, child) {
          // one text scale for the whole app: layout stays as designed
          return MediaQuery.withClampedTextScaling(
            minScaleFactor: 0.9,
            maxScaleFactor: 1.15,
            child: child ?? const SizedBox.shrink(),
              );
            },
            ),
          ),
        ),
      ),
    );
  }
}
