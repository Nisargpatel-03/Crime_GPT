import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/theme.dart';
import 'core/routes/routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Safe Firebase initialization
  try {
    // This will succeed if the platform-specific Google services config files exist.
    // Otherwise it will throw, falling back smoothly to our offline repository modes.
    await Firebase.initializeApp();
    debugPrint('Firebase Node initialized successfully.');
  } catch (e) {
    debugPrint(
      'Firebase core config not found. Running in Offline Mock/Demo Mode.',
    );
  }

  runApp(const ProviderScope(child: CrimeGptApp()));
}

class CrimeGptApp extends ConsumerWidget {
  const CrimeGptApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'CrimeGPT – AI-Powered Crime Documentation & Legal Intelligence',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
