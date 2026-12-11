import 'package:eghtanem_app/features/dhikr/data/models/azkar_json.dart';
import 'package:eghtanem_app/features/dhikr/data/services/adhkar_service.dart';
import 'package:eghtanem_app/features/dhikr/presentation/cubit/dhikr_cubit.dart';
import 'package:eghtanem_app/features/dhikr/presentation/screens/duah_zikr_page.dart';
import 'package:eghtanem_app/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAdhkarService extends AdhkarService {
  @override
  Future<List<Category>> loadAdhkar() async => [
        for (final (i, name) in const [
          'أذكار الصباح والمساء',
          'أذكار النوم',
          'أذكار الاستيقاظ من النوم',
        ].indexed)
          Category(id: i, category: name, filename: '', array: const []),
      ];
}

void main() {
  setUp(() {
    getIt.allowReassignment = true;
    getIt.registerFactory<DhikrCubit>(() => DhikrCubit(_FakeAdhkarService()));
  });

  tearDown(() => getIt.reset());

  // Regression: the first category (morning/evening azkar) used to render
  // underneath the opaque app bar because the body extended behind it.
  testWidgets('first azkar category is fully visible below the app bar',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2424);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (_, __) =>
            const MaterialApp(home: SupplicationsRemembrances()),
      ),
    );
    await tester.pumpAndSettle();

    final firstTile = find.text('أذكار الصباح والمساء');
    expect(firstTile, findsOneWidget);

    final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
    final tileTop = tester
        .getTopLeft(find.ancestor(of: firstTile, matching: find.byType(Card)))
        .dy;

    expect(tileTop, greaterThanOrEqualTo(appBarBottom));
  });
}
