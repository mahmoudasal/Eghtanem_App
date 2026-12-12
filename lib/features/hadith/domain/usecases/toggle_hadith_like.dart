import 'package:eghtanem_app/features/hadith/domain/repositories/i_hadith_repository.dart';

/// Likes or un-likes a hadith, persists it, and returns the updated set.
/// Throws (and leaves the stored set unchanged) if saving fails.
class ToggleHadithLike {
  const ToggleHadithLike(this._repository);

  final IHadithRepository _repository;

  Future<Set<int>> call(int hadithNumber) async {
    final liked = {..._repository.getLikedIds()};
    if (!liked.remove(hadithNumber)) liked.add(hadithNumber);
    await _repository.saveLikedIds(liked);
    return liked;
  }
}
