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

  testWidgets('뒤집기 미리보기에는 카드가 모두 앞면이고 초가 보인다', (tester) async {
    await _show(tester, _matchSession());
    expect(find.byKey(const Key('annex-vocab-flip-preview')), findsOneWidget);
    expect(
      find.byKey(const Key('annex-vocab-flip-preview-skip')),
      findsOneWidget,
    );
    expect(find.text('바로 시작'), findsOneWidget);
    expect(find.textContaining('외워 보세요'), findsOneWidget);
    expect(
      find.textContaining('${kAnnexVocabFlipPreviewDuration.inSeconds}'),
      findsOneWidget,
    );
    _expectAllFaceUp(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('미리보기 동안 카드를 눌러도 맞추기가 시작되지 않는다', (tester) async {
    await _show(tester, _matchSession());
    for (var i = 0; i < 8; i++) {
      await tester.tap(
        find.byKey(Key('annex-vocab-card-$i')),
        warnIfMissed: false,
      );
      await tester.pump();
    }
    expect(find.byKey(const Key('annex-vocab-flip-preview')), findsOneWidget);
    _expectAllFaceUp(tester);

    await tester.tap(find.byKey(const Key('annex-vocab-flip-preview-skip')));
    await tester.pump();
    expect(find.byKey(const Key('annex-vocab-flip-preview')), findsNothing);
    _expectAllFaceDown(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('바로 시작을 누르면 카드가 뒤집히고 미리보기가 끝난다', (tester) async {
    await _show(tester, _matchSession());
    await tester.tap(find.byKey(const Key('annex-vocab-flip-preview-skip')));
    await tester.pump();
    expect(find.byKey(const Key('annex-vocab-flip-preview')), findsNothing);
    expect(find.text('바로 시작'), findsNothing);
    _expectAllFaceDown(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('미리보기 시간이 끝나면 카드가 뒷면으로 뒤집힌다', (tester) async {
    await _show(tester, _matchSession());
    _expectAllFaceUp(tester);
    await tester.pump(kAnnexVocabFlipPreviewDuration);
    await tester.pump();
    expect(find.byKey(const Key('annex-vocab-flip-preview')), findsNothing);
    _expectAllFaceDown(tester);
    expect(tester.takeException(), isNull);
  });
}

AnnexVocabSession _matchSession() {
  final pool = AnnexGrade12Vocab.questionEntries(3);
  final question = AnnexVocabActivities.buildOne(
    target: pool.firstWhere((entry) => entry.word == '떡국'),
    kind: AnnexVocabActivityKind.cardMatch,
    pool: pool,
    fallback: AnnexGrade12Vocab.questionEntries(2),
    random: Random(3),
  );
  expect(question, isNotNull);
  expect(question!.pairs, hasLength(4));
  return AnnexVocabSession([question]);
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

String _cardLabel(WidgetTester tester, int index) {
  return tester
      .widget<Text>(find.byKey(Key('annex-vocab-card-text-$index')))
      .data!;
}

bool _isBack(String label) => label == '낱말' || label == '뜻';

void _expectAllFaceUp(WidgetTester tester) {
  for (var i = 0; i < 8; i++) {
    expect(_isBack(_cardLabel(tester, i)), isFalse, reason: 'card $i');
  }
}

void _expectAllFaceDown(WidgetTester tester) {
  for (var i = 0; i < 8; i++) {
    expect(_isBack(_cardLabel(tester, i)), isTrue, reason: 'card $i');
  }
}
