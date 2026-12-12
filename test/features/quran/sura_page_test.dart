import 'package:eghtanem_app/core/constants/constant.dart';
import 'package:eghtanem_app/features/quran/data/models/surah_model.dart';
import 'package:eghtanem_app/features/quran/presentation/screens/sura_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _phrase = 'وَإِذَا قِيلَ لَهُمْ آمِنُوا';

Surah _surah({int number = 2, int verses = 30, int phrasesPerVerse = 2}) =>
    Surah(
      number: number,
      name: SurahName(ar: 'البقرة'),
      verses: [
        for (var i = 1; i <= verses; i++)
          Verse(
            number: i,
            page: 2,
            text: VerseText(
              ar: List.filled(phrasesPerVerse, _phrase).join(' '),
            ),
          ),
      ],
    );

Future<void> _pumpAt(WidgetTester tester, double textScale,
    {Surah? surah}) async {
  tester.view.physicalSize = const Size(1080, 2424);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData.fromView(tester.view)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (_, __) => MaterialApp(
          // Mirror the app: Arabic locale => RTL.
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: SurahPage(surah: surah ?? _surah()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The vertical scrollable of the page currently on screen.
ScrollableState _visiblePage(WidgetTester tester) => tester
    .state<ScrollableState>(find
        .descendant(
          of: find.byType(SingleChildScrollView).hitTestable(),
          matching: find.byType(Scrollable),
        )
        .first);

/// A verse page must fit its viewport exactly (pagination is measured).
void _expectVisiblePageFits(WidgetTester tester) {
  expect(_visiblePage(tester).position.maxScrollExtent, 0,
      reason: 'verse text overflows the page and would be clipped');
}

/// Plain text of the Quran body on the page currently on screen.
String _visibleQuranText(WidgetTester tester) => tester
    .widgetList<RichText>(find.descendant(
      of: find.byType(SingleChildScrollView).hitTestable(),
      matching: find.byType(RichText),
    ))
    .map((r) => r.text.toPlainText())
    .firstWhere((t) => t.contains(_phrase));

/// Unused space below the text on the page currently on screen.
double _visibleGap(WidgetTester tester) =>
    _visiblePage(tester).position.viewportDimension -
    tester
        .getSize(find
            .descendant(
              of: find.byType(SingleChildScrollView).hitTestable(),
              matching: find.byType(Column),
            )
            .first)
        .height;

Future<void> _nextPage(WidgetTester tester) async {
  // Next page in RTL is a drag towards the right, like a mushaf.
  await tester.drag(find.byType(PageView), const Offset(600, 0));
  await tester.pumpAndSettle();
}

void main() {
  // Regression: pages were split with a fixed 22sp x 68-chars estimate, so
  // larger system text (or narrow screens) clipped verses on pages that
  // cannot scroll. Pagination now measures the rendered text.
  for (final scale in [1.0, 2.0]) {
    testWidgets('pages never clip verses at text scale $scale',
        (tester) async {
      await _pumpAt(tester, scale);
      _expectVisiblePageFits(tester);

      // The Quran text itself must follow the system text size.
      final quranText = tester.widget<RichText>(find.byWidgetPredicate((w) =>
          w is RichText && w.text.toPlainText().contains(_phrase)).first);
      expect(quranText.textScaler, TextScaler.linear(scale));

      await _nextPage(tester);
      _expectVisiblePageFits(tester);
    });
  }

  // Regression: pages held whole verses only, so a long next verse left the
  // bottom third of the page empty. Pages now fill like a printed mushaf.
  testWidgets('pages are filled to the bottom, splitting a verse if needed',
      (tester) async {
    await _pumpAt(tester, 1.0, surah: _surah(verses: 40, phrasesPerVerse: 9));
    final lineHeight = 22 * 1.8 * 1.2; // max body line incl. scale-up cap
    expect(_visibleGap(tester), lessThan(lineHeight * 1.5),
        reason: 'page 1 leaves a large empty area at the bottom');
    await _nextPage(tester);
    expect(_visibleGap(tester), lessThan(lineHeight * 1.5));
  });

  testWidgets('a verse split across pages is marked only where it ends',
      (tester) async {
    // Verse 1 is far longer than a page.
    await _pumpAt(tester, 1.0,
        surah: _surah(verses: 2, phrasesPerVerse: 80));
    final markerOne = '﴿١﴾';

    _expectVisiblePageFits(tester);
    expect(_visibleQuranText(tester), isNot(contains(markerOne)),
        reason: 'verse 1 continues on the next page');

    var markersSeen = 0;
    for (var i = 0; i < 10; i++) {
      await _nextPage(tester);
      _expectVisiblePageFits(tester);
      final text = _visibleQuranText(tester);
      markersSeen += markerOne.allMatches(text).length;
      if (text.contains('﴿٢﴾')) break;
    }
    expect(markersSeen, 1);
  });

  // Regression: surahs opened straight on their first verse without the
  // Basmala that precedes every surah except Al-Fatiha and At-Tawbah.
  for (final (number, shows) in const [(2, true), (1, false), (9, false)]) {
    testWidgets('surah $number ${shows ? 'shows' : 'has no'} Basmala header',
        (tester) async {
      await _pumpAt(tester, 1.0, surah: _surah(number: number));
      expect(find.text(Constants.basmala), shows ? findsOneWidget : findsNothing);
    });
  }
}
