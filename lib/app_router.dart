import 'package:eghtanem_app/core/constants/routes.dart';
import 'package:eghtanem_app/features/home/presentation/screens/categories.dart';
import 'package:eghtanem_app/views/onboarding_one.dart';
import 'package:eghtanem_app/views/onboarding_two.dart';
import 'package:eghtanem_app/widgets/custom_page_transition.dart';
import 'package:flutter/widgets.dart';

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case Routes.onboardingOne:
      return createRoute(const FirstPage());
    case Routes.onboardingTwo:
      return createRoute(const SecondPage());
    case Routes.home:
      return createRoute(const CategoriesPage());
    default:
      return createRoute(const FirstPage());
  }
}
