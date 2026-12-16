import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/store.dart';
import 'screens/landing_screen.dart';
import 'screens/today_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await Store.open();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.canvas,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(SoloriseApp(store: store));
}

class SoloriseApp extends StatelessWidget {
  const SoloriseApp({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: store,
      child: MaterialApp(
        title: 'Solorise',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(),
        // the first screen depends on whether a name already exists
        home: store.ready ? const TodayScreen() : const LandingScreen(),
        builder: (context, child) {
          // one text scale for the whole app: layout stays as designed
          return MediaQuery.withClampedTextScaling(
            minScaleFactor: 0.9,
            maxScaleFactor: 1.15,
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
