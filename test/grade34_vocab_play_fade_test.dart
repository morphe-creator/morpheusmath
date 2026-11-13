import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocab_activities.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/korean/presentation/grade34_vocab_play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('정답을 고르면 정답 보기의 투명도는 1이고 다른 보기만 흐려진다', (tester) async {
    final question = _meaningQuestion();
    await _show(tester, Grade34VocabSession([question]));
    final answerIndex = question.choices.indexOf(question.answer);
    expect(answerIndex, greaterThanOrEqualTo(0));

    await tester.tap(find.byKey(Key('grade34-vocab-choice-$answerIndex')));
    await tester.pump();

    final correctFade = tester.widget<Opacity>(
      find.byKey(Key('grade34-vocab-choice-fade-$answerIndex')),
    );
    expect(correctFade.opacity, 1);
    for (var i = 0; i < question.choices.length; i++) {
      if (i == answerIndex) continue;
      final faded = tester.widget<Opacity>(
        find.byKey(Key('grade34-vocab-choice-fade-$i')),
      );
      expect(faded.opacity, lessThan(1), reason: 'choice $i');
      expect(faded.opacity, greaterThan(0), reason: 'choice $i');
    }
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Grade34VocabQuestion _meaningQuestion() {
  final pool = Grade34Vocab.questionEntries(3);
  final target = pool.firstWhere((entry) => entry.word == '단무지');
  final question = Grade34VocabActivities.buildOne(
    target: target,
    kind: Grade34VocabActivityKind.meaningChoice,
    pool: pool,
    fallback: Grade34Vocab.questionEntries(2),
    random: Random(3),
  );
  expect(question, isNotNull);
  expect(question!.choices, hasLength(4));
  return question;
}

Future<void> _show(WidgetTester tester, Grade34VocabSession session) async {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view.physicalSize = const Size(1280, 720);
  tester.view.devicePixelRatio = 1;
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: Grade34VocabPlayScreen(levelNumber: 3, session: session),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}
