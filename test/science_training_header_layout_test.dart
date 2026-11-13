import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/presentation/science_training_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 과학학습소 상단: 개념별/학년별 전환 버튼이 칩과 같은 줄 오른쪽에 있고,
/// 좁은 폭에서도 넘치지 않는다.
void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Future<void> pump(
    WidgetTester tester,
    Size size, {
    ScienceCampus campus = ScienceCampus.learning,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => ScienceTrainingScreen(campus: campus),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  for (final size in [const Size(360, 800), const Size(320, 640)]) {
    testWidgets('$size 개념별 보기: 전환 버튼이 칩 줄 오른쪽에 있고 넘치지 않는다', (tester) async {
      await pump(tester, size);
      expect(tester.takeException(), isNull);
      final chip = tester.getRect(find.text('전체 개념'));
      final concept = tester.getRect(find.text('개념별'));
      final grade = tester.getRect(find.text('학년별'));
      expect((chip.center.dy - concept.center.dy).abs(), lessThan(2));
      expect((grade.center.dy - concept.center.dy).abs(), lessThan(2));
      expect(concept.left, greaterThan(chip.right));
      expect(grade.right, lessThanOrEqualTo(size.width));
      // 예전의 긴 한 줄 버튼 글자는 없다.
      expect(find.text('개념별 보기'), findsNothing);
      expect(find.text('학년별 보기'), findsNothing);
    });

    testWidgets('$size 학년별 보기: 학년 칩과 같은 줄, 전환 후 위치 그대로', (tester) async {
      await pump(tester, size);
      final before = tester.getRect(find.text('학년별'));
      await tester.tap(find.text('학년별'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      final all = tester.getRect(find.text('전체 학년'));
      final after = tester.getRect(find.text('학년별'));
      expect((all.center.dy - after.center.dy).abs(), lessThan(2));
      expect(after.center, before.center);
      expect(find.text('중1'), findsOneWidget);
      expect(find.text('중2'), findsOneWidget);
      await tester.tap(find.text('중1'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      // 개념별로 돌아와도 같은 자리.
      await tester.tap(find.text('개념별'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('전체 개념'), findsOneWidget);
      expect(tester.getRect(find.text('개념별')).center.dy, after.center.dy);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('과학실험소에는 전환 버튼이 없고 물리·화학 칩만 있다', (tester) async {
    await pump(tester, const Size(360, 800), campus: ScienceCampus.lab);
    expect(tester.takeException(), isNull);
    expect(find.text('개념별'), findsNothing);
    expect(find.text('학년별'), findsNothing);
    expect(find.text('물리'), findsOneWidget);
    expect(find.text('화학'), findsOneWidget);
    expect(find.textContaining('모든 실험 무료'), findsOneWidget);
    expect(find.text('무료'), findsWidgets);
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
  });
}
