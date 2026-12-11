import 'package:eghtanem_app/features/onboarding/domain/repositories/i_onboarding_repository.dart';

/// Records that onboarding is finished so it is not shown on later launches.
class MarkOnboardingSeen {
  const MarkOnboardingSeen(this._repository);

  final IOnboardingRepository _repository;

  Future<void> call() => _repository.markSeen();
}
