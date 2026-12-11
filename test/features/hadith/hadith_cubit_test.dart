import 'dart:math';

import 'package:bloc_test/bloc_test.dart';
import 'package:eghtanem_app/features/hadith/data/models/hadith_model.dart';
import 'package:eghtanem_app/features/hadith/data/repositories/hadith_repository.dart';
import 'package:eghtanem_app/features/hadith/domain/repositories/i_hadith_repository.dart';
import 'package:eghtanem_app/features/hadith/domain/usecases/get_hadiths.dart';
import 'package:eghtanem_app/features/hadith/domain/usecases/get_liked_hadith_ids.dart';
import 'package:eghtanem_app/features/hadith/domain/usecases/toggle_hadith_like.dart';
import 'package:eghtanem_app/features/hadith/presentation/cubit/hadith_cubit.dart';
import 'package:eghtanem_app/features/hadith/presentation/cubit/hadith_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Hadith> _hadiths(int n) => [
      for (var i = 1; i <= n; i++)
        Hadith(number: i, hadith: 'h$i', description: 'd$i', searchTerm: ''),
    ];

class _FakeRepository implements IHadithRepository {
  _FakeRepository({this.failLoad = false});

  final bool failLoad;
  bool failSave = false;
  Set<int> stored = {};

  @override
  Future<List<Hadith>> getHadiths() async {
    if (failLoad) throw Exception('asset missing');
    return _hadiths(120);
  }

  @override
  Set<int> getLikedIds() => {...stored};

  @override
  Future<void> saveLikedIds(Set<int> ids) async {
    if (failSave) throw StateError('disk full');
    stored = {...ids};
  }
}

HadithCubit _cubit(IHadithRepository repo, {int seed = 1}) => HadithCubit(
      GetHadiths(repo, random: Random(seed)),
      GetLikedHadithIds(repo),
      ToggleHadithLike(repo),
    );

Future<HadithLoaded> _loaded(HadithCubit cubit) async =>
    (cubit.state is HadithLoaded
        ? cubit.state
        : await cubit.stream.firstWhere((s) => s is HadithLoaded))
        as HadithLoaded;

void main() {
  group('random order', () {
    test('GetHadiths returns every hadith, shuffled, differently each call',
        () async {
      final get = GetHadiths(_FakeRepository(), random: Random(7));
      final first = (await get()).map((h) => h.number).toList();
      final second = (await get()).map((h) => h.number).toList();

      expect(first.toSet(), {for (var i = 1; i <= 120; i++) i});
      expect(first, isNot(orderedEquals([for (var i = 1; i <= 120; i++) i])));
      expect(second, isNot(orderedEquals(first)));
    });

    test('each visit (new cubit) shows hadiths in a new order', () async {
      final repo = _FakeRepository();
      final a = await _loaded(_cubit(repo, seed: 1));
      final b = await _loaded(_cubit(repo, seed: 2));
      expect(a.hadiths.map((h) => h.number),
          isNot(orderedEquals(b.hadiths.map((h) => h.number))));
    });
  });

  group('liked hadiths', () {
    // Regression: the list and favourites screens kept separate copies of
    // the liked set; un-liking in favourites and then liking another hadith
    // in the list resurrected the un-liked one in storage.
    test('one source of truth: an un-like is never resurrected', () async {
      final repo = _FakeRepository();
      final cubit = _cubit(repo);
      await _loaded(cubit);

      await cubit.toggleLike(5); // like in the list
      await cubit.toggleLike(5); // un-like (e.g. from favourites)
      await cubit.toggleLike(7); // like another

      expect(repo.stored, {7});
      final state = cubit.state as HadithLoaded;
      expect(state.likedHadiths, {7});
      expect(state.favourites.map((h) => h.number), [7]);
    });

    test('favourites are listed in a stable order by number', () async {
      final repo = _FakeRepository()..stored = {30, 4, 12};
      final state = await _loaded(_cubit(repo));
      expect(state.favourites.map((h) => h.number), [4, 12, 30]);
    });

    test('a failed save reports false and keeps the previous state',
        () async {
      final repo = _FakeRepository()..stored = {3};
      final cubit = _cubit(repo);
      await _loaded(cubit);
      repo.failSave = true;

      expect(await cubit.toggleLike(9), isFalse);
      expect((cubit.state as HadithLoaded).likedHadiths, {3});
      expect(repo.stored, {3});
    });
  });

  // Regression: after a failed load the cubit carried on and emitted an empty
  // HadithLoaded page, hiding the error behind a blank list.
  blocTest<HadithCubit, HadithState>(
    'a failed load ends in HadithError, not an empty list',
    // Loading is emitted synchronously in the constructor, before blocTest
    // subscribes; what matters is that the final state is the error.
    build: () => _cubit(_FakeRepository(failLoad: true)),
    expect: () => [isA<HadithError>()],
    verify: (cubit) => expect(cubit.state, isA<HadithError>()),
  );

  group('HadithRepository storage', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('liked ids persist across app launches', () async {
      final prefs = await SharedPreferences.getInstance();
      await HadithRepository(prefs).saveLikedIds({12, 3});

      final nextLaunch = HadithRepository(await SharedPreferences.getInstance());
      expect(nextLaunch.getLikedIds(), {3, 12});
    });

    // Regression: one unreadable entry (int.parse) crashed loading and left
    // the hadith screen blank.
    test('unreadable stored entries are skipped, not fatal', () async {
      SharedPreferences.setMockInitialValues({
        'likedHadiths': ['4', 'oops', '', '9'],
      });
      final repo = HadithRepository(await SharedPreferences.getInstance());
      expect(repo.getLikedIds(), {4, 9});
    });

    test('keeps the existing storage key so old likes survive the update',
        () async {
      SharedPreferences.setMockInitialValues({
        'likedHadiths': ['1', '2'],
      });
      final repo = HadithRepository(await SharedPreferences.getInstance());
      expect(repo.getLikedIds(), {1, 2});
    });
  });
}
