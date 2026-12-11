import 'package:eghtanem_app/widgets/back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Regression: the icon-only back button had no accessible name, so screen
  // readers announced just "button".
  testWidgets('back button is announced with the Arabic "back" label',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const Scaffold(body: CustomBackButton()),
      ),
    );

    final back = tester
        .element(find.byType(CustomBackButton))
        .let((e) => MaterialLocalizations.of(e).backButtonTooltip);
    expect(back, isNotEmpty);
    // Tooltips are exposed to TalkBack/VoiceOver as the node's tooltip.
    expect(
      tester.getSemantics(find.byType(IconButton)),
      containsSemantics(tooltip: back, isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
