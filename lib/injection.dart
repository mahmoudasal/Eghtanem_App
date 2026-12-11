import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:eghtanem_app/features/dhikr/data/services/adhkar_service.dart';
import 'package:eghtanem_app/features/dhikr/presentation/cubit/dhikr_cubit.dart';
import 'package:eghtanem_app/features/hadith/data/repositories/hadith_repository.dart';
import 'package:eghtanem_app/features/hadith/domain/repositories/i_hadith_repository.dart';
import 'package:eghtanem_app/features/hadith/domain/usecases/get_hadiths.dart';
import 'package:eghtanem_app/features/hadith/domain/usecases/get_liked_hadith_ids.dart';
import 'package:eghtanem_app/features/hadith/domain/usecases/toggle_hadith_like.dart';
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
  getIt.registerSingleton<IHadithRepository>(HadithRepository(prefs));

  // Use cases
  getIt.registerFactory(() => IsOnboardingSeen(getIt<IOnboardingRepository>()));
  getIt.registerFactory(
      () => MarkOnboardingSeen(getIt<IOnboardingRepository>()));
  getIt.registerFactory(() => GetHadiths(getIt<IHadithRepository>()));
  getIt.registerFactory(() => GetLikedHadithIds(getIt<IHadithRepository>()));
  getIt.registerFactory(() => ToggleHadithLike(getIt<IHadithRepository>()));

  // Cubits
  getIt.registerFactory(() => HadithCubit(
        getIt<GetHadiths>(),
        getIt<GetLikedHadithIds>(),
        getIt<ToggleHadithLike>(),
      ));
  getIt.registerFactory(() => TafseerCubit(getIt<TafseerRepository>()));
  getIt.registerFactory(() => DhikrCubit(getIt<AdhkarService>()));
  getIt.registerFactory(() => OnboardingCubit(getIt<MarkOnboardingSeen>()));
}
