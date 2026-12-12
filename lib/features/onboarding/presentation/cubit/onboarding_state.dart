sealed class OnboardingState {
  const OnboardingState();
}

class OnboardingInitial extends OnboardingState {
  const OnboardingInitial();
}

class OnboardingSaving extends OnboardingState {
  const OnboardingSaving();
}

class OnboardingCompleted extends OnboardingState {
  const OnboardingCompleted();
}

/// Saving failed. The user may still continue; onboarding will simply be
/// shown again on the next launch.
class OnboardingError extends OnboardingState {
  final String message;
  const OnboardingError(this.message);
}
