import 'package:eghtanem_app/features/onboarding/domain/repositories/i_onboarding_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers whether the user has finished the welcome screens, so a daily
/// user lands straight on home instead of re-reading onboarding every launch.
class OnboardingRepository implements IOnboardingRepository {
  OnboardingRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _seenKey = 'onboarding_seen';

  @override
  bool get isSeen => _prefs.getBool(_seenKey) ?? false;

  @override
  Future<void> markSeen() => _prefs.setBool(_seenKey, true);
}
