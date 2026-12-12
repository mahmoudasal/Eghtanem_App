import 'package:bloc_test/bloc_test.dart';
import 'package:eghtanem_app/features/onboarding/domain/repositories/i_onboarding_repository.dart';
import 'package:eghtanem_app/features/onboarding/domain/usecases/is_onboarding_seen.dart';
import 'package:eghtanem_app/features/onboarding/domain/usecases/mark_onboarding_seen.dart';
import 'package:eghtanem_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:eghtanem_app/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements IOnboardingRepository {
  _FakeRepository({this.failOnSave = false});

  final bool failOnSave;

  @override
  bool isSeen = false;

  @override
  Future<void> markSeen() async {
    if (failOnSave) throw Exception('disk full');
    isSeen = true;
  }
}

void main() {
  group('use cases', () {
    test('IsOnboardingSeen reflects the repository', () async {
      final repo = _FakeRepository();
      expect(IsOnboardingSeen(repo)(), isFalse);
      await MarkOnboardingSeen(repo)();
      expect(IsOnboardingSeen(repo)(), isTrue);
    });
  });

  group('OnboardingCubit', () {
    blocTest<OnboardingCubit, OnboardingState>(
      'complete() saves and emits Saving then Completed',
      build: () => OnboardingCubit(MarkOnboardingSeen(_FakeRepository())),
      act: (cubit) => cubit.complete(),
      expect: () => [isA<OnboardingSaving>(), isA<OnboardingCompleted>()],
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'a failed save emits Error instead of failing silently',
      build: () => OnboardingCubit(
          MarkOnboardingSeen(_FakeRepository(failOnSave: true))),
      act: (cubit) => cubit.complete(),
      expect: () => [isA<OnboardingSaving>(), isA<OnboardingError>()],
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'a double tap while saving saves only once',
      build: () => OnboardingCubit(MarkOnboardingSeen(_FakeRepository())),
      act: (cubit) {
        cubit.complete();
        cubit.complete();
      },
      expect: () => [isA<OnboardingSaving>(), isA<OnboardingCompleted>()],
    );
  });
}
