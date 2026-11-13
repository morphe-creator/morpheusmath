import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_bank.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_store.dart';
import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_appeal.dart';
import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_models.dart';
import 'package:morpheusmath/features/english_combo_writing/presentation/combo_writing_play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _build(WidgetTester tester, ComboWritingItem item, List<String> words) async {
  final cards = item.buildCards();
  final used = <int>{};
  for (final w in words) {
    final card = cards.firstWhere((c) => c.text == w && !used.contains(c.id));
    used.add(card.id);
    final finder = find.byKey(ValueKey('combo-card-${card.id}'));
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump();
  }
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('첫 시도 힌트·세 묶음 카드·정답·슬롯 피드백', (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      StorageKeys.soundEffectsEnabled: false,
    });
    final prefs = await SharedPreferences.getInstance();
    final level = comboWritingLevels[1];
    final first = level.items[0]; // You should leave now to arrive on time.
    final second = level.items[2]; // We must go early to buy the tickets.

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: ComboWritingPlayScreen(level: level, items: [first, second]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 첫 시도: 문법 이름 힌트가 보인다.
    expect(find.textContaining('조동사 · '), findsOneWidget);
    expect(find.textContaining('to부정사 · '), findsOneWidget);
    expect(find.byKey(const Key('combo-reveal-hint')), findsNothing);
    expect(find.text('① 내용어'), findsOneWidget);
    expect(find.text('② 문법 형태'), findsOneWidget);
    expect(find.text('③ 함정·다른 표현'), findsOneWidget);

    await _build(tester, first, first.correctTokens);
    await _tapKey(tester, 'combo-submit');
    expect(find.text('정답이에요!'), findsOneWidget);
    expect(find.byKey(const Key('combo-appeal')), findsNothing);
    await _tapKey(tester, 'combo-next');
    expect(find.text('2/2'), findsOneWidget);

    // 목적을 for + -ing로 쓰면 to부정사 슬롯이 흔들린다.
    await _build(
      tester,
      second,
      'We must go early for buying the tickets'.split(' '),
    );
    await _tapKey(tester, 'combo-submit');
    expect(find.text('조금 달라요.'), findsOneWidget);
    expect(
      find.textContaining('조동사는 맞았고, to부정사가 흔들렸어요.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('combo-appeal')), findsOneWidget);

    await _tapKey(tester, 'combo-next');
    expect(find.text('2문장 중 1문장을 맞혔어요.'), findsOneWidget);
    expect(ComboWritingStore(prefs).bestStars(level.id), 0);
  });

  testWidgets('오답 뒤 이의 제기가 인정되면 정답으로 바뀌고 후보로 저장된다', (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      StorageKeys.soundEffectsEnabled: false,
    });
    final prefs = await SharedPreferences.getInstance();
    final level = comboWritingLevels[0];
    final item = level.items[0]; // He stayed up all night, so he must be tired.
    // 두 번째로 보는 문항: 문법 이름은 가려진다.
    await ComboWritingStore(prefs).markSeen([item.id]);
    String? sentAnswer;
    int? finishedStars;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: ComboWritingPlayScreen(
            level: level,
            items: [item],
            appealRunner: (context, ref, it, answer) async {
              sentAnswer = answer;
              return const ComboAppealReview(
                verdict: ComboAppealVerdict.accepted,
                reason: '뜻이 같아요.',
              );
            },
            onFinished: (correct, total, stars) => finishedStars = stars,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('combo-reveal-hint')), findsOneWidget);
    expect(find.text('어떤 문법일지 먼저 떠올려 봐요.'), findsNWidgets(2));
    await _tapKey(tester, 'combo-reveal-hint');
    expect(find.textContaining('시제 · '), findsOneWidget);

    // will be는 함정: 조동사 슬롯이 흔들린다.
    await _build(tester, item, 'He stayed up all night so he will be tired'.split(' '));
    await _tapKey(tester, 'combo-submit');
    expect(find.textContaining('시제는 맞았고, 조동사가 흔들렸어요.'), findsOneWidget);

    await _tapKey(tester, 'combo-appeal');
    expect(sentAnswer, 'He stayed up all night so he will be tired');
    expect(find.byKey(const Key('combo-appeal-result')), findsOneWidget);
    expect(find.textContaining('AI 판정: 정답으로 인정'), findsOneWidget);
    expect(find.textContaining('노랑별 1개를 돌려받았어요'), findsOneWidget);
    expect(find.text('정답이에요!'), findsOneWidget);
    expect(find.byKey(const Key('combo-appeal')), findsNothing);

    await _tapKey(tester, 'combo-next');
    expect(find.byKey(const Key('combo-result')), findsOneWidget);
    expect(find.text('1문장 중 1문장을 맞혔어요.'), findsOneWidget);
    expect(finishedStars, 3);

    final store = ComboWritingStore(prefs);
    expect(store.bestStars(level.id), 3);
    expect(store.acceptedAnswersFor(item.id), [
      'He stayed up all night so he will be tired',
    ]);
  });
}
