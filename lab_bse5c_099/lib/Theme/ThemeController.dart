import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the selected light/dark theme and remembers it on the device.
///
/// A plain [ValueNotifier] is used so no extra state-management package is
/// needed, matching the app's existing setState-based approach.
class ThemeController {
  static const String _preferenceKey = 'themeMode';

  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  static bool get isDark => themeMode.value == ThemeMode.dark;

  /// Restore the saved choice when the app starts.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_preferenceKey);

    themeMode.value =
        saved == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> toggle() async {
    themeMode.value = isDark ? ThemeMode.light : ThemeMode.dark;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _preferenceKey,
      isDark ? 'dark' : 'light',
    );
  }
}

/// Light/dark switch button used in customer and admin app bars.
class ThemeToggleButton extends StatelessWidget {
  /// Colour of the icon. Defaults to the app bar foreground so it stays
  /// readable on the always-dark app bars; pass a colour for light bars.
  final Color? iconColor;

  const ThemeToggleButton({super.key, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.themeMode,
      builder: (context, mode, child) {
        final dark = mode == ThemeMode.dark;

        return IconButton(
          onPressed: ThemeController.toggle,
          tooltip: dark ? 'Switch to light theme' : 'Switch to dark theme',
          icon: Icon(
            dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            color: iconColor,
          ),
        );
      },
    );
  }
}
