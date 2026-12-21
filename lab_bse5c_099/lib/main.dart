import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'LoadingAnimation.dart';
import 'Theme/AppTheme.dart';
import 'Theme/ThemeController.dart';
import 'FirestoreCrud/UserServices.dart';

void main() {
  // Last line of defence: unexpected errors are logged and shown a
  // friendly fallback instead of crashing the whole app.
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        debugPrint('Flutter error: ${details.exceptionAsString()}');
        debugPrintStack(stackTrace: details.stack);
      };

      PlatformDispatcher.instance.onError = (error, stackTrace) {
        debugPrint('Uncaught platform error: $error');
        debugPrintStack(stackTrace: stackTrace);
        return true;
      };

      ErrorWidget.builder = (details) {
        final palette =
            ThemeController.isDark ? AppPalette.dark : AppPalette.light;
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Material(
            color: palette.background,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: palette.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 42,
                        color: palette.danger,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Something went wrong',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please go back and try again. '
                        'If it keeps happening, restart the app.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: palette.secondaryText),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      };

      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } catch (error, stackTrace) {
        // Still open the app; the splash/session check falls back to
        // the landing screen instead of dying before the first frame.
        debugPrint('Firebase initialisation failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }

      await ThemeController.load();

      runApp(const MyApp());
    },
    (error, stackTrace) {
      debugPrint('Uncaught zone error: $error');
      debugPrintStack(stackTrace: stackTrace);
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.themeMode,
      builder: (context, themeMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          navigatorObservers: [LastScreen.routeObserver],
          home: const SplashScreen(),
        );
      },
    );
  }
}
