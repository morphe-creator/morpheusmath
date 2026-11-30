// 초3~초6 과정 테스트에서 함께 쓰는 검사 모음(테스트 파일이 아니라 도구).
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

const Size kLandscape = Size(920, 414);

/// 연산학습소에 실제로 있는 레벨 ID(curriculum_progress_tree.dart 기준, 초등·연산).
final Set<String> kLegacyIds = {
  ...{for (var i = 1; i <= 20; i++) 'add_${i.toString().padLeft(2, '0')}'},
  ...{for (var i = 1; i <= 20; i++) 'sub_${i.toString().padLeft(2, '0')}'},
  ...{for (var i = 2; i <= 20; i++) 'mul_${i.toString().padLeft(2, '0')}'},
  ...{for (var i = 2; i <= 20; i++) 'div_${i.toString().padLeft(2, '0')}'},
  'div_adv_01', 'div_adv_02', 'div_adv_03', 'div_adv_04',
  ...{for (var i = 20; i <= 28; i++) 'E-ADD-$i'},
  ...{for (var i = 20; i <= 23; i++) 'E-SUB-$i'},
  ...{for (var i = 1; i <= 5; i++) 'E-ANG-0$i'},
  ...{for (var i = 1; i <= 11; i++) 'E-CIR-${i.toString().padLeft(2, '0')}'},
  ...{for (var i = 1; i <= 8; i++) 'E-DATA-0$i'},
  'E-DD-01', 'E-DD-02', 'E-DD-03', 'E-DIV-10', 'E-DM-01', 'E-DM-02', 'E-DM-03', 'E-CMP-01', 'E-SHP-01',
  ...{for (var i = 1; i <= 17; i++) 'E-EQ-${i.toString().padLeft(2, '0')}'},
  ...{for (var i = 1; i <= 20; i++) 'E-EX-${i.toString().padLeft(2, '0')}'},
  ...{for (var i = 1; i <= 6; i++) 'E-FD-0$i'},
  ...{for (var i = 1; i <= 7; i++) 'E-FM-0$i'},
  ...{for (var i = 1; i <= 16; i++) 'E-GEO-${i.toString().padLeft(2, '0')}'},
  ...{for (var i = 1; i <= 7; i++) 'E-INEQ-0$i'},
  'E-MIX-01', 'E-MIX-02', 'E-MIX-03', 'E-MUL-10', 'E-MUL-11', 'E-MUL-12',
  ...{for (var i = 1; i <= 8; i++) 'E-NUM-0$i'},
  'E-PAT-01', 'E-PAT-02',
  ...{for (var i = 1; i <= 14; i++) 'E-PCT-${i.toString().padLeft(2, '0')}'},
  ...{for (var i = 1; i <= 15; i++) 'E-QUAD-${i.toString().padLeft(2, '0')}'},
  ...{for (var i = 1; i <= 5; i++) 'E-RND-0$i'},
  ...{for (var i = 1; i <= 12; i++) 'E-RT-${i.toString().padLeft(2, '0')}'},
  ...{for (var i = 1; i <= 18; i++) 'E-SOL-${i.toString().padLeft(2, '0')}'},
  'E-SYM-01', 'E-SYM-02', 'E-SYM-03',
  ...{for (var i = 1; i <= 5; i++) 'E-TIME-0$i'},
  ...{for (var i = 1; i <= 10; i++) 'E-TRM-${i.toString().padLeft(2, '0')}'},
  ...{for (var i = 1; i <= 6; i++) 'E-UNIT-0$i'},
};

final RegExp _typeable = RegExp(r'^(\d{1,9}|\d+\.\d+|\d+/\d+)$');
final RegExp _badText = RegExp(r"null|NaN|Infinity|−-|--|  |\$|\{|\}|Instance of|'");

Future<void> setLandscape(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = kLandscape;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget elemTestApp(Widget home) => ProviderScope(child: MaterialApp(home: home));

String keyFor(String ch) => switch (ch) { '.' => 'dot', '/' => 'slash', _ => ch };

/// 과정 구조·생성기 검사.
void upperCourseTests(int grade, {required List<(String, int, String)> units}) {
  final course = ElemCourses.forGrade(grade)!;

  test('초$grade 단원 순서·학기·제목', () {
    expect([for (final u in course.units) (u.id, u.term, u.title)], units);
  });

  test('초$grade 트리 구조: 개념 화면 3~8쪽, 응용 트리 5단계, 성취기준 코드', () {
    final prefix = grade <= 4 ? '4수' : '6수';
    for (final u in course.units) {
      expect(u.grade, grade);
      expect(u.achievementCodes, isNotEmpty);
      for (final c in u.achievementCodes) {
        expect(c.startsWith(prefix), isTrue, reason: '${u.id} $c');
      }
      expect(u.applied.cycle, ElemCycle.applied);
      expect(u.applied.stages.length, 5, reason: u.applied.id);
      for (final t in u.trees) {
        expect(t.cycle, ElemCycle.foundation);
        expect(t.screens.length, inInclusiveRange(3, 8), reason: t.id);
        expect(t.stages, isNotEmpty, reason: t.id);
        for (final s in t.screens) {
          final c = s.check;
          if (c != null) {
            expect(c.answerIndex, lessThan(c.choices.length), reason: t.id);
            expect(c.choices.toSet().length, c.choices.length, reason: t.id);
          }
        }
      }
    }
  });

  test('초$grade 기존 레벨 연결은 실제 있는 레벨만', () {
    for (final u in course.units) {
      for (final t in u.allTrees) {
        for (final id in t.legacyLevelIds) {
          expect(kLegacyIds, contains(id), reason: '${t.id} → $id');
        }
      }
    }
  });

  test('초1~초$grade 단계 ID·유형 ID가 겹치지 않는다', () {
    final ids = <String>{}, types = <String>{};
    for (var g = 1; g <= grade; g++) {
      for (final u in ElemCourses.forGrade(g)!.units) {
        for (final t in u.allTrees) {
          for (final s in t.stages) {
            expect(ids.add(s.id), isTrue, reason: s.id);
            expect(types.add(s.typeId), isTrue, reason: s.typeId);
          }
        }
      }
    }
  });

  test('초$grade 생성기: 깔끔한 문장, 입력할 수 있는 답, 보기에 정답 포함', () {
    for (final u in course.units) {
      for (final t in u.allTrees) {
        for (final s in t.stages) {
          for (var seed = 0; seed < 12; seed++) {
            for (final p in s.buildSet(Random(seed), count: 30)) {
              final all = [p.prompt, p.answer, p.explanation, ...?p.choices].join(' | ');
              expect(_badText.hasMatch(all), isFalse, reason: '${s.id}: $all');
              expect(RegExp(r'(?<![\d)□])-\d').hasMatch(p.prompt + p.answer), isFalse, reason: '${s.id}: $all');
              if (p.isChoice) {
                expect(p.choices, contains(p.answer), reason: '${s.id}: $all');
                expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id}: $all');
                expect(p.choices!.length, greaterThanOrEqualTo(2), reason: '${s.id}: $all');
              } else {
                expect(_typeable.hasMatch(p.answer), isTrue, reason: '${s.id}: $all');
                if (p.answer.contains('.')) {
                  expect(p.answer.endsWith('0'), isFalse, reason: '${s.id}: ${p.answer}');
                }
                expect(p.isCorrect(p.answer), isTrue);
                expect(p.answer.length, lessThanOrEqualTo(p.inputLimit));
              }
            }
          }
        }
      }
    }
  });
}

/// 화면 검사: 과정 화면, 개념 화면, 그림, 숫자판 입력.
void upperScreenTests(int grade, {required List<Type> figureKinds, required List<String> keypadTreeIds}) {
  final course = ElemCourses.forGrade(grade)!;
  late ElemProgressStore store;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await ElemProgressStore.open();
  });

  testWidgets('초$grade 과정 화면: 대단원을 차례로 열어도 넘치지 않는다', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(ElemCourseScreen(grade: grade, store: store, enableSound: false)));
    await tester.pump();
    for (final u in course.units) {
      await openElemUnitSheet(tester, u.id);
      expect(tester.takeException(), isNull, reason: u.title);
      expect(find.byKey(ValueKey('elem-tree-${u.trees.first.id}')), findsOneWidget);
    }
  });

  testWidgets('초$grade 모든 개념 화면이 넘치지 않는다', (tester) async {
    await setLandscape(tester);
    for (final u in course.units) {
      for (final t in u.allTrees) {
        for (final list in [t.screens, t.examples]) {
          if (list.isEmpty) continue;
          await tester.pumpWidget(elemTestApp(ElemConceptScreen(key: UniqueKey(), title: t.title, screens: list)));
          final plan = list.map((sc) => sc.lessonPlan).whereType<ElemLessonPlan>().firstOrNull;
          if (plan != null && plan.steps.isNotEmpty) {
            expect(find.byKey(const ValueKey('elem-step-bar')), findsOneWidget, reason: t.id);
            for (var i = 0; i < plan.steps.length; i++) {
              await tester.tap(find.byKey(ValueKey('elem-step-chip-$i')));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: '${t.id} Step ${i + 1}');
            }
          } else {
            for (var i = 0; i < list.length; i++) {
              expect(tester.takeException(), isNull, reason: '${t.id} ${i + 1}쪽');
              if (i < list.length - 1) {
                await tester.tap(find.byKey(const ValueKey('elem-concept-next')));
                await tester.pumpAndSettle();
              }
            }
          }        }
      }
    }
  });

  testWidgets('초$grade 그림이 모두 오류 없이 그려진다', (tester) async {
    await setLandscape(tester);
    final figures = <ElemFigure>[];
    final r = Random(5);
    for (final u in course.units) {
      for (final t in u.allTrees) {
        for (final s in [...t.screens, ...t.examples]) {
          if (s.figure != null) figures.add(s.figure!);
        }
        for (final st in t.stages) {
          for (final p in st.buildSet(r).take(4)) {
            if (p.figure != null) figures.add(p.figure!);
          }
        }
      }
    }
    final kinds = figures.map((f) => f.runtimeType).toSet();
    for (final k in figureKinds) {
      expect(kinds, contains(k));
    }
    for (final f in figures) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: Center(child: SizedBox(width: 420, height: 300, child: ElemFigureView(f)))),
      ));
      expect(tester.takeException(), isNull, reason: f.runtimeType.toString());
    }
  });

  for (final treeId in keypadTreeIds) {
    testWidgets('초$grade $treeId: 숫자판(점·빗금 포함)으로 입력해 통과한다', (tester) async {
      await setLandscape(tester);
      final tree = course.units.expand((u) => u.allTrees).firstWhere((t) => t.id == treeId);
      final idx = tree.stages.indexWhere((s) => s.kind == ElemStageKind.compute || s.kind == ElemStageKind.applied);
      final stage = tree.stages[idx];
      final expected = stage.buildSet(Random(4));
      await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
        tree: tree,
        stageIndex: idx,
        random: Random(4),
        store: store,
        enableSound: false,
        questionCount: 10,
        autoAdvance: const Duration(milliseconds: 10),
      )));
      for (final p in expected) {
        if (p.isChoice) {
          final i = p.choices!.indexOf(p.answer);
          await tester.tap(find.byKey(ValueKey('elem-choice-$i')));
        } else {
          for (final ch in p.answer.split('')) {
            await tester.tap(find.byKey(ValueKey('elem-key-${keyFor(ch)}')));
            await tester.pump();
          }
          await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 20));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-verdict-passed')), findsOneWidget);
      expect(store.passed(stage.id), isTrue);
    });
  }
}

/// 트리 입장 화면에서 단원 노드를 보이게 한 뒤 시트를 연다.
/// 이미 시트가 열려 있으면 먼저 닫는다.
Future<void> openElemUnitSheet(WidgetTester tester, String unitId) async {
  final close = find.byKey(const ValueKey('elem-unit-sheet-close'));
  if (close.evaluate().isNotEmpty) {
    await tester.tap(close);
    await tester.pumpAndSettle();
  }
  final tile = find.byKey(ValueKey('elem-unit-$unitId'));
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}
