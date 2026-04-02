import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database/database_helper.dart';
import 'database/seed_data.dart';
import 'providers/theme_provider.dart';
import 'providers/vehicle_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/theme.dart';

/// AutoCare - Vehicle Service Tracker App
/// Main entry point with Riverpod provider scope and theme configuration.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Seed demo data on first launch
  await SeedData.seedIfNeeded();

  // Initialize database
  final db = DatabaseHelper();
  await db.init();

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
      ],
      child: const AutoCareApp(),
    ),
  );
}

/// Root application widget
class AutoCareApp extends ConsumerWidget {
  const AutoCareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'AutoCare - Vehicle Service Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
