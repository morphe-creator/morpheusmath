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

/// 3·4학년 어휘의 모든 유형이 「왼쪽 문제 | 오른쪽 답」으로 놓이고,
/// 좁은 세로 화면에서는 문제 위·답 아래로 쌓이는지 본다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  const prefixes = {
    Grade34VocabActivityKind.meaningChoice: 'grade34-vocab-choice',
    Grade34VocabActivityKind.synonymAntonym: 'grade34-vocab-choice',
    Grade34VocabActivityKind.listenChoice: 'grade34-vocab-choice',
    Grade34VocabActivityKind.blankFill: 'grade34-vocab-blank',
    Grade34VocabActivityKind.choseongWrite: 'grade34-vocab-write',
  };

  test('모든 유형에 레이아웃 틀이 정해져 있다', () {
    expect(prefixes.keys.toSet(), Grade34VocabActivityKind.values.toSet());
  });

  const landscapes = {
    '휴대폰 가로 780x360': Size(780, 360),
    '휴대폰 가로 640x360': Size(640, 360),
    '태블릿 가로 1280x800': Size(1280, 800),
  };

  for (final kind in Grade34VocabActivityKind.values) {
    final prefix = prefixes[kind]!;
    for (final entry in landscapes.entries) {
      testWidgets('${kind.name} ${entry.key}: 왼쪽 문제, 오른쪽 답, 넘치지 않음', (
        tester,
      ) async {
        final question = _question(kind);
        await _show(tester, entry.value, Grade34VocabSession([question]));

        expect(find.byKey(Key('$prefix-layout-side')), findsOneWidget);
        final q = tester.getRect(find.byKey(Key('$prefix-question')));
        final a = tester.getRect(find.byKey(Key('$prefix-input')));
        expect(q.right, lessThanOrEqualTo(a.left + 1));
        expect(a.bottom, lessThanOrEqualTo(entry.value.height + 0.5));
        _expectAnswerControlsOnRight(tester, kind, a);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('${kind.name} 세로 360x800: 문제 위, 답 아래', (tester) async {
      final question = _question(kind);
      await _show(
        tester,
        const Size(360, 800),
        Grade34VocabSession([question]),
      );

      expect(find.byKey(Key('$prefix-layout-stack')), findsOneWidget);
      final q = tester.getRect(find.byKey(Key('$prefix-question')));
      final a = tester.getRect(find.byKey(Key('$prefix-input')));
      expect(q.bottom, lessThanOrEqualTo(a.top + 1));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('쓰기 유형은 필기판이 기본이다', (tester) async {
    final question = _question(Grade34VocabActivityKind.choseongWrite);
    await _show(tester, const Size(780, 360), Grade34VocabSession([question]));
    expect(find.byType(HandwritingAnswerSurface), findsOneWidget);
    expect(find.byKey(const Key('grade34-vocab-write-field')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('오른쪽 보기를 눌러 정답을 고를 수 있다', (tester) async {
    final question = _question(Grade34VocabActivityKind.meaningChoice);
    final session = Grade34VocabSession([question]);
    await _show(tester, const Size(780, 360), session);
    final index = question.choices.indexOf(question.answer);
    final finder = find.byKey(Key('grade34-vocab-choice-$index'));
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
    expect(session.resolved, isTrue);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('오른쪽 낱말 카드를 눌러 빈칸을 채울 수 있다', (tester) async {
    final question = _question(Grade34VocabActivityKind.blankFill);
    final session = Grade34VocabSession([question]);
    await _show(tester, const Size(780, 360), session);
    final card = find.descendant(
      of: find.byKey(const Key('grade34-vocab-blank-input')),
      matching: find.text(question.answer),
    );
    await tester.ensureVisible(card.first);
    await tester.pump();
    await tester.tap(card.first);
    await tester.pump();
    expect(session.resolved, isTrue);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}

void _expectAnswerControlsOnRight(
  WidgetTester tester,
  Grade34VocabActivityKind kind,
  Rect answerRect,
) {
  Finder control;
  switch (kind) {
    case Grade34VocabActivityKind.blankFill:
      control = find.byKey(const Key('grade34-vocab-blank-target'));
    case Grade34VocabActivityKind.choseongWrite:
      control = find.byKey(const Key('grade34-vocab-write-submit'));
    default:
      control = find.byKey(const Key('grade34-vocab-choice-0'));
  }
  expect(control, findsOneWidget);
  final r = tester.getRect(control);
  expect(r.left, greaterThanOrEqualTo(answerRect.left - 1));
  expect(r.right, lessThanOrEqualTo(answerRect.right + 1));
}

/// 3단계부터 찾아보고, 그 단계에서 만들 수 없는 유형(유의어·반의어 짝이
/// 없는 단계 등)은 다른 단계에서 찾는다.
Grade34VocabQuestion _question(Grade34VocabActivityKind kind) {
  final numbers = [
    3,
    for (final level in Grade34Vocab.levels)
      if (level.number != 3) level.number,
  ];
  for (final number in numbers) {
    final pool = Grade34Vocab.questionEntries(number);
    if (pool.isEmpty) continue;
    for (final target in pool) {
      final question = Grade34VocabActivities.buildOne(
        target: target,
        kind: kind,
        pool: pool,
        fallback: Grade34Vocab.questionEntries(number > 1 ? number - 1 : 2),
        random: Random(3),
      );
      if (question != null) return question;
    }
  }
  fail('${kind.name} 문항을 만들지 못했어요');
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
