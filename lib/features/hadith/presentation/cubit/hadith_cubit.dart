import 'package:eghtanem_app/core/utilities/logger.dart';
import 'package:eghtanem_app/features/hadith/data/models/hadith_model.dart';
import 'package:eghtanem_app/features/hadith/domain/usecases/get_hadiths.dart';
import 'package:eghtanem_app/features/hadith/domain/usecases/get_liked_hadith_ids.dart';
import 'package:eghtanem_app/features/hadith/domain/usecases/toggle_hadith_like.dart';
import 'package:eghtanem_app/features/hadith/presentation/cubit/hadith_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HadithCubit extends Cubit<HadithState> {
  HadithCubit(this._getHadiths, this._getLikedIds, this._toggleLike)
      : super(const HadithInitial()) {
    loadHadiths();
  }

  final GetHadiths _getHadiths;
  final GetLikedHadithIds _getLikedIds;
  final ToggleHadithLike _toggleLike;

  static const int _pageSize = 50;

  List<Hadith> _allHadiths = const [];
  Set<int> _liked = const {};
  int _loadedCount = 0;

  /// Loads the hadiths in a new random order (every visit / retry).
  Future<void> loadHadiths() async {
    emit(const HadithLoading());
    try {
      _allHadiths = await _getHadiths();
      _liked = _getLikedIds();
    } catch (e, st) {
      AppLogger.e('Failed to load hadiths', e, st);
      emit(HadithError(e.toString()));
      return;
    }
    _loadedCount = 0;
    _emitNextPage();
  }

  void loadMore() {
    if (state is! HadithLoaded) return;
    if (_loadedCount >= _allHadiths.length) return;
    _emitNextPage();
  }

  /// Returns false when the change could not be saved (state is unchanged).
  Future<bool> toggleLike(int hadithNumber) async {
    try {
      _liked = await _toggleLike(hadithNumber);
    } catch (e, st) {
      AppLogger.e('Failed to save liked hadith $hadithNumber', e, st);
      return false;
    }
    if (state case HadithLoaded(:final hadiths, :final hasMore)) {
      emit(_loaded(hadiths, hasMore: hasMore));
    }
    return true;
  }

  void _emitNextPage() {
    _loadedCount = (_loadedCount + _pageSize).clamp(0, _allHadiths.length);
    emit(_loaded(
      _allHadiths.sublist(0, _loadedCount),
      hasMore: _loadedCount < _allHadiths.length,
    ));
  }

  HadithLoaded _loaded(List<Hadith> page, {required bool hasMore}) {
    final favourites = _allHadiths
        .where((h) => _liked.contains(h.number))
        .toList()
      ..sort((a, b) => a.number.compareTo(b.number));
    return HadithLoaded(
      page,
      {..._liked},
      favourites: favourites,
      hasMore: hasMore,
    );
  }
}
