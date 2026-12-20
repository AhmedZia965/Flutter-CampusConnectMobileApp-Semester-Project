import 'package:flutter/material.dart';

/// Colours used across CampusConnect screens.
///
/// The light values are the app's original palette, so the existing design
/// is unchanged in light mode. The dark values are the same zinc/emerald
/// family adapted for dark backgrounds.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  /// Headings, icons and strong text on card/background surfaces.
  final Color primary;

  /// App bars, the welcome banner and other always-dark surfaces that carry
  /// white text in both themes.
  final Color appBar;

  final Color accent;
  final Color background;
  final Color card;
  final Color text;
  final Color secondaryText;
  final Color border;
  final Color lightAccent;

  const AppPalette({
    required this.primary,
    required this.appBar,
    required this.accent,
    required this.background,
    required this.card,
    required this.text,
    required this.secondaryText,
    required this.border,
    required this.lightAccent,
  });

  static const AppPalette light = AppPalette(
    primary: Color(0xFF18181B),
    appBar: Color(0xFF18181B),
    accent: Color(0xFF059669),
    background: Color(0xFFF4F4F5),
    card: Color(0xFFFFFFFF),
    text: Color(0xFF27272A),
    secondaryText: Color(0xFF71717A),
    border: Color(0xFFE4E4E7),
    lightAccent: Color(0xFFECFDF5),
  );

  static const AppPalette dark = AppPalette(
    primary: Color(0xFFF4F4F5),
    appBar: Color(0xFF09090B),
    accent: Color(0xFF34D399),
    background: Color(0xFF09090B),
    card: Color(0xFF18181B),
    text: Color(0xFFF4F4F5),
    secondaryText: Color(0xFFA1A1AA),
    border: Color(0xFF3F3F46),
    lightAccent: Color(0xFF064E3B),
  );

  @override
  AppPalette copyWith({
    Color? primary,
    Color? appBar,
    Color? accent,
    Color? background,
    Color? card,
    Color? text,
    Color? secondaryText,
    Color? border,
    Color? lightAccent,
  }) {
    return AppPalette(
      primary: primary ?? this.primary,
      appBar: appBar ?? this.appBar,
      accent: accent ?? this.accent,
      background: background ?? this.background,
      card: card ?? this.card,
      text: text ?? this.text,
      secondaryText: secondaryText ?? this.secondaryText,
      border: border ?? this.border,
      lightAccent: lightAccent ?? this.lightAccent,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;

    return AppPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      appBar: Color.lerp(appBar, other.appBar, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      text: Color.lerp(text, other.text, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      border: Color.lerp(border, other.border, t)!,
      lightAccent: Color.lerp(lightAccent, other.lightAccent, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

class AppTheme {
  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
    ).copyWith(
      primary: palette.accent,
      onPrimary: Colors.white,
      surface: palette.card,
      onSurface: palette.text,
      error: const Color(0xFFDC2626),
    );

    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      cardColor: palette.card,
      dividerColor: palette.border,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.appBar,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.appBar,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.card,
        hintStyle: TextStyle(color: palette.secondaryText),
        labelStyle: TextStyle(color: palette.secondaryText),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: palette.accent, width: 1.5),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TextStyle(color: palette.text),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(palette.card),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.card,
        textStyle: TextStyle(color: palette.text),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.card,
        selectedColor: palette.accent,
        labelStyle: TextStyle(color: palette.text),
        side: BorderSide(color: palette.border),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.accent,
      ),
    );
  }
}
