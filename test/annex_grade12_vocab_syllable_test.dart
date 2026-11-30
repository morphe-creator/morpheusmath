import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocab_activities.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/presentation/annex_grade12_vocab_play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<AnnexGrade12VocabEntry> _nearby(int levelNumber) => [
  for (final level in AnnexGrade12Vocab.playableLevels)
    if (level.number != levelNumber && (level.number - levelNumber).abs() <= 2)
      ...level.questionEntries,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('안내 문구는 글자 카드로 낱말을 만드는 활동이다', () {
    expect(
      AnnexVocabActivityKind.syllableBlocks.instruction,
      '이 뜻에 맞는 낱말을 글자 카드로 만들어 봐요.',
    );
  });

  group('같은 글자가 두 번 나오는 낱말', () {
    test('두 번째 같은 글자를 놓아도 앞 칸이 지워지지 않는다', () {
      const pool = ['반', '별', '짝', '반', '짝', '달'];
      var placed = List<String?>.filled(4, null);
      for (final (i, block) in ['반', '짝', '반', '짝'].indexed) {
        placed = annexPlaceSyllableBlock(
          placed: placed,
          pool: pool,
          slot: i,
          block: block,
        );
      }
      expect(placed, ['반', '짝', '반', '짝']);
    });

    test('보기 장수보다 많이 놓으면 앞에 놓인 카드를 옮긴다', () {
      const pool = ['학', '교', '선'];
      var placed = <String?>['학', null];
      placed = annexPlaceSyllableBlock(
        placed: placed,
        pool: pool,
        slot: 1,
        block: '학',
      );
      expect(placed, [null, '학']);
    });
  });

  test('스승은 닮은 낱말 선생님의 글자(선·생)를 헷갈리는 카드로 쓴다', () {
    expect(
      annexSyllableLookalikeScore('스승', '선생님'),
      greaterThan(annexSyllableLookalikeScore('스승', '학교')),
    );
    final pool = AnnexGrade12Vocab.questionEntries(1);
    final target = pool.firstWhere((entry) => entry.word == '스승');
    final question = AnnexVocabActivities.buildOne(
      target: target,
      kind: AnnexVocabActivityKind.syllableBlocks,
      pool: pool,
      fallback: AnnexGrade12Vocab.questionEntries(0),
      random: Random(5),
    )!;
    expect(question.syllableSlots, ['스', '승']);
    expect(question.answer, '스 승');
    expect(question.syllablePool, containsAll(['스', '승']));
    final decoys = question.syllablePool.where((b) => b != '스' && b != '승');
    expect(decoys, hasLength(2));
    // 가장 닮은 낱말의 글자가 들어간다.
    final best = [...pool, ...AnnexGrade12Vocab.questionEntries(0)]
        .where((e) => e.word != '스승')
        .map((e) => annexSyllableLookalikeScore('스승', e.word))
        .reduce(max);
    final decoyWords = [...pool, ...AnnexGrade12Vocab.questionEntries(0)].where(
      (e) => e.word != '스승' && decoys.any(annexSyllableBlocks(e.word).contains),
    );
    expect(
      decoyWords.any(
        (e) => annexSyllableLookalikeScore('스승', e.word) == best,
      ),
      isTrue,
      reason: '$decoys',
    );
  });

  test('모든 단계의 글자 카드 문제는 정답 글자가 장수대로 있고 끝까지 놓을 수 있다', () {
    for (final level in AnnexGrade12Vocab.playableLevels) {
      final pool = AnnexGrade12Vocab.questionEntries(level.number);
      final fallback = _nearby(level.number);
      for (final entry in pool) {
        final question = AnnexVocabActivities.buildOne(
          target: entry,
          kind: AnnexVocabActivityKind.syllableBlocks,
          pool: pool,
          fallback: fallback,
          random: Random(entry.id.hashCode),
        );
        expect(question, isNotNull, reason: entry.id);
        final slots = question!.syllableSlots;
        final blocks = question.syllablePool;
        expect(slots, annexSyllableBlocks(entry.word), reason: entry.word);
        for (final block in slots.toSet()) {
          expect(
            blocks.where((b) => b == block).length,
            slots.where((b) => b == block).length,
            reason: '${entry.word} $block',
          );
        }
        final decoys = blocks.where((b) => !slots.contains(b)).toList();
        expect(decoys, isNotEmpty, reason: '${entry.word}: 헷갈리는 카드가 있어야 한다');
        expect(decoys.toSet().length, decoys.length, reason: entry.word);
        var placed = List<String?>.filled(slots.length, null);
        for (var i = 0; i < slots.length; i++) {
          placed = annexPlaceSyllableBlock(
            placed: placed,
            pool: blocks,
            slot: i,
            block: slots[i],
          );
        }
        expect(placed.join(' '), question.answer, reason: entry.word);
      }
    }
  });

  testWidgets('스승: 빈 칸으로 시작하고 스·승 카드를 차례로 놓으면 맞는다', (tester) async {
    final pool = AnnexGrade12Vocab.questionEntries(1);
    final target = pool.firstWhere((entry) => entry.word == '스승');
    final question = AnnexVocabActivities.buildOne(
      target: target,
      kind: AnnexVocabActivityKind.syllableBlocks,
      pool: pool,
      fallback: AnnexGrade12Vocab.questionEntries(0),
      random: Random(5),
    )!;
    final session = AnnexVocabSession([question]);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: AnnexGrade12VocabPlayScreen(levelNumber: 1, session: session),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('이 뜻에 맞는 낱말을 글자 카드로 만들어 봐요.'), findsOneWidget);
    String slotText(int i) => tester
        .widget<Text>(find.byKey(Key('annex-vocab-slot-text-$i')))
        .data!;
    expect(slotText(0), '');
    expect(slotText(1), '');

    Future<void> place(String block, int slot) async {
      final index = question.syllablePool.indexOf(block);
      await tester.tap(find.byKey(Key('annex-vocab-block-$index')));
      await tester.pump();
      await tester.tap(find.byKey(Key('annex-vocab-slot-$slot')));
      await tester.pump();
    }

    await place('스', 0);
    expect(slotText(0), '스');
    expect(slotText(1), '');
    await place('승', 1);
    expect(slotText(1), '승');
    expect(session.resolved, isTrue);
    expect(session.firstTryCorrect, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
