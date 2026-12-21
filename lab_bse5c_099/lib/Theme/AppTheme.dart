import 'package:flutter/material.dart';

/// Colours used across CampusConnect screens.
///
/// The light values are the app's original palette, so the existing design
/// is unchanged in light mode. The dark values are the same zinc/emerald
/// family adapted for dark backgrounds.
///
/// Contrast rules baked into the tokens:
/// * [onAccent] is the only foreground that may sit on an [accent] fill
///   (white on the bright dark-mode emerald was nearly invisible).
/// * [accentText] is the emerald used for small text; plain [accent] is
///   for icons, borders and fills, where the lighter emerald is fine.
/// * [danger], [warning], [info] and [teal] are brightness-aware status
///   colours for text/icons on card/background surfaces, while
///   [dangerFill] is the red fill that carries white text in both modes.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  /// Headings, icons and strong text on card/background surfaces.
  final Color primary;

  /// App bars and other always-dark surfaces that carry white text in
  /// both themes. Cards and banners use [card] so their body follows
  /// the theme instead.
  final Color appBar;

  final Color accent;

  /// Foreground (text/icon) colour on top of an [accent] fill.
  final Color onAccent;

  /// Emerald dark/bright enough for small text on card/background.
  final Color accentText;

  final Color background;
  final Color card;
  final Color text;
  final Color secondaryText;
  final Color border;
  final Color lightAccent;

  /// Error/destructive text and icons on card/background.
  final Color danger;

  /// Red fill carrying white text (delete/logout buttons, error bars).
  final Color dangerFill;

  /// Foreground on a [danger] fill.
  final Color onDanger;

  /// Low-stock / pending status text and icons.
  final Color warning;

  /// Informational status text and icons.
  final Color info;

  /// Teal status text and icons.
  final Color teal;

  const AppPalette({
    required this.primary,
    required this.appBar,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.background,
    required this.card,
    required this.text,
    required this.secondaryText,
    required this.border,
    required this.lightAccent,
    required this.danger,
    required this.dangerFill,
    required this.onDanger,
    required this.warning,
    required this.info,
    required this.teal,
  });

  static const AppPalette light = AppPalette(
    primary: Color(0xFF18181B),
    appBar: Color(0xFF18181B),
    accent: Color(0xFF059669),
    onAccent: Color(0xFF18181B),
    accentText: Color(0xFF047857),
    background: Color(0xFFF4F4F5),
    card: Color(0xFFFFFFFF),
    text: Color(0xFF27272A),
    // Slightly darker than the original zinc-500 so small secondary text
    // also passes on the grey background, not only on white cards.
    secondaryText: Color(0xFF66666E),
    border: Color(0xFFD4D4D8),
    lightAccent: Color(0xFFECFDF5),
    danger: Color(0xFFB91C1C),
    dangerFill: Color(0xFFB91C1C),
    onDanger: Color(0xFFFFFFFF),
    warning: Color(0xFF9A3412),
    info: Color(0xFF1D4ED8),
    teal: Color(0xFF0F766E),
  );

  static const AppPalette dark = AppPalette(
    primary: Color(0xFFF4F4F5),
    appBar: Color(0xFF09090B),
    accent: Color(0xFF34D399),
    onAccent: Color(0xFF09090B),
    accentText: Color(0xFF34D399),
    background: Color(0xFF09090B),
    card: Color(0xFF18181B),
    text: Color(0xFFF4F4F5),
    secondaryText: Color(0xFFA1A1AA),
    border: Color(0xFF52525B),
    lightAccent: Color(0xFF064E3B),
    danger: Color(0xFFF87171),
    dangerFill: Color(0xFFB91C1C),
    onDanger: Color(0xFF09090B),
    warning: Color(0xFFFB923C),
    info: Color(0xFF60A5FA),
    teal: Color(0xFF2DD4BF),
  );

  @override
  AppPalette copyWith({
    Color? primary,
    Color? appBar,
    Color? accent,
    Color? onAccent,
    Color? accentText,
    Color? background,
    Color? card,
    Color? text,
    Color? secondaryText,
    Color? border,
    Color? lightAccent,
    Color? danger,
    Color? dangerFill,
    Color? onDanger,
    Color? warning,
    Color? info,
    Color? teal,
  }) {
    return AppPalette(
      primary: primary ?? this.primary,
      appBar: appBar ?? this.appBar,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentText: accentText ?? this.accentText,
      background: background ?? this.background,
      card: card ?? this.card,
      text: text ?? this.text,
      secondaryText: secondaryText ?? this.secondaryText,
      border: border ?? this.border,
      lightAccent: lightAccent ?? this.lightAccent,
      danger: danger ?? this.danger,
      dangerFill: dangerFill ?? this.dangerFill,
      onDanger: onDanger ?? this.onDanger,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      teal: teal ?? this.teal,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;

    return AppPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      appBar: Color.lerp(appBar, other.appBar, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      text: Color.lerp(text, other.text, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      border: Color.lerp(border, other.border, t)!,
      lightAccent: Color.lerp(lightAccent, other.lightAccent, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerFill: Color.lerp(dangerFill, other.dangerFill, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppPalette.dark
          : AppPalette.light);
}

class AppTheme {
  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    // Every surface/foreground pair is pinned to the palette so framework
    // widgets (dialogs, menus, chips, buttons, inputs, sheets, pickers)
    // can never fall back to seed colours that mismatch the surface they
    // land on — the root cause of white-on-white / dark-on-dark widgets.
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
    ).copyWith(
      primary: palette.accent,
      onPrimary: palette.onAccent,
      primaryContainer: palette.lightAccent,
      onPrimaryContainer: palette.text,
      secondary: palette.accentText,
      onSecondary: palette.card,
      secondaryContainer: palette.lightAccent,
      onSecondaryContainer: palette.text,
      tertiary: palette.accentText,
      onTertiary: palette.card,
      tertiaryContainer: palette.lightAccent,
      onTertiaryContainer: palette.text,
      surface: palette.card,
      onSurface: palette.text,
      surfaceDim: palette.background,
      surfaceBright: palette.card,
      surfaceContainerLowest: palette.card,
      surfaceContainerLow: palette.card,
      surfaceContainer: palette.card,
      surfaceContainerHigh: palette.background,
      surfaceContainerHighest: palette.background,
      onSurfaceVariant: palette.secondaryText,
      outline: palette.border,
      outlineVariant: palette.border,
      inverseSurface: palette.appBar,
      onInverseSurface: Colors.white,
      inversePrimary: palette.accent,
      error: palette.danger,
      onError: palette.onDanger,
      errorContainer: palette.dangerFill,
      onErrorContainer: Colors.white,
      surfaceTint: Colors.transparent,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: palette.border),
    );

    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      cardColor: palette.card,
      canvasColor: palette.card,
      dividerColor: palette.border,
      disabledColor: palette.secondaryText,
      hintColor: palette.secondaryText,
      extensions: [palette],
      textTheme: TextTheme(
        displayLarge: TextStyle(color: palette.text),
        displayMedium: TextStyle(color: palette.text),
        displaySmall: TextStyle(color: palette.text),
        headlineLarge: TextStyle(color: palette.text),
        headlineMedium: TextStyle(color: palette.text),
        headlineSmall: TextStyle(color: palette.text),
        titleLarge: TextStyle(color: palette.text),
        titleMedium: TextStyle(color: palette.text),
        titleSmall: TextStyle(color: palette.text),
        bodyLarge: TextStyle(color: palette.text),
        bodyMedium: TextStyle(color: palette.text),
        bodySmall: TextStyle(color: palette.secondaryText),
        labelLarge: TextStyle(color: palette.text),
        labelMedium: TextStyle(color: palette.text),
        labelSmall: TextStyle(color: palette.secondaryText),
      ),
      iconTheme: IconThemeData(color: palette.primary),
      primaryIconTheme: const IconThemeData(color: Colors.white),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.appBar,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w600,
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        // Dark app bars sit on an equally dark scaffold; the bottom
        // border keeps the bar's edge visible in both modes.
        shape: Border(
          bottom: BorderSide(color: palette.border),
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.card,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        // Cards need a visible edge where shadow alone disappears
        // (white on grey in light, near-black on black in dark).
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: palette.text,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: TextStyle(color: palette.text, fontSize: 14),
        iconColor: palette.accentText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: palette.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.appBar,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: palette.accent,
        closeIconColor: Colors.white,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: palette.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.card,
        hintStyle: TextStyle(color: palette.secondaryText),
        labelStyle: TextStyle(color: palette.secondaryText),
        floatingLabelStyle: TextStyle(color: palette.accentText),
        helperStyle: TextStyle(color: palette.secondaryText),
        counterStyle: TextStyle(color: palette.secondaryText),
        errorStyle: TextStyle(color: palette.danger),
        prefixIconColor: palette.secondaryText,
        suffixIconColor: palette.secondaryText,
        border: inputBorder,
        enabledBorder: inputBorder,
        disabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: palette.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: palette.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: palette.danger, width: 1.5),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.accentText,
        selectionColor: palette.accent.withValues(alpha: 0.35),
        selectionHandleColor: palette.accentText,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TextStyle(color: palette.text),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(palette.card),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          side: WidgetStatePropertyAll(BorderSide(color: palette.border)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.card,
        surfaceTintColor: Colors.transparent,
        textStyle: TextStyle(color: palette.text),
        iconColor: palette.text,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: palette.border),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(palette.card),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          side: WidgetStatePropertyAll(BorderSide(color: palette.border)),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(palette.text),
          iconColor: WidgetStatePropertyAll(palette.text),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.card,
        selectedColor: palette.accent,
        disabledColor: palette.background,
        labelStyle: TextStyle(color: palette.text),
        secondaryLabelStyle: TextStyle(color: palette.onAccent),
        checkmarkColor: palette.onAccent,
        deleteIconColor: palette.secondaryText,
        side: BorderSide(color: palette.border),
        surfaceTintColor: Colors.transparent,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.onAccent,
          disabledBackgroundColor: palette.border,
          disabledForegroundColor: palette.secondaryText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.onAccent,
          disabledBackgroundColor: palette.border,
          disabledForegroundColor: palette.secondaryText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.accentText,
          disabledForegroundColor: palette.secondaryText,
          side: BorderSide(color: palette.accentText),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.accentText,
          disabledForegroundColor: palette.secondaryText,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        // No foreground here: icon buttons inherit the IconTheme of
        // their surface (white on dark app bars, primary on cards).
        style: IconButton.styleFrom(
          disabledForegroundColor: palette.secondaryText,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
      ),
      listTileTheme: ListTileThemeData(
        textColor: palette.text,
        iconColor: palette.accentText,
        selectedColor: palette.accentText,
        selectedTileColor: palette.lightAccent,
        tileColor: palette.card,
      ),
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: palette.card,
        collapsedBackgroundColor: palette.card,
        textColor: palette.primary,
        collapsedTextColor: palette.primary,
        iconColor: palette.accentText,
        collapsedIconColor: palette.secondaryText,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: palette.card,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          side: BorderSide(color: palette.border),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.horizontal(
            right: Radius.circular(16),
          ),
          side: BorderSide(color: palette.border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.lightAccent,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: palette.text),
        ),
        iconTheme: WidgetStatePropertyAll(
          IconThemeData(color: palette.primary),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: palette.card,
        selectedItemColor: palette.accentText,
        unselectedItemColor: palette.secondaryText,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: palette.accentText,
        unselectedLabelColor: palette.secondaryText,
        indicatorColor: palette.accent,
        dividerColor: palette.border,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.accent
              : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(palette.onAccent),
        side: BorderSide(color: palette.secondaryText),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.accentText
              : palette.secondaryText,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.onAccent
              : palette.secondaryText,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.accent
              : palette.border,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: palette.accent,
        inactiveTrackColor: palette.border,
        thumbColor: palette.accentText,
        valueIndicatorColor: palette.appBar,
        valueIndicatorTextStyle: const TextStyle(color: Colors.white),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: palette.dangerFill,
        textColor: Colors.white,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.accent,
        linearTrackColor: palette.border,
        circularTrackColor: palette.border,
        refreshBackgroundColor: palette.card,
      ),
      dividerTheme: DividerThemeData(color: palette.border, thickness: 1),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.appBar,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: palette.border),
        ),
        textStyle: const TextStyle(color: Colors.white),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.border),
        ),
        headerBackgroundColor: palette.appBar,
        headerForegroundColor: Colors.white,
        dividerColor: palette.border,
        dayStyle: TextStyle(color: palette.text),
        weekdayStyle: TextStyle(color: palette.secondaryText),
        yearStyle: TextStyle(color: palette.text),
        dayForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.onAccent
              : palette.text,
        ),
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.accent
              : Colors.transparent,
        ),
        yearForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.onAccent
              : palette.text,
        ),
        yearBackgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.accent
              : Colors.transparent,
        ),
        todayForegroundColor: WidgetStatePropertyAll(palette.accentText),
        todayBorder: BorderSide(color: palette.accent),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: palette.accentText,
        ),
        confirmButtonStyle: TextButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.onAccent,
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: palette.card,
        hourMinuteTextColor: palette.text,
        dayPeriodTextColor: palette.text,
        dialTextColor: palette.text,
        entryModeIconColor: palette.primary,
        helpTextStyle: TextStyle(color: palette.text),
      ),
    );
  }
}
