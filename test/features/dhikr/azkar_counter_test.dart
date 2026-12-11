import 'package:eghtanem_app/core/theme/app_colors.dart';
import 'package:eghtanem_app/features/dhikr/data/models/azkar_json.dart';
import 'package:eghtanem_app/features/dhikr/presentation/screens/azkar_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Dhikr _dhikr(int id, String text, int count) =>
    Dhikr(id: id, text: text, count: count, filename: '');

Future<void> _pump(WidgetTester tester, List<Dhikr> azkar) async {
  tester.view.physicalSize = const Size(1080, 2424);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (_, __) => MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: AzkarCounter(
          category: Category(
              id: 1, category: 'أذكار', filename: '', array: azkar),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tasbeeh(WidgetTester tester) async {
  await tester.tap(find.text('سبح'));
  await tester.pump();
}

void main() {
  testWidgets('reaching the required count moves to the next zikr',
      (tester) async {
    await _pump(tester, [_dhikr(1, 'الذكر الأول', 2), _dhikr(2, 'الذكر الثاني', 1)]);
    expect(find.text('1 من 2'), findsOneWidget);

    await _tasbeeh(tester);
    await tester.pumpAndSettle();
    expect(find.text('1 من 2'), findsOneWidget, reason: '1 of 2 taps');

    await _tasbeeh(tester);
    // Extra tap during the short pause is not counted beyond the target.
    await _tasbeeh(tester);
    expect(find.text('2'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('2 من 2'), findsOneWidget);
    expect(find.text('0'), findsOneWidget, reason: 'counter resets');
  });

  testWidgets('completing the last zikr shows a completion message',
      (tester) async {
    await _pump(tester, [_dhikr(1, 'الذكر', 1)]);
    await _tasbeeh(tester);
    await tester.pump();
    expect(find.text('أتممت الأذكار، تقبّل الله'), findsOneWidget);

    await _tasbeeh(tester); // already complete: not counted
    expect(find.text('1'), findsOneWidget);
  });

  // Regression: the disabled "previous" button used the dark theme's default
  // disabled colours (translucent white) and vanished on the light paper.
  testWidgets('disabled previous button stays readable', (tester) async {
    await _pump(tester, [_dhikr(1, 'أ', 1), _dhikr(2, 'ب', 1)]);
    final previous = tester.widget<ElevatedButton>(find.ancestor(
      of: find.text('السابق'),
      matching: find.byWidgetPredicate((w) => w is ElevatedButton),
    ));
    expect(previous.onPressed, isNull);
    final fg = previous.style!.foregroundColor!.resolve({WidgetState.disabled});
    expect(fg, AppColors.goldOnPaper);
  });

  // Regression: long azkar were centred in a fixed card and cut off.
  testWidgets('a long zikr scrolls instead of being cut off', (tester) async {
    final long = List.filled(40, 'اللَّهُ لا إِلَهَ إِلا هُوَ الْحَيُّ الْقَيُّومُ').join(' ');
    await _pump(tester, [_dhikr(1, long, 1)]);
    final textScroll = tester
        .stateList<ScrollableState>(find.descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Scrollable),
        ))
        .first;
    expect(textScroll.position.maxScrollExtent, greaterThan(0));
  });
}
