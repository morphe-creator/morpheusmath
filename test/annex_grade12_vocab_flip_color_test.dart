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

  testWidgets('미리보기에서 낱말 카드와 뜻 카드의 배경색이 다르다', (tester) async {
    await _show(tester, _matchSession());
    expect(kAnnexVocabFlipWordFill, isNot(kAnnexVocabFlipMeaningFill));

    final colors = <Color>[for (var i = 0; i < 8; i++) _cardFill(tester, i)];
    expect(colors.toSet(), {
      kAnnexVocabFlipWordFill,
      kAnnexVocabFlipMeaningFill,
    });
    expect(
      colors.where((color) => color == kAnnexVocabFlipWordFill),
      hasLength(4),
    );
    expect(
      colors.where((color) => color == kAnnexVocabFlipMeaningFill),
      hasLength(4),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('뒷면은 같은 색이고 종류는 글자로만 구분된다', (tester) async {
    await _show(tester, _matchSession());
    await tester.tap(find.byKey(const Key('annex-vocab-flip-preview-skip')));
    await tester.pump();

    for (var i = 0; i < 8; i++) {
      expect(_cardFill(tester, i), kAnnexVocabFlipBackFill, reason: 'card $i');
    }
    expect(find.text('낱말'), findsWidgets);
    expect(find.text('뜻'), findsWidgets);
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

Color _cardFill(WidgetTester tester, int index) {
  final ink = tester.widget<Ink>(
    find.descendant(
      of: find.byKey(Key('annex-vocab-card-$index')),
      matching: find.byType(Ink),
    ),
  );
  final decoration = ink.decoration! as BoxDecoration;
  return decoration.color!;
}
