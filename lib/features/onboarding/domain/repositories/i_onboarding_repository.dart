/// Persists whether the user has finished the welcome screens.
abstract interface class IOnboardingRepository {
  bool get isSeen;

  Future<void> markSeen();
}
