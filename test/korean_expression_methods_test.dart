import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_expression_methods.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/presentation/korean_expression_method_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingSound extends QuizSoundService {
  final events = <String>[];

  @override
  Future<void> playCorrect() async {
    events.add('correct');
  }

  @override
  Future<void> playWrong() async {
    events.add('wrong');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('학년 약칭과 표현 방법 객관식이 한 답으로 갈린다', () {
    expect(KoreanVocabularyTrainingBand.elementary5to6.title, '초등 고학년');
    expect(KoreanVocabularyTrainingBand.middle1.title, '중1학년');
    expect(KoreanVocabularyTrainingBand.middle2.title, '중2학년');
    expect(KoreanVocabularyTrainingBand.middle3.title, '중3학년');
    expect(KoreanVocabularyTrainingBand.high1.title, '고1학년');
    expect(KoreanVocabularyTrainingBand.high2.title, '고2학년');
    expect(KoreanVocabularyTrainingBand.high3.title, '고3학년');

    final names = KoreanExpressionMethods.all
        .map((method) => method.name)
        .toSet();
    expect(names, containsAll(['설의법', '비유법', '직유법', '은유법', '대조법']));
    expect(names, isNot(contains('문법적 표현')));

    final sentences = <String>[];
    for (final method in KoreanExpressionMethods.units) {
      expect(method.paragraphs.length, greaterThanOrEqualTo(3));
      expect(method.paragraphs.last.startsWith('한 줄'), isTrue);
      expect(method.questions.length, inInclusiveRange(6, 8));
      final passageCount = method.questions
          .where((question) => question.passage != null)
          .length;
      expect(passageCount, greaterThanOrEqualTo(2));
      expect(method.questions.length - passageCount, greaterThanOrEqualTo(3));
      final stems = method.questions.map((question) => question.stem).toList();
      expect(stems, contains(method.identifyStem));
      expect(stems, contains(KoreanExpressionMethods.methodStem));
      for (final question in method.questions) {
        expect(question.choices, hasLength(4));
        expect(question.choices.toSet(), hasLength(4));
        expect(question.answerIndex, inInclusiveRange(0, 3));
        expect(question.note.trim(), isNotEmpty);
        if (question.stem == KoreanExpressionMethods.methodStem) {
          expect(question.passage, isNotNull);
          expect(question.answer, method.name);
          for (final choice in question.choices) {
            expect(names, contains(choice));
          }
        } else {
          expect(question.stem, method.identifyStem);
          sentences.add(question.answer);
        }
      }
    }
    expect(sentences.toSet(), hasLength(sentences.length));
  });

  testWidgets('표현 방법에서 설의법을 풀면 모든 형식의 객관식이 나온다', (tester) async {
    final prefs = await _walletPrefs(red: 4, blue: 3);
    await _pumpTree(tester, prefs);

    expect(find.text('중2학년'), findsOneWidget);
    expect(find.text('고3학년'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('korean-vocab-expressions')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('korean-vocab-expressions')));
    await tester.pump();

    expect(find.byKey(const ValueKey('korean-vocab-initial-ㄱ')), findsNothing);
    expect(
      find.byKey(const ValueKey('korean-expr-node-seolui')),
      findsOneWidget,
    );
    expect(find.text('비유법'), findsOneWidget);
    expect(find.text('대조법'), findsOneWidget);

    await tester.tap(find.text('초등 고학년'));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('korean-vocab-initial-ㄱ')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('korean-vocab-expressions')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('korean-expr-node-seolui')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(KoreanExpressionMethodScreen), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 2);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('korean-expr-body')),
        matching: find.textContaining('답을 이미 정해 두고 물어'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('korean-expr-start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final method = KoreanExpressionMethods.byId('seolui');
    for (var index = 0; index < method.questions.length; index++) {
      final question = method.questions[index];
      expect(find.text(question.stem), findsOneWidget);
      if (index == 0) {
        expect(question.stem, '다음 중 설의법이 사용된 것은?');
      }
      if (question.passage != null) {
        expect(find.text(question.passage!), findsOneWidget);
      }

      await tester.tap(
        find
            .ancestor(
              of: find.text(question.answer),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.pump();
      expect(find.text('맞았어.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('korean-expr-next')));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('S'), findsOneWidget);
    expect(
      find.text(
        '${method.questions.length}문제 중 ${method.questions.length}문제를 맞혔어.',
      ),
      findsOneWidget,
    );
  });

  test('종합 테스트는 스무 번째에 오고 모든 단원에서 겹치지 않게 골고루 뽑는다', () {
    final all = KoreanExpressionMethods.all;
    final units = KoreanExpressionMethods.units;
    expect(units, hasLength(19));
    expect(all, hasLength(20));
    expect(all.take(19).map((m) => m.id), units.map((m) => m.id));
    expect(all.last.id, 'final');
    expect(all.last.stageId, 'kv:expr:final');
    expect(all.last.isFinalTest, isTrue);
    expect(all.map((m) => m.id).toSet(), hasLength(20));
    expect(all.last.paragraphs.length, greaterThanOrEqualTo(3));
    expect(all.last.paragraphs.last.startsWith('한 줄'), isTrue);

    final owner = <KoreanExpressionQuestion, String>{};
    for (final unit in units) {
      for (final question in unit.questions) {
        owner[question] = unit.id;
      }
    }
    final orders = <String>{};
    for (var seed = 0; seed < 60; seed++) {
      final drawn = all.last.drawQuestions(Random(seed));
      expect(drawn.length, inInclusiveRange(20, 30));
      expect(drawn.toSet(), hasLength(drawn.length));
      final keys = drawn.map((q) => '${q.stem}|${q.passage}|${q.answer}');
      expect(keys.toSet(), hasLength(drawn.length));
      final perUnit = <String, int>{};
      for (final question in drawn) {
        final id = owner[question];
        expect(id, isNotNull);
        perUnit[id!] = (perUnit[id] ?? 0) + 1;
      }
      expect(perUnit.keys.toSet(), hasLength(19));
      expect(perUnit.values, everyElement(inInclusiveRange(1, 2)));
      orders.add(keys.join('#'));
    }
    expect(orders.length, greaterThan(30));
    expect(all.last.questions.length, KoreanExpressionMethods.finalTestCount);
    expect(
      KoreanExpressionMethods.units.first.drawQuestions(Random(1)),
      KoreanExpressionMethods.units.first.questions,
    );
  });

  testWidgets('정답은 초록 동그라미와 체크로, 오답은 정답을 알려 준다', (tester) async {
    final prefs = await _walletPrefs(red: 0, blue: 0);
    final method = KoreanExpressionMethods.byId('seolui');
    await _pumpMethod(tester, prefs, method);
    await tester.tap(find.byKey(const ValueKey('korean-expr-start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final first = method.questions[0];
    final wrongText = first.choices.firstWhere((c) => c != first.answer);
    expect(
      find.byKey(const ValueKey('korean-expr-correct-mark')),
      findsNothing,
    );
    await tester.tap(
      find
          .ancestor(of: find.text(wrongText), matching: find.byType(InkWell))
          .first,
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey('korean-expr-wrong-mark')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-expr-correct-mark')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-expr-feedback-cross')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-expr-correct-answer')),
      findsOneWidget,
    );
    expect(find.text('맞았어.'), findsNothing);
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const ValueKey('korean-expr-next')));
    await tester.pump();
    final second = method.questions[1];
    await tester.tap(
      find
          .ancestor(
            of: find.text(second.answer),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pump();
    expect(find.text('맞았어.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('korean-expr-feedback-check')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-expr-correct-mark')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('korean-expr-wrong-mark')), findsNothing);
    expect(
      find.byKey(const ValueKey('korean-expr-correct-answer')),
      findsNothing,
    );
    await tester.pump(const Duration(milliseconds: 400));
  });

  testWidgets('비유적 표현 연습은 정답음과 오답음을 각각 한 번 재생한다', (tester) async {
    final prefs = await _walletPrefs(red: 0, blue: 0);
    final sound = _RecordingSound();
    addTearDown(sound.dispose);
    final method = KoreanExpressionMethods.byId('biyu');
    await _pumpMethod(tester, prefs, method, sound: sound);
    await tester.tap(find.byKey(const ValueKey('korean-expr-start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final first = method.questions[0];
    final wrongText = first.choices.firstWhere((choice) => choice != first.answer);
    await tester.tap(
      find
          .ancestor(of: find.text(wrongText), matching: find.byType(InkWell))
          .first,
    );
    await tester.pump();
    expect(sound.events, ['wrong']);

    // 이미 답을 고른 문항을 다시 눌러도 효과음이 중복 재생되면 안 된다.
    await tester.tap(
      find
          .ancestor(of: find.text(wrongText), matching: find.byType(InkWell))
          .first,
    );
    await tester.pump();
    expect(sound.events, ['wrong']);

    await tester.tap(find.byKey(const ValueKey('korean-expr-next')));
    await tester.pump();
    final second = method.questions[1];
    await tester.tap(
      find
          .ancestor(
            of: find.text(second.answer),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pump();
    expect(sound.events, ['wrong', 'correct']);
    expect(
      find.byKey(const ValueKey('korean-expr-correct-mark')),
      findsOneWidget,
    );
  });

  testWidgets('종합 테스트 연습은 스물다섯 문제를 섞어서 낸다', (tester) async {
    final prefs = await _walletPrefs(red: 0, blue: 0);
    await _pumpMethod(tester, prefs, KoreanExpressionMethods.finalTest);
    await tester.tap(find.byKey(const ValueKey('korean-expr-start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('1/25'), findsOneWidget);
  });

  testWidgets('파란별이 없으면 표현 방법이 열리지 않아', (tester) async {
    final prefs = await _walletPrefs(red: 2, blue: 0);
    await _pumpTree(tester, prefs);

    await tester.tap(find.byKey(const ValueKey('korean-vocab-expressions')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('korean-expr-node-biyu')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(KoreanExpressionMethodScreen), findsNothing);
    expect(find.text('파란별이 부족해.'), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
  });
}

Future<SharedPreferences> _walletPrefs({
  required int red,
  required int blue,
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.redStars: red,
    StorageKeys.blueStars: blue,
    StorageKeys.yellowStars: 0,
  });
  return SharedPreferences.getInstance();
}

Future<void> _pumpMethod(
  WidgetTester tester,
  SharedPreferences prefs,
  KoreanExpressionMethod method, {
  QuizSoundService? sound,
}) async {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (sound != null) ...[
          soundEffectsEnabledProvider.overrideWithBuild(
            (ref, notifier) => true,
          ),
          quizSoundServiceProvider.overrideWith((ref) => sound),
        ],
      ],
      child: MaterialApp(home: KoreanExpressionMethodScreen(method: method)),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _pumpTree(WidgetTester tester, SharedPreferences prefs) async {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: [
            KoreanVocabularyTrainingEntry(
              id: 'expr-tree-가',
              band: KoreanVocabularyTrainingBand.elementary5to6,
              word: '가건물',
              meaning: '임시로 지은 건물.',
              partOfSpeech: '명사',
              source: '시험',
              example: '가건물은 임시로 지은 건물이다.',
            ),
          ],
          initialBand: KoreanVocabularyTrainingBand.elementary5to6,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
