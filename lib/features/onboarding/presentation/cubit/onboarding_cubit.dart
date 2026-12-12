import 'package:eghtanem_app/core/utilities/logger.dart';
import 'package:eghtanem_app/features/onboarding/domain/usecases/mark_onboarding_seen.dart';
import 'package:eghtanem_app/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._markOnboardingSeen) : super(const OnboardingInitial());

  final MarkOnboardingSeen _markOnboardingSeen;

  Future<void> complete() async {
    if (state is OnboardingSaving) return;
    emit(const OnboardingSaving());
    try {
      await _markOnboardingSeen();
      emit(const OnboardingCompleted());
    } catch (e, st) {
      AppLogger.e('Failed to save onboarding state', e, st);
      emit(const OnboardingError(
          'تعذّر حفظ الإعدادات، ستظهر المقدمة مرة أخرى.'));
    }
  }
}
