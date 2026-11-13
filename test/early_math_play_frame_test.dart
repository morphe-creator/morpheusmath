import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_compare_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_counting_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_number_play_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_play_frame.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_shape_play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('휴대폰 가로는 문제 배율을 1로 둔다', () {
    final frame = EarlyMathPlayFrame.of(
      const BoxConstraints.tightFor(width: 844, height: 390),
    );
    expect(frame.tablet, isFalse);
    expect(frame.scale, 1);
    expect(frame.sideBySide, isFalse);
    expect(frame.px(150), 150);
    expect(frame.gutter, 52);
  });

  test('세로가 짧은 넓은 화면도 휴대폰 크기를 유지한다', () {
    final frame = EarlyMathPlayFrame.of(
      const BoxConstraints.tightFor(width: 1400, height: 420),
    );
    expect(frame.tablet, isFalse);
    expect(frame.scale, 1);
    expect(frame.px(62), 62);
  });

  test('태블릿 가로는 짧은 변 비율로 문제를 키운다', () {
    final frame = EarlyMathPlayFrame.of(
      const BoxConstraints.tightFor(width: 1280, height: 800),
    );
    expect(frame.tablet, isTrue);
    expect(frame.sideBySide, isTrue);
    expect(frame.scale, closeTo(800 / EarlyMathPlayFrame.phoneShortest, 0.001));
    expect(frame.px(150), greaterThan(280));
  });

  test('아주 큰 화면은 배율 상한에서 멈춘다', () {
    final frame = EarlyMathPlayFrame.of(
      const BoxConstraints.tightFor(width: 1800, height: 1400),
    );
    expect(frame.scale, EarlyMathPlayFrame.maxScale);
    expect(frame.px(150), 150 * EarlyMathPlayFrame.maxScale);
  });

  test('앱바 글자 배율은 안내 글자 크기에 반영된다', () {
    final normal = EarlyMathPlayFrame.of(
      const BoxConstraints.tightFor(width: 844, height: 390),
    );
    final enlarged = EarlyMathPlayFrame.of(
      const BoxConstraints.tightFor(width: 844, height: 390),
      fontScale: 1.2,
    );
    expect(enlarged.text(20), closeTo(normal.text(20) * 1.2, 0.001));
  });

  testWidgets('태블릿 문제 칸이 휴대폰보다 크게 나온다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Future<void> open(Size size, Widget screen) async {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(ProviderScope(child: MaterialApp(home: screen)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    // 세로 540이면 앱 바를 뺀 놀이 영역이 520 미만이라 휴대폰 배율이다.
    const phone = Size(900, 540);
    const tablet = Size(1280, 800);

    await open(phone, const EarlyMathNumberPlayScreen());
    final phoneTile = tester
        .getSize(find.byKey(const Key('early-math-number-tile')))
        .width;

    await open(tablet, const EarlyMathNumberPlayScreen());
    final tabletTile = tester
        .getSize(find.byKey(const Key('early-math-number-tile')))
        .width;

    expect(phoneTile, closeTo(150, 1));
    expect(tabletTile, greaterThan(phoneTile * 1.7));

    await open(phone, const EarlyMathShapePlayScreen());
    final phoneScene = tester.getSize(
      find.byKey(const Key('early-math-shape-scene')),
    );

    await open(tablet, const EarlyMathShapePlayScreen());
    final tabletScene = tester.getSize(
      find.byKey(const Key('early-math-shape-scene')),
    );

    expect(phoneScene.width, closeTo(240, 1));
    expect(phoneScene.height, closeTo(130, 1));
    // 태블릿에서는 문제와 보기를 나누므로, 장면은 그 칸의 비율로 커진다.
    expect(tabletScene.width, greaterThan(phoneScene.width * 1.5));
    expect(tabletScene.height, greaterThan(phoneScene.height * 1.5));

    await open(phone, const EarlyMathCountingScreen());
    final phoneToken = tester
        .getSize(find.byKey(const Key('early-math-count-token')))
        .width;

    await open(tablet, const EarlyMathCountingScreen());
    final tabletToken = tester
        .getSize(find.byKey(const Key('early-math-count-token')))
        .width;

    expect(phoneToken, closeTo(62, 1));
    expect(tabletToken, greaterThan(phoneToken * 1.5));

    await open(phone, const EarlyMathCompareScreen());
    await tester.pump();
    final phoneMark = tester
        .widget<Text>(find.byKey(const Key('early-math-compare-mark-왼쪽')))
        .style!
        .fontSize!;

    await open(tablet, const EarlyMathCompareScreen());
    await tester.pump();
    final tabletMark = tester
        .widget<Text>(find.byKey(const Key('early-math-compare-mark-왼쪽')))
        .style!
        .fontSize!;

    expect(phoneMark, closeTo(27, 0.5));
    expect(tabletMark, greaterThan(phoneMark * 1.5));
    expect(tester.takeException(), isNull);
  });
}
