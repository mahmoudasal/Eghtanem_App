import 'dart:math';

import 'package:eghtanem_app/features/hadith/data/models/hadith_model.dart';
import 'package:eghtanem_app/features/hadith/domain/repositories/i_hadith_repository.dart';

/// All hadiths in a fresh random order on every call, so each visit to the
/// Hadith screen surfaces different hadiths first.
class GetHadiths {
  GetHadiths(this._repository, {Random? random}) : _random = random ?? Random();

  final IHadithRepository _repository;
  final Random _random;

  Future<List<Hadith>> call() async =>
      [...await _repository.getHadiths()]..shuffle(_random);
}
