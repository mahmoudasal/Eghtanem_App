import 'package:eghtanem_app/features/hadith/data/models/hadith_model.dart';

/// Hadith collection plus the user's liked hadiths (by number).
/// The implementation is the single source of truth for liked IDs.
abstract interface class IHadithRepository {
  Future<List<Hadith>> getHadiths();

  Set<int> getLikedIds();

  /// Persists [ids]; throws if they could not be saved.
  Future<void> saveLikedIds(Set<int> ids);
}
