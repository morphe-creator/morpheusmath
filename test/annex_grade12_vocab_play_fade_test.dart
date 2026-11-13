import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocab_activities.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/presentation/annex_grade12_vocab_play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('정답을 고르면 정답 보기의 투명도는 1이고 다른 보기만 흐려진다', (tester) async {
    final question = _meaningQuestion();
    await _show(tester, AnnexVocabSession([question]));
    final answerIndex = question.choices.indexOf(question.answer);
    expect(answerIndex, greaterThanOrEqualTo(0));

    await tester.tap(find.byKey(Key('annex-vocab-choice-$answerIndex')));
    await tester.pump();

    final correctFade = tester.widget<Opacity>(
      find.byKey(Key('annex-vocab-choice-fade-$answerIndex')),
    );
    expect(correctFade.opacity, 1);
    for (var i = 0; i < question.choices.length; i++) {
      if (i == answerIndex) continue;
      final faded = tester.widget<Opacity>(
        find.byKey(Key('annex-vocab-choice-fade-$i')),
      );
      expect(faded.opacity, lessThan(1), reason: 'choice $i');
      expect(faded.opacity, greaterThan(0), reason: 'choice $i');
    }
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('틀린 보기를 고르면 그 보기만 오답으로 남고 흐려지지 않는다', (tester) async {
    final question = _meaningQuestion();
    await _show(tester, AnnexVocabSession([question]));
    final answerIndex = question.choices.indexOf(question.answer);
    final wrongIndex = answerIndex == 0 ? 1 : 0;

    await tester.tap(find.byKey(Key('annex-vocab-choice-$wrongIndex')));
    await tester.pump();

    expect(
      tester
          .widget<Opacity>(
            find.byKey(Key('annex-vocab-choice-fade-$wrongIndex')),
          )
          .opacity,
      1,
    );
    expect(
      tester
          .widget<Opacity>(
            find.byKey(Key('annex-vocab-choice-fade-$answerIndex')),
          )
          .opacity,
      1,
    );
    expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 450));
  });
}

AnnexVocabQuestion _meaningQuestion() {
  final pool = AnnexGrade12Vocab.questionEntries(3);
  final target = pool.firstWhere((entry) => entry.word == '떡국');
  final question = AnnexVocabActivities.buildOne(
    target: target,
    kind: AnnexVocabActivityKind.meaningChoice,
    pool: pool,
    fallback: AnnexGrade12Vocab.questionEntries(2),
    random: Random(3),
  );
  expect(question, isNotNull);
  expect(question!.choices, hasLength(4));
  return question;
}

Future<void> _show(WidgetTester tester, AnnexVocabSession session) async {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view.physicalSize = const Size(1280, 720);
  tester.view.devicePixelRatio = 1;
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: AnnexGrade12VocabPlayScreen(levelNumber: 3, session: session),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}
