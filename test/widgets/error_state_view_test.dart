import 'package:eghtanem_app/widgets/error_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the Arabic message and retries on tap', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: ErrorStateView(
              message: 'تعذّر تحميل الأحاديث.',
              onRetry: () => retries++,
            ),
          ),
        ),
      ),
    );

    expect(find.text('تعذّر تحميل الأحاديث.'), findsOneWidget);
    await tester.tap(find.text('إعادة المحاولة'));
    expect(retries, 1);
  });

  testWidgets('hides the retry button when recovery is impossible',
      (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (_, __) => const MaterialApp(
          home: Scaffold(body: ErrorStateView(message: 'x')),
        ),
      ),
    );
    expect(find.text('إعادة المحاولة'), findsNothing);
  });
}
