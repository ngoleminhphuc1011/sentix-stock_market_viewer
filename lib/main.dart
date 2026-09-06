import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'database/database_helper.dart';
import 'features/splash/splash_screen.dart';

import 'package:flutter/foundation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Database Helper singleton (SQLite is not supported on web)
  if (!kIsWeb) {
    await DatabaseHelper.instance.database;
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<DatabaseHelper>.value(value: DatabaseHelper.instance),
        // Add more providers here (e.g. for repositories or viewmodels)
      ],
      child: const SentixApp(),
    ),
  );
}

class SentixApp extends StatelessWidget {
  const SentixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SENTIX',
      theme: AppTheme.luxuryTheme,
      scrollBehavior: const SentixScrollBehavior(),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
