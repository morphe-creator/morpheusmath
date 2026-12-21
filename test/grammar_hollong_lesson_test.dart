import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/lessons/grammar_lesson_registry.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_lesson_spec.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_concept_board.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_concept_lesson_screen.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_lesson_plan.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('영문법 호롱이 수업 데이터', () {
    test('파일럿 단원은 4개 이상이고 모두 검사를 통과한다', () {
      expect(grammarHollongLessons.length, greaterThanOrEqualTo(4));
      for (final lesson in grammarHollongLessons) {
        expect(grammarLessonIssues(lesson), isEmpty, reason: lesson.levelId);
      }
    });

    test('등록 단원은 문법 지도에 있는 개념 노드이고 영작 연습으로 이어진다', () {
      for (final lesson in grammarHollongLessons) {
        final level = grammarBasicUnit1Levels.where((l) => l.id == lesson.levelId);
        expect(level, hasLength(1), reason: lesson.levelId);
        expect(level.single.isTheory, isTrue);
        final next = grammarPracticeAfter(lesson.levelId);
        expect(next, isNotNull, reason: lesson.levelId);
        expect(next!.isPractice, isTrue);
      }
      expect(hasGrammarLesson('E-GR-B-00-T'), isTrue);
      expect(hasGrammarLesson('E-GR-B-15-T'), isFalse);
    });

    test('개념 대화는 인트로 + 장면별 보드 페이지로 바뀐다', () {
      final lesson = grammarLessonFor('E-GR-B-00-T')!;
      final plan = grammarLessonPlan(lesson);
      expect(plan.steps.first.type, ElemPageTypes.intro);
      expect(plan.steps.first.fields['question'], lesson.why);
      expect(plan.steps.length, lesson.scenes.length + 1);
      for (final step in plan.steps.skip(1)) {
        expect(step.type, kGrammarBoardPage);
      }
      final asks = plan.steps.expand((s) => s.beats).where((b) => b.prompt != null).toList();
      expect(asks, isNotEmpty);
      for (final beat in asks) {
        expect(beat.prompt!.choices, contains(beat.prompt!.answer));
      }
    });

    test('개념 O/X · 객관식은 공용 문항으로 정답이 그대로 옮겨진다', () {
      for (final lesson in grammarHollongLessons) {
        final ox = grammarOxItems(lesson);
        expect(ox.length, lesson.oxQuiz.length);
        for (final (i, item) in ox.indexed) {
          expect(item.isTrue, lesson.oxQuiz[i].truth, reason: item.id);
          expect(item.asksWhichPart, isFalse);
        }
        final mc = grammarChoiceItems(lesson);
        for (final (i, item) in mc.indexed) {
          expect(item.correctOption, lesson.choiceQuiz[i].correctIndex);
          expect(item.options, lesson.choiceQuiz[i].options);
        }
      }
    });

    test('강조 조각은 예문 안에서 겹치지 않게 표시된다', () {
      final spans = grammarHighlightSpans('I like apples.', const ['I', 'like', 'apples']);
      expect(spans.map((s) => s.text).join(), 'I like apples.');
      expect(spans.where((s) => s.style != null).map((s) => s.text), ['I', 'like', 'apples']);
    });
  });

  group('영문법 호롱이 화면', () {
    testWidgets('왼쪽 보드는 나온 대사까지의 칸만 보여 준다', (tester) async {
      final scene = grammarLessonFor('E-GR-B-02-T')!.scenes.first;
      Future<void> pump(int beat) => tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SizedBox(
                  width: 520,
                  height: 700,
                  child: GrammarConceptBoard(key: ValueKey(beat), scene: scene, beatIndex: beat),
                ),
              ),
            ),
          );
      await pump(0);
      await tester.pumpAndSettle();
      expect(find.text('기억할 개념'), findsOneWidget);
      expect(find.text('1형식 = 주어(S) + 동사(V)'), findsNothing);
      await pump(1);
      await tester.pumpAndSettle();
      expect(find.text('1형식 = 주어(S) + 동사(V)'), findsOneWidget);
    });

    testWidgets('개념 O/X 는 공용 O/X 화면에서 열린다', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final lesson = grammarLessonFor('E-GR-B-01-T')!;
      await tester.pumpWidget(
        MaterialApp(
          home: AssessmentScreen(
            unit: '영문법 · ${lesson.title}',
            mode: AssessmentMode.ox,
            items: grammarOxItems(lesson),
            subjectAccent: kGrammarAccent,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining(lesson.oxQuiz.first.prompt), findsWidgets);
    });
  });
}
