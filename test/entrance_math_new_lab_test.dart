import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_math_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_new_lab_math_adapter.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_new_lab_math_quiz_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_open.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_high_subject.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';

const _elementary = [
  LearnerGradeChoice.e1,
  LearnerGradeChoice.e2,
  LearnerGradeChoice.e3,
  LearnerGradeChoice.e4,
  LearnerGradeChoice.e5,
  LearnerGradeChoice.e6,
];
const _middle = [
  LearnerGradeChoice.m1,
  LearnerGradeChoice.m2,
  LearnerGradeChoice.m3,
];
const _high = [
  LearnerGradeChoice.h1,
  LearnerGradeChoice.h2,
  LearnerGradeChoice.h3,
];

/// 새 학습소에서 출제하는 (학년, 학기) 묶음. 초등은 학기 없음(학년 전체), 중등은 1 · 2학기.
List<(LearnerGradeChoice, int?)> get _covered => [
  for (final g in _elementary) (g, null),
  for (final g in _middle) ...[(g, 1), (g, 2)],
];

final _figureWords = RegExp(
  r'그림|(그래프|표|도형|수직선|좌표평면)(을|를)\s*보고|(다음|아래|위|오른쪽|왼쪽)\s*(의\s*)?(도형|그래프|표|수직선|좌표평면)',
);

void _expectValidPaper(
  List<EntranceMathSessionItem> items, {
  required LearnerGradeChoice grade,
  required int? semester,
  required int count,
  bool applied = false,
}) {
  final label = '${grade.name}/${semester ?? '-'}${applied ? '/applied' : ''}';
  expect(items.length, capEntranceMathQuestionCount(count), reason: label);
  expect(items.length, inInclusiveRange(10, 20), reason: label);
  final prompts = <String>{};
  for (final item in items) {
    expect(item.isNewLab, isTrue, reason: label);
    expect(item.question.trim(), isNotEmpty, reason: label);
    expect(item.answer.trim(), isNotEmpty, reason: label);
    // 학생에게 보이는 제목에는 내부 코드가 없다.
    expect(item.titleKo, isNot(contains('elab')), reason: label);
    expect(item.titleKo.trim(), isNotEmpty, reason: label);
    final lab = parseEntranceNewLabLevelId(item.levelId);
    expect(lab, isNotNull, reason: '$label ${item.levelId}');
    expect(lab!.grade, entranceNewLabGradeOf(grade), reason: label);
    expect(lab.unit.title, item.titleKo, reason: label);
    if (semester != null) expect(lab.unit.term, semester, reason: label);
    // 저장한 단계 · 씨앗으로 같은 문항(그림 포함)을 다시 만든다.
    final p = entranceNewLabProblemOf(item);
    expect(p, isNotNull, reason: '$label ${item.newLabStageId}');
    expect(entranceNewLabProblemUsable(p!), isTrue, reason: label);
    expect(p.isOx, isFalse, reason: label);
    // 그림을 가리키는 문항은 반드시 그림이 있다.
    if (_figureWords.hasMatch(p.prompt)) {
      expect(
        p.figure != null || p.choiceFigures != null,
        isTrue,
        reason: '$label 그림 없음: ${p.prompt}',
      );
    }
    if (p.isChoice) {
      expect(p.choices, contains(p.answer), reason: label);
      expect(
        gradeEntranceNewLabAnswer(
          problem: p,
          grade: lab.grade,
          input: p.answer,
        ),
        isTrue,
        reason: label,
      );
    } else {
      expect(
        gradeEntranceNewLabAnswer(
          problem: p,
          grade: lab.grade,
          input: p.answer,
        ),
        isTrue,
        reason: '$label ${p.answer}',
      );
    }
    expect(
      gradeEntranceNewLabAnswer(problem: p, grade: lab.grade, input: ''),
      isFalse,
    );
    final ref = entranceNewLabStageRef(lab.grade, item.newLabStageId!)!;
    expect(ref.unit.id, lab.unit.id, reason: label);
    if (applied) {
      expect(ref.tree.id, lab.unit.applied.id, reason: '$label 승급은 응용·심화 단계');
    } else {
      expect(
        ref.stage.kind,
        isNot(anyOf(ElemStageKind.recall, ElemStageKind.conceptCheck)),
        reason: label,
      );
    }
    prompts.add(p.key);
  }
  expect(prompts.length, items.length, reason: '$label 같은 문항이 두 번 나오지 않는다');
}

void main() {
  group('새 학습소 연결 범위', () {
    test('초1~고2는 새 학습소, 고3은 선택 과목이 있어야 출제', () {
      for (final (g, sem) in _covered) {
        expect(
          entranceUsesNewLab(grade: g, semester: sem),
          isTrue,
          reason: '${g.name}/$sem',
        );
        expect(ElemCourses.forGrade(entranceNewLabGradeOf(g)!), isNotNull);
      }
      for (final g in _middle) {
        expect(entranceUsesNewLab(grade: g), isTrue);
      }
      expect(
        entranceUsesNewLab(grade: LearnerGradeChoice.h1, semester: 1),
        isTrue,
      );
      expect(entranceUsesNewLab(grade: LearnerGradeChoice.h2), isTrue);
      for (final g in [LearnerGradeChoice.h3, LearnerGradeChoice.none]) {
        for (final sem in [null, 1, 2]) {
          expect(
            entranceUsesNewLab(grade: g, semester: sem),
            isFalse,
            reason: '${g.name}/$sem',
          );
          expect(
            selectEntranceNewLabItems(
              grade: g,
              semester: sem,
              questionCount: 15,
              random: Random(1),
            ),
            isEmpty,
          );
        }
      }
    });

    test('고등 범위는 각각 별도 시험지를 만들며 정보 수학을 포함하지 않는다', () {
      final scopes = <(LearnerGradeChoice, ElemHighSubject?)>[
        (LearnerGradeChoice.h1, null),
        (LearnerGradeChoice.h2, null),
        (LearnerGradeChoice.h2, ElemHighSubject.calculus1),
        (LearnerGradeChoice.h3, ElemHighSubject.calculus2),
        (LearnerGradeChoice.h3, ElemHighSubject.probability),
        (LearnerGradeChoice.h3, ElemHighSubject.geometry),
      ];
      for (final (grade, subject) in scopes) {
        for (final seed in [1, 7, 2026]) {
          final items = selectEntranceNewLabItems(
            grade: grade,
            subject: subject,
            questionCount: 20,
            random: Random(seed),
          );
          _expectValidPaper(items, grade: grade, semester: null, count: 20);
          final allowed = entranceNewLabUnitsFor(
            grade: grade,
            subject: subject,
          );
          expect(
            items
                .map((i) => parseEntranceNewLabLevelId(i.levelId)!.unit.id)
                .toSet(),
            allowed.map((unit) => unit.id).toSet(),
          );
          for (final item in items) {
            expect(item.levelId, isNot(contains('h3-ai-')));
            expect(item.levelId, isNot(contains('h1-matrix')));
            expect(item.question, isNot(contains('역함수')));
            expect(entranceHighMathSubjectOfLevel(item.levelId), subject);
          }
        }
      }
    });

    test('고2 학기 구분을 보존한다: 1학기 대수, 2학기 미적분Ⅰ', () {
      for (final (semester, label) in [(1, '대수'), (2, '미적분Ⅰ')]) {
        final items = selectEntranceNewLabItems(
          grade: LearnerGradeChoice.h2,
          semester: semester,
          questionCount: 15,
          random: Random(8),
        );
        _expectValidPaper(
          items,
          grade: LearnerGradeChoice.h2,
          semester: semester,
          count: 15,
        );
        expect(
          items
              .map((i) => entranceHighMathScopeLabelOfLevel(i.levelId))
              .toSet(),
          {label},
        );
      }
    });

    test('기존 math_training 트리는 저장된 구버전과 호환된다', () {
      for (final g in _high) {
        final units = selectEntranceMathUnits(
          grade: g,
          semester: 1,
          questionCount: 15,
          random: Random(3),
        );
        expect(units, isNotEmpty, reason: g.name);
        for (final u in units) {
          expect(isEntranceNewLabLevelId(u.levelId), isFalse);
        }
      }
    });
  });

  group('새 학습소 출제', () {
    test('진단: 학년(+학기)마다 10~20문항, 빈 문항 · 그림 빠진 문항 없음', () {
      for (final (g, sem) in _covered) {
        for (final count in [12, 15, 20]) {
          for (final seed in [1, 7, 2026]) {
            final items = selectEntranceNewLabItems(
              grade: g,
              semester: sem,
              questionCount: count,
              random: Random(seed * 31 + count),
            );
            _expectValidPaper(items, grade: g, semester: sem, count: count);
          }
        }
      }
    });

    test('진단은 그 범위 대단원에 고르게 퍼진다', () {
      final items = selectEntranceNewLabItems(
        grade: LearnerGradeChoice.m2,
        semester: 2,
        questionCount: 15,
        random: Random(5),
      );
      final units = {for (final i in items) i.levelId};
      expect(
        units.length,
        entranceNewLabUnitsFor(
          grade: LearnerGradeChoice.m2,
          semester: 2,
        ).length,
      );
      final e3 = selectEntranceNewLabItems(
        grade: LearnerGradeChoice.e3,
        questionCount: 12,
        random: Random(9),
      );
      expect({for (final i in e3) i.levelId}.length, 12);
    });

    test('승급(applied: true)은 대단원 응용·심화 단계에서 20문항', () {
      for (final (g, sem) in _covered) {
        final items = selectEntranceNewLabItems(
          grade: g,
          semester: sem,
          questionCount: EntrancePromotion.questionCount,
          random: Random(11),
          applied: true,
        );
        _expectValidPaper(
          items,
          grade: g,
          semester: sem,
          count: EntrancePromotion.questionCount,
          applied: true,
        );
      }
    });
  });

  group('저장 · 채점 · 통지표', () {
    test('JSON 왕복 뒤에도 같은 문항으로 복원되고, 구형 문항 JSON은 그대로 읽힌다', () {
      final items = selectEntranceNewLabItems(
        grade: LearnerGradeChoice.m3,
        semester: 2,
        questionCount: 15,
        random: Random(4),
      );
      for (final item in items) {
        final raw = jsonDecode(
          jsonEncode(
            item.withAttempt(userAnswer: '1', correct: false).toJson(),
          ),
        );
        final back = EntranceMathSessionItem.fromJson(raw)!;
        expect(back.isNewLab, isTrue);
        expect(back.newLabStageId, item.newLabStageId);
        expect(back.correct, isFalse);
        final a = entranceNewLabProblemOf(item)!;
        final b = entranceNewLabProblemOf(back)!;
        expect(b.key, a.key);
        expect(b.figure == null, a.figure == null);
      }
      final old = EntranceMathSessionItem.fromJson({
        'levelId': 'M-PR-01',
        'question': '1+1',
        'answer': '2',
      })!;
      expect(old.isNewLab, isFalse);
      expect(old.toJson().containsKey('newLabStageId'), isFalse);
      expect(entranceNewLabProblemOf(old), isNull);
      // 원고가 바뀌어 글이 달라진 저장 문항은 복원하지 않는다(새 시험지로 교체).
      final changed = EntranceMathSessionItem.fromJson({
        ...items.first.toJson(),
        'question': '바뀐 문제',
      })!;
      expect(entranceNewLabProblemOf(changed), isNull);
    });

    test('분수 답은 학습소와 같은 규칙으로 채점한다', () {
      const p = ElemProblem(
        prompt: '1/4 + 1/4 = ?',
        answer: '1/2',
        explanation: '',
      );
      expect(
        gradeEntranceNewLabAnswer(problem: p, grade: 3, input: '2/4'),
        isTrue,
      );
      expect(
        gradeEntranceNewLabAnswer(problem: p, grade: 7, input: '2/4'),
        isFalse,
      );
      expect(
        gradeEntranceNewLabAnswer(problem: p, grade: 7, input: '1/2'),
        isTrue,
      );
      const d = ElemProblem(prompt: '0.5 = ?', answer: '0.5', explanation: '');
      expect(
        gradeEntranceNewLabAnswer(problem: d, grade: 5, input: '0.50'),
        isTrue,
      );
    });

    test('채점 결과의 단원 ID는 실제 새 학습소 대단원을 가리키고, 첫 미션은 틀린 단원', () {
      final items = selectEntranceNewLabItems(
        grade: LearnerGradeChoice.m1,
        semester: 1,
        questionCount: 15,
        random: Random(8),
      );
      final answered = [
        for (var i = 0; i < items.length; i++)
          items[i].withAttempt(
            userAnswer: switch (i) {
              1 => '', // 건너뛴 문항은 오답·보완 단원으로 집계하지 않는다.
              2 => '${items[i].answer}0',
              _ => items[i].answer,
            },
            correct: i > 2 || i == 0,
          ),
      ];
      final r = scoreEntranceMathPaper(
        items: answered,
        stampedGrade: LearnerGradeChoice.m1,
      );
      expect(r.firstMissionLevelId, items[2].levelId);
      final lab = parseEntranceNewLabLevelId(r.firstMissionLevelId!)!;
      expect(lab.grade, 7);
      expect(
        ElemCourses.forGrade(7)!.units.map((u) => u.id),
        contains(lab.unit.id),
      );
      expect(entranceNewLabTitleOf(r.firstMissionLevelId!), lab.unit.title);
      expect(r.weakItemScores.single.titleKo, lab.unit.title);
      expect(parseEntranceNewLabLevelId('elab:7:없는-단원'), isNull);
      expect(parseEntranceNewLabLevelId('elab:12:h3-x'), isNull);
    });
  });

  group('화면', () {
    Future<ProviderContainer> pumpHost(WidgetTester tester, Widget home) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(home: home),
        ),
      );
      await tester.pump();
      return container;
    }

    for (final (g, sem) in [
      (LearnerGradeChoice.e1, null),
      (LearnerGradeChoice.e3, null),
      (LearnerGradeChoice.e6, null),
      (LearnerGradeChoice.m1, 2),
      (LearnerGradeChoice.m2, 2),
      (LearnerGradeChoice.m3, 1),
      (LearnerGradeChoice.m3, 2),
    ]) {
      testWidgets('${g.name}/${sem ?? '-'} 시험지: 모든 문항이 그림과 함께 그려지고 끝까지 풀린다', (
        tester,
      ) async {
        final items = selectEntranceNewLabItems(
          grade: g,
          semester: sem,
          questionCount: 15,
          random: Random(21),
        );
        final problems = [for (final i in items) entranceNewLabProblemOf(i)!];
        List<ProblemAttempt>? result;
        final progress = <int>[];
        await pumpHost(
          tester,
          Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: FilledButton(
                  key: const ValueKey('open'),
                  onPressed: () async {
                    result = await Navigator.of(ctx).push<List<ProblemAttempt>>(
                      MaterialPageRoute(
                        builder: (_) => EntranceNewLabMathQuizScreen(
                          items: items,
                          problems: problems,
                          title: '수학 입학 진단',
                          enableSound: false,
                          onProgress: (p) => progress.add(p.nextIndex),
                        ),
                      ),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byKey(const ValueKey('open')));
        await tester.pumpAndSettle();
        for (var i = 0; i < items.length; i++) {
          expect(
            find.byKey(const ValueKey('entrance-newlab-quiz')),
            findsOneWidget,
          );
          final p = problems[i];
          if (p.figure != null || p.choiceFigures != null) {
            expect(
              find.byType(ElemFigureView),
              findsWidgets,
              reason: '${i + 1}번 그림',
            );
          }
          if (i.isEven) {
            // 정답으로 풀기(보기면 정답 보기, 아니면 숫자판 대신 바로 제출 경로를 쓰지 않고 모르겠어요).
            if (p.isChoice) {
              final at = p.choices!.indexOf(p.answer);
              final btn = find.byKey(ValueKey('elem-choice-$at'));
              await tester.ensureVisible(btn);
              await tester.tap(btn);
              await tester.pump(const Duration(seconds: 1));
              await tester.pumpAndSettle();
              continue;
            }
          }
          await tester.tap(find.byKey(const ValueKey('entrance-newlab-skip')));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('entrance-newlab-feedback')),
            findsOneWidget,
          );
          await tester.tap(find.byKey(const ValueKey('entrance-newlab-next')));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
        expect(result, isNotNull);
        expect(result!.length, items.length);
        expect({for (final a in result!) a.problemIndex}.length, items.length);
        expect(progress.last, items.length);
        for (final a in result!) {
          final p = problems[a.problemIndex];
          if (a.userAnswer.isNotEmpty)
            expect(a.isCorrect, isTrue, reason: p.prompt);
        }
      });
    }

    testWidgets('숫자판 · 분수 입력판으로 친 답을 학습소 규칙으로 채점한다', (tester) async {
      EntranceMathSessionItem? findItem(bool Function(ElemProblem p) want) {
        for (final (g, sem) in _covered) {
          for (var seed = 0; seed < 40; seed++) {
            for (final i in selectEntranceNewLabItems(
              grade: g,
              semester: sem,
              questionCount: 20,
              random: Random(seed),
            )) {
              final p = entranceNewLabProblemOf(i)!;
              if (want(p)) return i;
            }
          }
        }
        return null;
      }

      final whole = findItem(
        (p) => !p.isChoice && RegExp(r'^\d{1,4}$').hasMatch(p.answer),
      )!;
      final frac = findItem(
        (p) => p.isFraction && RegExp(r'^\d{1,3}/\d{1,3}$').hasMatch(p.answer),
      )!;
      for (final item in [whole, frac]) {
        final p = entranceNewLabProblemOf(item)!;
        List<ProblemAttempt>? result;
        await pumpHost(
          tester,
          Builder(
            builder: (ctx) => FilledButton(
              key: const ValueKey('open'),
              onPressed: () async {
                result = await Navigator.of(ctx).push<List<ProblemAttempt>>(
                  MaterialPageRoute(
                    builder: (_) => EntranceNewLabMathQuizScreen(
                      items: [item],
                      problems: [p],
                      title: '수학 입학 진단',
                      enableSound: false,
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        );
        await tester.tap(find.byKey(const ValueKey('open')));
        await tester.pumpAndSettle();
        Future<void> key(String k) async {
          await tester.tap(
            find.byKey(ValueKey('elem-key-${k == '/' ? 'slash' : k}')),
          );
          await tester.pump();
        }

        if (p.isFraction) {
          final parts = p.answer.split('/');
          for (final c in parts[0].split('')) {
            await key(c);
          }
          await key('/');
          for (final c in parts[1].split('')) {
            await key(c);
          }
        } else {
          for (final c in p.answer.split('')) {
            await key(c);
          }
        }
        await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(result, isNotNull, reason: p.prompt);
        expect(
          result!.single.isCorrect,
          isTrue,
          reason: '${p.prompt} = ${p.answer}',
        );
        expect(result!.single.userAnswer, p.answer);
      }
    });

    testWidgets('통지표 단원 ID(elab:…)는 새 학습소 코스 화면의 그 대단원을 연다', (tester) async {
      final unit = ElemCourses.forGrade(8)!.unitsForTerm(2).first;
      final id = entranceNewLabLevelId(8, unit.id);
      var opened = false;
      await pumpHost(
        tester,
        Builder(
          builder: (ctx) => Scaffold(
            body: FilledButton(
              key: const ValueKey('go'),
              onPressed: () => opened = tryOpenEntranceUnit(ctx, id),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('go')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(opened, isTrue);
      final screen = tester.widget<ElemCourseScreen>(
        find.byType(ElemCourseScreen),
      );
      expect(screen.grade, 8);
      expect(screen.initialUnitId, unit.id);
    });

    testWidgets('고등 통지표는 선택 과목의 실제 대단원을 연다', (tester) async {
      const id = 'elab:12:h3-prob';
      var opened = false;
      await pumpHost(
        tester,
        Builder(
          builder: (ctx) => Scaffold(
            body: FilledButton(
              onPressed: () => opened = tryOpenEntranceUnit(ctx, id),
              child: const Text('과목 열기'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('과목 열기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(opened, isTrue);
      final screen = tester.widget<ElemCourseScreen>(
        find.byType(ElemCourseScreen),
      );
      expect(screen.grade, 12);
      expect(screen.subject, ElemHighSubject.probability);
      expect(screen.initialUnitId, 'h3-prob');
    });

    testWidgets('없는 새 학습소 단원 ID는 열지 않는다', (tester) async {
      var opened = true;
      await pumpHost(
        tester,
        Builder(
          builder: (ctx) => FilledButton(
            key: const ValueKey('go'),
            onPressed: () => opened = tryOpenEntranceUnit(ctx, 'elab:8:없는-단원'),
            child: const Text('go'),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('go')));
      await tester.pump();
      expect(opened, isFalse);
      expect(find.byType(ElemCourseScreen), findsNothing);
    });
  });
}
