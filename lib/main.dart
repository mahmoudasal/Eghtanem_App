import 'dart:async';
import 'dart:math' as math;

import 'package:eghtanem_app/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:eghtanem_app/core/config/app_config.dart';
import 'package:eghtanem_app/core/theme/app_theme.dart';
import 'package:eghtanem_app/core/constants/routes.dart';
import 'package:eghtanem_app/core/utilities/logger.dart';
import 'package:eghtanem_app/features/onboarding/domain/usecases/is_onboarding_seen.dart';
import 'package:eghtanem_app/injection.dart';

const _maxTextScaleUp = 1.2;

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Global Flutter-framework error handler — inside the guarded zone.
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.dumpErrorToConsole(details);
        AppLogger.e(
            'Flutter framework error', details.exception, details.stack);
      };

      // Resolve environment from compile-time --dart-define=ENV=<value>.
      AppConfig.init();

      await setupDependencies();

      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          // The app's world is dark: light status-bar icons by default
          // (app bars still set their own per background).
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      );

      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

      runApp(const MyApp());
    },
    (error, stackTrace) {
      AppLogger.e('Uncaught error', error, stackTrace);
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      // Text follows the phone design up to a modest scale-up; beyond that
      // (tablets) it stays phone-sized instead of ballooning ~2x. The user's
      // system text size still applies on top.
      fontSizeResolver: (fontSize, util) =>
          fontSize * math.min(util.scaleText, _maxTextScaleUp),
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Eghtanem',
          theme: AppTheme.dark,
          // Arabic-only app: one locale drives RTL layout and Material strings
          // app-wide, instead of per-screen Directionality patches.
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: getIt<IsOnboardingSeen>()()
              ? Routes.home
              : Routes.onboardingOne,
          onGenerateRoute: onGenerateRoute,
        );
      },
    );
  }
}
