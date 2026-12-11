import 'dart:convert';

import 'package:eghtanem_app/features/hadith/data/models/hadith_model.dart';
import 'package:eghtanem_app/features/hadith/domain/repositories/i_hadith_repository.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HadithRepository implements IHadithRepository {
  HadithRepository(this._prefs, {AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  final SharedPreferences _prefs;
  final AssetBundle _bundle;

  static const _assetPath = 'assets/quran_metadata/ibn_maja.json';
  static const _likedKey = 'likedHadiths';

  List<Hadith>? _hadiths;

  @override
  Future<List<Hadith>> getHadiths() async {
    if (_hadiths case final cached?) return cached;
    final data = json.decode(await _bundle.loadString(_assetPath)) as List;
    return _hadiths =
        List.unmodifiable(data.map((j) => Hadith.fromJson(j)).toList());
  }

  @override
  Set<int> getLikedIds() {
    // Skip anything unreadable instead of failing the whole screen.
    return {
      for (final raw in _prefs.getStringList(_likedKey) ?? const <String>[])
        if (int.tryParse(raw) case final id?) id,
    };
  }

  @override
  Future<void> saveLikedIds(Set<int> ids) async {
    final sorted = ids.toList()..sort();
    final saved =
        await _prefs.setStringList(_likedKey, [for (final id in sorted) '$id']);
    if (!saved) throw StateError('Could not save liked hadiths');
  }
}
