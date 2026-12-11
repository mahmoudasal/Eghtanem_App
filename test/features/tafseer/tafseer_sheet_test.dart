import 'package:eghtanem_app/features/tafseer/data/models/tafseer_model.dart';
import 'package:eghtanem_app/features/tafseer/data/repositories/tafseer_repository.dart';
import 'package:eghtanem_app/features/tafseer/presentation/cubit/tafseer_cubit.dart';
import 'package:eghtanem_app/features/tafseer/presentation/screens/tafseer_screen.dart';
import 'package:eghtanem_app/features/tafseer/presentation/widgets/tafseer_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements TafseerRepository {
  @override
  Future<List<Interpretation>> getInterpretations() async => [
        for (var aya = 1; aya <= 40; aya++)
          Interpretation(sura: 1, aya: aya, text: 'تفسير الآية رقم $aya'),
      ];
}

void main() {
  testWidgets('tafseer sheet grows taller when its content is scrolled',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2424);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final cubit = TafseerCubit(_FakeRepository());
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (_, __) => MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => cubit.showTafseerBottomSheet(context, 0),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(); // let interpretations load

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final screenHeight = tester.view.physicalSize.height / 3.0;
    double sheetHeight() => tester.getSize(find.byType(TafseerBottomSheet)).height;

    final opened = sheetHeight();
    expect(opened, closeTo(screenHeight * 0.55, screenHeight * 0.06));

    // Scrolling the tafseer up first expands the sheet.
    await tester.drag(find.text('تفسير الآية رقم 2'), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(sheetHeight(), greaterThan(opened));
    expect(sheetHeight(), greaterThan(screenHeight * 0.85));
    await cubit.close();
  });
}
