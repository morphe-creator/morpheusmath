// 초등 학습소 읽어주기(두 번 눌러 확정) · 등급 결과 화면 흐름 시험. 작은 가로 화면(800×360) 기준.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_grade_lines.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_grade_result_view.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Widget> _app(Widget c) async {
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    child: MaterialApp(home: c),
  );
}

Future<void> _screen(WidgetTester t, Size s) async {
  t.view.physicalSize = s;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// 보기만 나오는 단계(시험용 Random(3) 기준).
({ElemUnit unit, ElemTree tree, ElemStage stage}) _choiceStage(int grade) {
  for (final u in ElemCourses.forGrade(grade)!.units) {
    for (final t in u.trees) {
      for (final s in t.stages) {
        if (s.buildSet(Random(3), count: 10).every((p) => p.isChoice)) return (unit: u, tree: t, stage: s);
      }
    }
  }
  throw StateError('보기 단계 없음');
}

Widget _practice(({ElemUnit unit, ElemTree tree, ElemStage stage}) c, ElemProgressStore store) => ElemPracticeScreen(
      tree: c.tree,
      stageIndex: c.tree.stages.indexOf(c.stage),
      random: Random(3),
      store: store,
      enableSound: false,
      questionCount: 10,
      autoAdvance: const Duration(milliseconds: 10),
    );

void main() {
  const small = Size(800, 360);

  testWidgets('읽어주기 켬: 다른 보기로 바꾸면 그 보기를 두 번 눌러야 확정', (tester) async {
    await _screen(tester, small);
    final c = _choiceStage(3);
    SharedPreferences.setMockInitialValues({'elem_course_v1:read_aloud': true});
    final store = await ElemProgressStore.open();
    final p = c.stage.buildSet(Random(3), count: 10).first;
    await tester.pumpWidget(await _app(_practice(c, store)));
    await tester.pump();
    final a = p.choices!.indexOf(p.answer);
    final b = p.choices!.indexWhere((x) => x != p.answer);
    // 정답 한 번 → 오답 한 번(바꿈) → 정답 한 번: 아직 확정 아님.
    for (final i in [a, b, a]) {
      await tester.tap(find.byKey(ValueKey('elem-choice-$i')));
      await tester.pump();
      expect(find.byKey(const ValueKey('elem-feedback')), findsNothing);
      expect(find.byKey(const ValueKey('elem-choice-confirm-hint')), findsOneWidget);
    }
    // 같은 보기를 한 번 더 → 확정.
    await tester.tap(find.byKey(ValueKey('elem-choice-$a')));
    await tester.pump();
    expect(find.byKey(const ValueKey('elem-feedback')), findsOneWidget);
    // 끄면 바로 확정(다음 문제). 토글은 상단 사운드 설정 창 안에 있다.
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.byKey(const ValueKey('elem-sound-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-sound-read-aloud')));
    await tester.pumpAndSettle();
    expect(store.readAloud, isFalse);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('D 누적: 마지막 「다음」 연타에도 한 번만 세고, 2번째 D면 아랫단계 팝업(800×360)', (tester) async {
    await _screen(tester, small);
    final c = _choiceStage(3);
    SharedPreferences.setMockInitialValues({
      'elem_course_v1:read_aloud': true,
      'elem_course_v1:grade_d:${c.unit.id}': 1,
      'elem_course_v1:best:keep-me': 3,
    });
    final store = await ElemProgressStore.open();
    final expected = c.stage.buildSet(Random(3), count: 10);
    await tester.pumpWidget(await _app(_practice(c, store)));
    await tester.pump();
    for (final (n, p) in expected.indexed) {
      final wrong = p.choices!.indexWhere((x) => x != p.answer);
      await tester.tap(find.byKey(ValueKey('elem-choice-$wrong')));
      await tester.pump();
      await tester.tap(find.byKey(ValueKey('elem-choice-$wrong')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('elem-next')));
      if (n == expected.length - 1) {
        // 같은 프레임에 한 번 더(연타).
        await tester.tap(find.byKey(const ValueKey('elem-next')), warnIfMissed: false);
      }
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-grade-d')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-lower-dialog')), findsOneWidget);
    expect(store.gradeDCount(c.unit.id), 2);
    // 새 키 말고 다른 키는 그대로.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('elem_course_v1:best:keep-me'), 3);
    await tester.tap(find.byKey(const ValueKey('elem-lower-later')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('결과 애니메이션 중 다시 하기 · 목록으로(뒤로) 눌러도 오류 없음', (tester) async {
    await _screen(tester, small);
    final c = _choiceStage(3);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    final expected = c.stage.buildSet(Random(3), count: 10);

    Future<void> solveAll() async {
      for (final p in expected) {
        await tester.tap(find.byKey(ValueKey('elem-choice-${p.choices!.indexOf(p.answer)}')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pump(const Duration(milliseconds: 400)); // 애니메이션 도중
      expect(find.byKey(const ValueKey('elem-result')), findsOneWidget);
    }

    await tester.pumpWidget(await _app(Builder(
      builder: (ctx) => Scaffold(
        body: Center(
          child: TextButton(
            key: const ValueKey('open'),
            onPressed: () => Navigator.of(ctx).push(MaterialPageRoute<void>(builder: (_) => _practice(c, store))),
            child: const Text('열기'),
          ),
        ),
      ),
    )));
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();

    await solveAll();
    await tester.tap(find.byKey(const ValueKey('elem-result-retry')));
    await tester.pump();
    expect(find.byKey(const ValueKey('elem-result')), findsNothing);
    expect(find.byKey(const ValueKey('elem-choice-0')), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.byKey(const ValueKey('elem-result')), findsNothing);

    // 다시 하기 뒤에는 새 문제라 화면을 닫고 새로 연다(Random(3) 같은 문제).
    Navigator.of(tester.element(find.byKey(const ValueKey('elem-choice-0')))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    await solveAll();
    await tester.tap(find.byKey(const ValueKey('elem-result-list')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('open')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(800, 360), Size(720, 320)]) {
    for (final g in ElemGrade.values) {
      testWidgets('결과 화면 ${g.name.toUpperCase()} · ${size.width.toInt()}×${size.height.toInt()} 넘침 없음', (tester) async {
        await _screen(tester, size);
        final longest = [...ElemGradeLines.byGrade[g]!, ...ElemGradeLines.lowerAdvice, ...ElemGradeLines.noLowerAdvice]
            .reduce((a, b) => a.length >= b.length ? a : b)
            .replaceAll('{lower}', '6학년 직육면체의 부피와 겉넓이');
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: ElemGradeResultView(
              grade: g,
              line: longest,
              total: 10,
              correct: 7,
              averageSeconds: 123.4,
              limitSeconds: 60,
              verdict: const Text('아쉬워요, 다시 도전!'),
              passRule: '통과 기준: 10문제 중 8개 이상, 평균 60초 이내',
              footer: const Text('문제 수 10'),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        expect(find.byKey(ValueKey('elem-grade-${g.name}')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
