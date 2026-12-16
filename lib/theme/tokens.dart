import 'package:flutter/material.dart';

/// Font families bundled in `assets/fonts`.
abstract final class Fonts {
  static const display = 'SpaceGrotesk';
  static const body = 'Inter';
  static const mono = 'JetBrainsMono';
}

/// 4-pt spacing scale.
abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 72;
}

abstract final class Radii {
  static const double sm = 8;
  static const double md = 14;
  static const double lg = 22;
  static const pill = BorderRadius.all(Radius.circular(999));
}

/// Width classes used for every responsive decision on the page.
enum WindowSize {
  compact,
  medium,
  expanded;

  static WindowSize of(double width) => width >= 1024
      ? WindowSize.expanded
      : width >= 640
          ? WindowSize.medium
          : WindowSize.compact;

  bool get isCompact => this == WindowSize.compact;
  bool get isExpanded => this == WindowSize.expanded;
}

/// Durations and curves shared by all motion on the page.
abstract final class Motion {
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 700);
  static const emphasized = Cubic(0.2, 0, 0, 1);

  /// True when the user asked the OS to reduce motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Primitive lavender scale: the raw brand colours. Widgets use the semantic
/// [PortfolioPalette] instead; reach for these only where a colour must stay
/// the same in both themes (the logo, the HTML loader, exported icons).
///
/// [brand] (#E5D1FA) is the identity colour. It is 13.8:1 on [ink] but only
/// 1.4:1 on white, so on light surfaces it is used for fills, borders and
/// glows, never for text — [deep] carries text there.
abstract final class Lavender {
  static const mist = Color(0xFFFBF8FF);
  static const haze = Color(0xFFF3ECFC);
  static const brand = Color(0xFFE5D1FA);
  static const pastel = Color(0xFFB793EC);
  static const orchid = Color(0xFF8655D1);
  static const deep = Color(0xFF6B3FB0);
  static const plum = Color(0xFF2E1C4D);
  static const ink = Color(0xFF0E0A18);
}

/// Brand colours, available as `context.palette`.
///
/// Text pairs are checked against WCAG AA in `test/palette_test.dart`.
@immutable
class PortfolioPalette extends ThemeExtension<PortfolioPalette> {
  const PortfolioPalette({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accent2,
    required this.accent3,
    required this.onAccent,
    required this.success,
  });

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color border;
  final Color text;
  final Color muted;

  /// Primary accent; meets 4.5:1 against [background] and [surface].
  final Color accent;

  /// Secondary accents, used in gradients and decoration only.
  final Color accent2;
  final Color accent3;

  /// Text colour on top of [accentGradient].
  final Color onAccent;
  final Color success;

  LinearGradient get accentGradient => LinearGradient(
        colors: [accent, accent2],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  /// Night lavender: the brand colour itself is the accent.
  static const dark = PortfolioPalette(
    background: Lavender.ink,
    surface: Color(0xFF161021),
    surfaceRaised: Color(0xFF1D162D),
    border: Color(0xFF2C2342),
    text: Color(0xFFF4EEFC),
    muted: Color(0xFFB6A9CC),
    accent: Lavender.brand,
    accent2: Lavender.pastel,
    accent3: Color(0xFF9466DB),
    onAccent: Color(0xFF1C1230),
    success: Color(0xFF7FE0B8),
  );

  /// Day lavender: the brand colour tints surfaces and borders, and the deep
  /// lavender carries text.
  static const light = PortfolioPalette(
    background: Lavender.mist,
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Lavender.haze,
    border: Lavender.brand,
    text: Color(0xFF1A1027),
    muted: Color(0xFF5B4F70),
    accent: Lavender.deep,
    accent2: Lavender.orchid,
    accent3: Lavender.pastel,
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF1E7A52),
  );

  @override
  PortfolioPalette copyWith() => this;

  @override
  PortfolioPalette lerp(PortfolioPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return PortfolioPalette(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceRaised: l(surfaceRaised, other.surfaceRaised),
      border: l(border, other.border),
      text: l(text, other.text),
      muted: l(muted, other.muted),
      accent: l(accent, other.accent),
      accent2: l(accent2, other.accent2),
      accent3: l(accent3, other.accent3),
      onAccent: l(onAccent, other.onAccent),
      success: l(success, other.success),
    );
  }
}

extension PortfolioThemeX on BuildContext {
  PortfolioPalette get palette => Theme.of(this).extension<PortfolioPalette>()!;
  TextTheme get text => Theme.of(this).textTheme;
  WindowSize get windowSize => WindowSize.of(MediaQuery.sizeOf(this).width);

  /// Linearly scales a value between [compact] (375 px) and [wide] (1280 px).
  double fluid(double compact, double wide) {
    final t =
        ((MediaQuery.sizeOf(this).width - 375) / (1280 - 375)).clamp(0.0, 1.0);
    return compact + (wide - compact) * t;
  }
}
