import 'package:eghtanem_app/features/hadith/domain/repositories/i_hadith_repository.dart';

class GetLikedHadithIds {
  const GetLikedHadithIds(this._repository);

  final IHadithRepository _repository;

  Set<int> call() => {..._repository.getLikedIds()};
}
