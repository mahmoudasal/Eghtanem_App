import 'dart:ui';

/// Brand palette. Screens should prefer `Theme.of(context).colorScheme`
/// roles (see `app_theme.dart`); these constants are the source values.
class AppColors {
  const AppColors._();

  // PRIMARY — brand gold and the dark canvas it sits on.
  /// Brand gold. Fills, indicators, large labels (4.1:1 on [primary1]).
  static const primary0 = Color(0xff94795B);

  /// Dark canvas.
  static const primary1 = Color(0xff1D1D1B);

  /// Translucent card fill on the dark canvas.
  static const primary2 = Color.fromARGB(132, 17, 17, 16);

  /// Gold for small text/icons on dark surfaces (≥4.5:1 on canvas and
  /// [surfaceRaised]).
  static const goldOnDark = Color(0xffAA9074);

  /// Gold for small text on the light Quran/azkar paper (4.6:1 on [paper]).
  static const goldOnPaper = Color(0xff816A50);

  // SURFACES
  /// Raised surface on the dark canvas (cards, tiles, placeholders).
  static const surfaceRaised = Color(0xff2D2D2B);

  /// Warm paper used for reading Quran and azkar.
  static const paper = Color(0xffF5F3EE);

  /// Secondary text on dark surfaces (6.3:1 on canvas).
  static const textSecondaryOnDark = Color(0xff9E9E9E);

  /// Control outlines on dark surfaces (≥3:1 on canvas).
  static const outlineOnDark = Color(0xff6E6E69);

  // SECONDARY
  static const secondary = Color(0xff6c757d);

  // BACKGROUND (light surfaces)
  static const background = Color(0xfff8f9fa);
  static const surface = Color(0xffffffff);

  // TEXT on light surfaces
  static const textPrimary = Color(0xff212529);

  /// Secondary text on light surfaces (5.5:1 on [paper]).
  static const textSecondary = Color(0xff5C636A);

  // ERROR
  static const error = Color(0xffdc3545);

  /// Error text/icons on dark surfaces (5.6:1 on canvas).
  static const errorOnDark = Color(0xffE57373);

  // SUCCESS
  static const success = Color(0xff28a745);
}
