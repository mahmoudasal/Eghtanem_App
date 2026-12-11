import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:eghtanem_app/features/dhikr/data/services/adhkar_service.dart';
import 'package:eghtanem_app/features/dhikr/presentation/cubit/dhikr_cubit.dart';
import 'package:eghtanem_app/features/hadith/presentation/cubit/hadith_cubit.dart';
import 'package:eghtanem_app/features/onboarding/data/onboarding_repository.dart';
import 'package:eghtanem_app/features/onboarding/domain/repositories/i_onboarding_repository.dart';
import 'package:eghtanem_app/features/onboarding/domain/usecases/is_onboarding_seen.dart';
import 'package:eghtanem_app/features/onboarding/domain/usecases/mark_onboarding_seen.dart';
import 'package:eghtanem_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:eghtanem_app/features/tafseer/data/repositories/tafseer_repository.dart';
import 'package:eghtanem_app/features/tafseer/data/repositories/tafseer_repository_impl.dart';
import 'package:eghtanem_app/features/tafseer/presentation/cubit/tafseer_cubit.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  // Services
  getIt.registerSingleton<AdhkarService>(AdhkarService());

  // Repositories
  getIt.registerSingleton<TafseerRepository>(TafseerRepositoryImpl());
  getIt.registerSingleton<IOnboardingRepository>(OnboardingRepository(prefs));

  // Use cases
  getIt.registerFactory(() => IsOnboardingSeen(getIt<IOnboardingRepository>()));
  getIt.registerFactory(
      () => MarkOnboardingSeen(getIt<IOnboardingRepository>()));

  // Cubits
  getIt.registerFactory(() => HadithCubit());
  getIt.registerFactory(() => TafseerCubit(getIt<TafseerRepository>()));
  getIt.registerFactory(() => DhikrCubit(getIt<AdhkarService>()));
  getIt.registerFactory(() => OnboardingCubit(getIt<MarkOnboardingSeen>()));
}
