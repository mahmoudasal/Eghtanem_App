import 'package:eghtanem_app/core/constants/routes.dart';
import 'package:eghtanem_app/features/home/presentation/screens/categories.dart';
import 'package:eghtanem_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:eghtanem_app/injection.dart';
import 'package:eghtanem_app/views/onboarding_one.dart';
import 'package:eghtanem_app/views/onboarding_two.dart';
import 'package:eghtanem_app/widgets/custom_page_transition.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case Routes.onboardingOne:
      return createRoute(const FirstPage());
    case Routes.onboardingTwo:
      return createRoute(
        BlocProvider(
          create: (_) => getIt<OnboardingCubit>(),
          child: const SecondPage(),
        ),
      );
    case Routes.home:
      return createRoute(const CategoriesPage());
    default:
      return createRoute(const FirstPage());
  }
}
