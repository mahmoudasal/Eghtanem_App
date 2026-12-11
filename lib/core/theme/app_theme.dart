import 'package:eghtanem_app/core/theme/app_colors.dart';
import 'package:eghtanem_app/core/theme/app_fonts.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// The app's single Material theme. Eghtanem's world is a dark canvas with a
/// warm gold accent; reading surfaces (Quran, azkar) use [AppColors.paper]
/// locally. Any widget that doesn't set its own colour inherits these roles
/// instead of Material's default purple.
class AppTheme {
  const AppTheme._();

  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.primary0,
    onPrimary: Colors.white,
    primaryContainer: Color(0xff3A3128),
    onPrimaryContainer: AppColors.goldOnDark,
    secondary: AppColors.goldOnDark,
    onSecondary: AppColors.primary1,
    surface: AppColors.primary1,
    onSurface: Colors.white,
    onSurfaceVariant: AppColors.textSecondaryOnDark,
    surfaceContainerLowest: Color(0xff161614),
    surfaceContainerLow: Color(0xff232321),
    surfaceContainer: AppColors.surfaceRaised,
    surfaceContainerHigh: Color(0xff353532),
    surfaceContainerHighest: Color(0xff3E3E3B),
    outline: AppColors.outlineOnDark,
    outlineVariant: Color(0xff3A3A37),
    error: AppColors.errorOnDark,
    onError: AppColors.primary1,
    inverseSurface: AppColors.paper,
    onInverseSurface: AppColors.textPrimary,
    inversePrimary: AppColors.goldOnPaper,
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.primary1,
    fontFamily: AppFonts.almarai,
    // Native navigation motion per platform: predictive Back on Android,
    // edge-swipe-back slide on iOS.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary1,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary0,
      linearTrackColor: AppColors.surfaceRaised,
      circularTrackColor: Colors.transparent,
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.primary0,
      thumbColor: AppColors.primary0,
      inactiveTrackColor: AppColors.surfaceRaised,
    ),
    tabBarTheme: const TabBarThemeData(
      indicatorColor: AppColors.primary0,
      labelColor: Colors.white,
      unselectedLabelColor: AppColors.textSecondaryOnDark,
      dividerColor: Colors.transparent,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      selectedItemColor: AppColors.goldOnDark,
      unselectedItemColor: AppColors.textSecondaryOnDark,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.surfaceRaised,
      contentTextStyle: TextStyle(
        color: Colors.white,
        fontFamily: AppFonts.almarai,
      ),
      actionTextColor: AppColors.goldOnDark,
      behavior: SnackBarBehavior.floating,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.primary1,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surfaceRaised,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: const DividerThemeData(color: Color(0xff3A3A37)),
    iconTheme: const IconThemeData(color: Colors.white),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.primary0,
      selectionHandleColor: AppColors.primary0,
      selectionColor: Color(0x6694795B),
    ),
  );
}
