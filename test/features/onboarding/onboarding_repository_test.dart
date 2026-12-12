import 'package:eghtanem_app/features/onboarding/data/onboarding_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Regression: onboarding was shown on every launch because nothing
  // remembered that the user had finished it.
  test('onboarding is unseen on first launch', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = OnboardingRepository(await SharedPreferences.getInstance());
    expect(repo.isSeen, isFalse);
  });

  test('onboarding stays seen across launches once finished', () async {
    SharedPreferences.setMockInitialValues({});
    await OnboardingRepository(await SharedPreferences.getInstance())
        .markSeen();

    // A fresh instance reads the persisted value, like the next app launch.
    final nextLaunch =
        OnboardingRepository(await SharedPreferences.getInstance());
    expect(nextLaunch.isSeen, isTrue);
  });
}
