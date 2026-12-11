import 'package:eghtanem_app/features/hadith/presentation/cubit/hadith_cubit.dart';
import 'package:eghtanem_app/features/hadith/presentation/cubit/hadith_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Every asset read fails, as if the hadith file were missing/corrupt.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (_) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
  });

  // Regression: after a failed load the cubit carried on and emitted an empty
  // HadithLoaded page, hiding the error behind a blank list.
  test('a failed load ends in HadithError, not an empty list', () async {
    final cubit = HadithCubit();
    await expectLater(
      cubit.stream,
      emitsThrough(isA<HadithError>()),
    );
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, isA<HadithError>());
    await cubit.close();
  });
}
