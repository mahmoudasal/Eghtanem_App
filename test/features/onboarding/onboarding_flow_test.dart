import 'package:eghtanem_app/app_router.dart';
import 'package:eghtanem_app/core/constants/routes.dart';
import 'package:eghtanem_app/features/home/presentation/screens/categories.dart';
import 'package:eghtanem_app/features/onboarding/domain/repositories/i_onboarding_repository.dart';
import 'package:eghtanem_app/features/onboarding/domain/usecases/mark_onboarding_seen.dart';
import 'package:eghtanem_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:eghtanem_app/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements IOnboardingRepository {
  @override
  bool isSeen = false;

  @override
  Future<void> markSeen() async => isSeen = true;
}

void main() {
  late _FakeRepository repo;

  setUp(() {
    repo = _FakeRepository();
    getIt.registerFactory(() => OnboardingCubit(MarkOnboardingSeen(repo)));
  });

  tearDown(() => getIt.reset());

  // Regression: page one pushed SecondPage directly, bypassing the router
  // that provides OnboardingCubit, which crashed with ProviderNotFoundError.
  testWidgets('finishing onboarding through the real router reaches home',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2424);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (_, __) => const MaterialApp(
          initialRoute: Routes.onboardingOne,
          onGenerateRoute: onGenerateRoute,
        ),
      ),
    );
    // Page one waits for its background images to pre-cache (real I/O).
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إستمرار'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(find.byType(CategoriesPage), findsOneWidget);
    expect(repo.isSeen, isTrue);
  });
}
