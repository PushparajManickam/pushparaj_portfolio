import 'package:flutter/material.dart';

import 'tokens.dart';
import '../widgets/focus_ring.dart';

ThemeData portfolioTheme(Brightness brightness) {
  final p = brightness == Brightness.dark
      ? PortfolioPalette.dark
      : PortfolioPalette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: brightness,
  ).copyWith(
    primary: p.accent,
    onPrimary: p.onAccent,
    secondary: p.accent2,
    tertiary: p.accent3,
    surface: p.surface,
    onSurface: p.text,
    onSurfaceVariant: p.muted,
    surfaceContainerLow: p.surfaceRaised,
    outline: p.border,
    outlineVariant: p.border,
  );

  final text = _textTheme(p);
  final buttonShape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  // Keyboard focus draws a 2 px accent outline on every themed button (see
  // FocusVisible); the tinted focusColor alone was nearly invisible.
  WidgetStateProperty<BorderSide?> focusSide(BorderSide? rest) =>
      FocusVisible.sideProperty(p.accent, rest);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: Fonts.body,
    textTheme: text,
    scaffoldBackgroundColor: p.background,
    extensions: [p],
    splashFactory: InkSparkle.splashFactory,
    focusColor: p.accent.withValues(alpha: 0.18),
    hoverColor: p.accent.withValues(alpha: 0.08),
    dividerTheme: DividerThemeData(color: p.border, space: 1, thickness: 1),
    iconTheme: IconThemeData(color: p.text, size: 20),
    textSelectionTheme: TextSelectionThemeData(
      selectionColor: p.accent.withValues(alpha: 0.3),
    ),
    tooltipTheme: TooltipThemeData(
      textStyle: text.bodySmall?.copyWith(color: p.background),
      decoration: BoxDecoration(
        color: p.text,
        borderRadius: BorderRadius.circular(6),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.text,
      contentTextStyle: text.bodyMedium?.copyWith(color: p.background),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      width: 360,
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.text,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
        shape: buttonShape,
        textStyle: text.labelLarge,
      ).copyWith(side: focusSide(BorderSide(color: p.border, width: 1.2))),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.text,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        shape: buttonShape,
        textStyle: text.labelLarge,
      ).copyWith(side: focusSide(null)),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: p.text,
        shape: buttonShape,
        minimumSize: const Size(44, 44),
      ).copyWith(side: focusSide(null)),
    ),
  );
}

/// Two families on a strict scale: Space Grotesk for display, Inter for text,
/// JetBrains Mono for small technical labels.
TextTheme _textTheme(PortfolioPalette p) {
  TextStyle display(double size, double height, double tracking,
          [FontWeight weight = FontWeight.w700]) =>
      TextStyle(
        fontFamily: Fonts.display,
        fontSize: size,
        height: height,
        letterSpacing: tracking,
        fontWeight: weight,
        color: p.text,
      );
  TextStyle body(double size, double height,
          [FontWeight weight = FontWeight.w400, Color? color]) =>
      TextStyle(
        fontFamily: Fonts.body,
        fontSize: size,
        height: height,
        fontWeight: weight,
        color: color ?? p.text,
      );
  TextStyle mono(double size, double tracking) => TextStyle(
        fontFamily: Fonts.mono,
        fontSize: size,
        letterSpacing: tracking,
        fontWeight: FontWeight.w500,
        color: p.muted,
      );

  return TextTheme(
    displayLarge: display(76, 1.0, -2.6),
    displayMedium: display(56, 1.05, -1.8),
    displaySmall: display(40, 1.1, -1.0),
    headlineLarge: display(46, 1.08, -1.4),
    headlineMedium: display(32, 1.15, -0.8),
    headlineSmall: display(26, 1.25, -0.5, FontWeight.w500),
    titleLarge: display(22, 1.3, -0.3, FontWeight.w500),
    titleMedium: body(17, 1.4, FontWeight.w600),
    titleSmall: body(15, 1.4, FontWeight.w600),
    bodyLarge: body(18, 1.7, FontWeight.w400, p.muted),
    bodyMedium: body(16, 1.65, FontWeight.w400, p.muted),
    bodySmall: body(14, 1.55, FontWeight.w400, p.muted),
    labelLarge: body(15, 1.2, FontWeight.w600),
    labelMedium: mono(12.5, 1.4),
    labelSmall: mono(11.5, 1.2),
  );
}
