import 'package:eghtanem_app/features/hadith/data/models/hadith_model.dart';

sealed class HadithState {
  const HadithState();
}

class HadithInitial extends HadithState {
  const HadithInitial();
}

class HadithLoading extends HadithState {
  const HadithLoading();
}

class HadithLoaded extends HadithState {
  /// The page of hadiths shown so far, in this visit's random order.
  final List<Hadith> hadiths;
  final Set<int> likedHadiths;

  /// Liked hadiths in a stable order (by number) for the favourites screen.
  final List<Hadith> favourites;
  final bool hasMore;

  const HadithLoaded(
    this.hadiths,
    this.likedHadiths, {
    this.favourites = const [],
    this.hasMore = false,
  });
}

class HadithError extends HadithState {
  final String message;
  const HadithError(this.message);
}
