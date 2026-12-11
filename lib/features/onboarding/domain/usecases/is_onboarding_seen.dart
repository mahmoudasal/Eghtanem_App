import 'package:eghtanem_app/features/onboarding/domain/repositories/i_onboarding_repository.dart';

/// True once the user has finished onboarding; decides the start route.
class IsOnboardingSeen {
  const IsOnboardingSeen(this._repository);

  final IOnboardingRepository _repository;

  bool call() => _repository.isSeen;
}
