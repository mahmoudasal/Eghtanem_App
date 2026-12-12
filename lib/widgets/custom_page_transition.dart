import 'package:flutter/material.dart';

/// App-wide page route. Uses the platform transition from the theme's
/// [PageTransitionsTheme] (predictive Back on Android, Cupertino slide with
/// edge-swipe back on iOS); both follow the RTL locale automatically.
///
/// Honours the system "remove animations" setting with an instant cut.
Route<T> createRoute<T>(Widget page) => _AppPageRoute<T>(builder: (_) => page);

class _AppPageRoute<T> extends MaterialPageRoute<T> {
  _AppPageRoute({required super.builder});

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return super.buildTransitions(
        context, animation, secondaryAnimation, child);
  }
}
