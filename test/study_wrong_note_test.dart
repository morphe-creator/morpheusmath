import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/study_wrong_note.dart';
import 'package:morpheusmath/features/english/data/english_exam_wrong_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_wrong_repository.dart';
import 'package:morpheusmath/core/widgets/study_wrong_note_button.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:morpheusmath/templates/mock_exam/mock_exam.dart';
import 'package:shared_preferences/shared_preferences.dart';

const question = {
  'id': 'Q1',
  'prompt': '옳은 설명은?',
  'unit': '1단원',
  'options': ['가', '나'],
  'answer': 1,
  'explanation': '정답은 나예요.',
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'subject and account isolation, dedup, reset and three consecutive answers',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final store = StudyWrongNoteStore(prefs, 'student-a');
      await store.wrong('science', question);
      await store.wrong('science', question);
      expect(store.pending('science'), hasLength(1));
      expect(store.pending('social'), isEmpty);
      expect(
        StudyWrongNoteStore(prefs, 'student-b').pending('science'),
        isEmpty,
      );
      expect(await store.review('science', 'Q1', correct: true), 1);
      expect(await store.review('science', 'Q1', correct: true), 2);
      expect(await store.review('science', 'Q1', correct: false), 0);
      await store.review('science', 'Q1', correct: true);
      await store.wrong('science', question);
      expect(store.pending('science').single['streak'], 0);
      for (var i = 1; i <= 3; i++) {
        final reopened = StudyWrongNoteStore(prefs, 'student-a');
        expect(await reopened.review('science', 'Q1', correct: true), i);
      }
      expect(store.pending('science'), isEmpty);
      await store.wrong('science', question);
      expect(store.pending('science').single['streak'], 0);
    },
  );

  test(
    'older English records retain one entry and reset upon another miss',
    () async {
      final repo = EnglishExamWrongRepository(
        await SharedPreferences.getInstance(),
      );
      final question = <String, dynamic>{
        '_examQuestionId': 'eng1',
        '_passageId': 'p1',
      };
      Future<void> miss() =>
          repo.addWrong(question: question, userSelectedIndex: 0);
      await miss();
      await repo.recordRetryCorrect('eng1');
      expect(repo.loadAll().single.correctStreak, 1);
      await miss();
      expect(repo.loadAll().single.correctStreak, 0);
      for (var i = 0; i < 3; i++) {
        await repo.recordRetryCorrect('eng1');
      }
      expect(repo.loadAll(), isEmpty);
    },
  );

  test(
    'existing nonfiction only leaves queue after the third correct review',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = NonfictionWrongRepository(prefs);
      const item = NonfictionWrongRecord(
        unitId: 'U1',
        layer: 'check',
        questionNo: 1,
        prompt: '문제',
        choices: ['가', '나'],
        answerIndex: 1,
        pickedIndex: 0,
        explanation: '풀이',
        savedAtMs: 1,
      );
      await NonfictionWrongRepository.applyCaptured(
        prefs: prefs,
        captured: [item],
        onChanged: () {},
      );
      for (var streak = 1; streak <= 2; streak++) {
        await repo.applyRetry(correctKeys: {item.key}, stillWrongPicked: {});
        expect(repo.load().single.correctStreak, streak);
      }
      await repo.applyRetry(correctKeys: {}, stillWrongPicked: {item.key: 0});
      expect(repo.load().single.correctStreak, 0);
      for (var i = 0; i < 3; i++) {
        await repo.applyRetry(correctKeys: {item.key}, stillWrongPicked: {});
      }
      expect(repo.load(), isEmpty);
    },
  );

  testWidgets('shuffled assessment stores canonical option order and key', (t) async {
    const original = AssessmentItem(
      id: 'SCI2-05-D03', prompt: '옳은 설명은?', explanation: '정답은 나예요.',
      options: ['가', '나'], correctOption: 1,
      optionFeedback: ['오답 이유', '정답 이유'],
    );
    await t.pumpWidget(MaterialApp(
      home: AssessmentScreen(
        unit: '통합과학2', mode: AssessmentMode.practice1,
        wrongNoteSubject: 'science2-shuffle-test',
        items: [
          AssessmentItem(
            id: 'SCI2-05-D03', prompt: '옳은 설명은?', explanation: '정답은 나예요.',
            options: ['나', '가'], correctOption: 0,
            optionFeedback: ['정답 이유', '오답 이유'], canonicalSource: original,
          ),
        ],
      ),
    ));
    final choice = find.byKey(const ValueKey('assessment-choice-1'));
    await t.ensureVisible(choice);
    await t.tap(choice);
    await t.pumpAndSettle();
    await t.tap(choice);
    await t.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    final stored = StudyWrongNoteStore(prefs, 'local-guest').pending('science2-shuffle-test');
    expect(stored.single['id'], 'SCI2-05-D03');
    expect(stored.single['options'], ['가', '나']);
    expect(stored.single['answer'], 1);
    expect(t.takeException(), isNull);
  });

  testWidgets('mock submit captures answered errors but not blank responses', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: MockExamScreen(
          spec: MockExamSpec(
            title: '시험',
            wrongNoteSubject: 'mock-course',
            items: const [
              MockExamItem(
                stem: '첫 번째',
                choices: ['가', '나'],
                answerIndex: 1,
                reviewId: 'mock-1',
              ),
              MockExamItem(
                stem: '두 번째',
                choices: ['가', '나'],
                answerIndex: 0,
                reviewId: 'mock-2',
              ),
            ],
          ),
        ),
      ),
    );
    final first = find.byKey(const ValueKey('mockExamChoice0'));
    expect(first, findsOneWidget);
    await t.tap(first);
    await t.pumpAndSettle();
    await t.tap(first);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('mockExamSubmit')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('mockExamSubmitOk')));
    await t.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    final stored = StudyWrongNoteStore(
      prefs,
      'local-guest',
    ).pending('mock-course');
    expect(stored.map((q) => q['id']), ['mock-1']);
  });

  test(
    'math mock answers distinguish a decimal point from no decimal point',
    () {
      const item = MockExamItem(stem: '', math: true, answerText: '1.5');
      expect(item.matches('1.5'), isTrue);
      expect(item.matches('15'), isFalse);
    },
  );

  testWidgets(
    'confirmed wrong answer enters the notebook and completes after three rounds',
    (t) async {
      t.view.physicalSize = const Size(400, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  StudyWrongNoteButton(
                    subject: 'test-course',
                    title: '과학',
                    accent: Colors.blue,
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => AssessmentScreen(
                          unit: '1단원',
                          mode: AssessmentMode.practice1,
                          wrongNoteSubject: 'test-course',
                          items: [
                            AssessmentItem(
                              id: 'Q1',
                              prompt: '옳은 설명은?',
                              explanation: '정답은 나예요.',
                              options: ['가', '나'],
                              correctOption: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                    child: const Text('풀기'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      Future<void> tapKey(String id) async {
        final target = find.byKey(ValueKey(id));
        await t.ensureVisible(target);
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await t.tap(find.text('풀기'));
      await t.pumpAndSettle();
      await tapKey('assessment-choice-0');
      await tapKey('assessment-choice-0');
      await t.pageBack();
      await t.pumpAndSettle();
      await tapKey('studyWrongNote_test-course');
      expect(find.text('남은 오답 1개'), findsOneWidget);
      for (var i = 1; i <= 3; i++) {
        await tapKey('startWrongNoteReview');
        expect(find.text('정답은 나예요.'), findsNothing);
        await tapKey('wrongNoteChoice1');
        await tapKey('submitWrongNoteAnswer');
        expect(find.text('정답은 나예요.'), findsOneWidget);
        await tapKey('nextWrongNoteQuestion');
      }
      expect(find.text('남은 오답 0개'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
