import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/store.dart';
import 'data/workout_store.dart';
import 'screens/landing_screen.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await Store.open();
  final workout = await WorkoutStore.open();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.canvas,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(SoloriseApp(store: store, workout: workout));
}

class SoloriseApp extends StatelessWidget {
  const SoloriseApp({super.key, required this.store, required this.workout});

  final Store store;
  final WorkoutStore workout;

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: store,
      child: WorkoutScope(
        store: workout,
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
    );
  }
}
