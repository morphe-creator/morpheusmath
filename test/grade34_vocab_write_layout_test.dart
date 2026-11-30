import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocab_activities.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/korean/presentation/grade34_vocab_play_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/handwriting_answer_surface.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('1280x720: 왼쪽은 뜻·초성, 오른쪽은 필기판이고 넘치지 않는다', (tester) async {
    final question = _writeQuestion();
    await _show(tester, const Size(1280, 720), Grade34VocabSession([question]));

    expect(
      find.byKey(const Key('grade34-vocab-write-layout-side')),
      findsOneWidget,
    );
    expect(find.byType(HandwritingAnswerSurface), findsOneWidget);
    expect(find.byKey(const Key('grade34-vocab-write-field')), findsNothing);

    final hint = tester.getRect(
      find.byKey(const Key('grade34-vocab-choseong-hint')),
    );
    final input = tester.getRect(
      find.byKey(const Key('grade34-vocab-write-input')),
    );
    final submit = tester.getRect(
      find.byKey(const Key('grade34-vocab-write-submit')),
    );
    expect(hint.right, lessThanOrEqualTo(input.left + 1));
    expect(submit.left, greaterThanOrEqualTo(input.left - 1));
    expect(submit.bottom, lessThanOrEqualTo(720.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('360x800: 문제 위, 필기판 아래이고 넘치지 않는다', (tester) async {
    final question = _writeQuestion();
    await _show(tester, const Size(360, 800), Grade34VocabSession([question]));

    expect(
      find.byKey(const Key('grade34-vocab-write-layout-stack')),
      findsOneWidget,
    );
    final hint = tester.getRect(
      find.byKey(const Key('grade34-vocab-choseong-hint')),
    );
    final input = tester.getRect(
      find.byKey(const Key('grade34-vocab-write-input')),
    );
    expect(hint.bottom, lessThanOrEqualTo(input.top + 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('자판으로 바꿔 써도 채점된다', (tester) async {
    final question = _writeQuestion();
    final session = Grade34VocabSession([question]);
    await _show(tester, const Size(1280, 720), session);

    await tester.tap(find.byKey(const Key('grade34-vocab-write-toggle')));
    await tester.pump();
    expect(find.byKey(const Key('grade34-vocab-write-field')), findsOneWidget);
    expect(find.byType(HandwritingAnswerSurface), findsNothing);

    await tester.enterText(
      find.byKey(const Key('grade34-vocab-write-field')),
      question.answer,
    );
    await tester.tap(find.byKey(const Key('grade34-vocab-write-submit')));
    await tester.pump();
    expect(session.resolved, isTrue);
    expect(session.firstTryCorrect, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}

Grade34VocabQuestion _writeQuestion() {
  final pool = Grade34Vocab.questionEntries(3);
  final question = Grade34VocabActivities.buildOne(
    target: pool.first,
    kind: Grade34VocabActivityKind.choseongWrite,
    pool: pool,
    fallback: Grade34Vocab.questionEntries(2),
    random: Random(3),
  );
  expect(question, isNotNull);
  return question!;
}

Future<void> _show(
  WidgetTester tester,
  Size size,
  Grade34VocabSession session,
) async {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Grade34VocabPlayScreen(levelNumber: 3, session: session),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}
