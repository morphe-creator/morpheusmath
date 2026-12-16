// 다해상도 × 텍스트 배율 오버플로 0 검증.
// 폰: 844x390 · 800x480 · 960x540 · 390x844
// 태블릿: 1280x800 · 1024x768 · 1194x834 · 1280x720
// × 텍스트 1.0x · 1.3x
// 시범 3챕터의 모든 화면 상태를 순서대로 지나며 확인한다.
import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers.dart';

int _checks = 0;

void _clean(WidgetTester t, String where) {
  _checks++;
  final e = t.takeException();
  expect(e, isNull, reason: '오버플로/예외: $where');
}

Future<void> tap(WidgetTester t, String key, String where) async {
  await tapKey(t, key);
  _clean(t, '$where > $key');
}

Future<void> walkChapter(WidgetTester tester, ElemKoChapter ch, String label) async {
  _clean(tester, '$label 시작');

  for (final s in ch.stories) {
    expectKeyVisible(tester, 's1-narration', where: '$label step1 문장');
    await tapAdvance(tester, 's1-advance', times: 2);
    expectKeyVisible(tester, 's1-sentence', where: '$label step1 빈칸');
    for (final c in s.choices) {
      expectKeyVisible(tester, 's1-choice-${c.word}', where: '$label step1 선택지');
    }
    for (final w in s.choices.where((c) => !c.correct)) {
      await tap(tester, 's1-choice-${w.word}', '$label step1');
      expectKeyVisible(tester, 's1-reaction', where: '$label step1 반응');
      await tap(tester, 's1-retry', '$label step1');
      expectKeyVisible(tester, 's1-sentence', where: '$label step1 다시 고르기');
    }
    await tap(tester, 's1-choice-${s.answer.word}', '$label step1');
    expectKeyVisible(tester, 's1-praise', where: '$label step1 칭찬');
    expectKeyVisible(tester, 's1-next', where: '$label step1 다음 장면');
    _clean(tester, '$label step1 뷰포트');
    await tap(tester, 's1-next', '$label step1');
  }

  for (final it in ch.sentences) {
    await tapAdvance(tester, 's2-advance');
    final wrongWhere = it.pool[BlockKind.where]!.firstWhere((b) => b != it.answer[1]);
    final wrongDid = it.pool[BlockKind.did]!.firstWhere((b) => b != it.answer[3]);
    await tap(tester, 's2-block-${it.answer[0]}', '$label step2');
    await tap(tester, 's2-block-$wrongWhere', '$label step2');
    await tap(tester, 's2-block-${it.answer[2]}', '$label step2');
    await tap(tester, 's2-block-$wrongDid', '$label step2');
    expectKeyVisible(tester, 's2-funny', where: '$label step2 엉뚱');
    await tap(tester, 's2-retry', '$label step2');
    await tap(tester, 's2-slot-1', '$label step2');
    await tap(tester, 's2-slot-3', '$label step2');
    await tap(tester, 's2-block-${it.answer[1]}', '$label step2');
    await tap(tester, 's2-block-${it.answer[3]}', '$label step2');
    expect(find.byKey(const ValueKey('s2-success')), findsOneWidget);
    expectKeyVisible(tester, 's2-success', where: '$label step2 완성');
    expectKeyVisible(tester, 's2-next', where: '$label step2 다음');
    await tester.tap(find.byKey(ValueKey('s2-tts-${ch.sentences.indexOf(it)}')).first, warnIfMissed: false);
    await settle(tester);
    _clean(tester, '$label step2 tts');
    await tap(tester, 's2-next', '$label step2');
  }

  for (final it in ch.detectives) {
    await tapAdvance(tester, 's3-advance');
    final wrongLine = it.correctLine == 0 ? 1 : 0;
    final wrongPunct = kPunctMarks.firstWhere((p) => p != it.correctPunct);
    await tap(tester, 's3-sticker-$wrongLine', '$label step3');
    expectKeyVisible(tester, 's3-fb-oops', where: '$label step3 오답');
    await tap(tester, 's3-retry', '$label step3');
    await tap(tester, 's3-sticker-${it.correctLine}', '$label step3');
    await tap(tester, 's3-punct-$wrongPunct', '$label step3');
    await tap(tester, 's3-retry', '$label step3');
    await tap(tester, 's3-punct-${it.correctPunct}', '$label step3');
    expect(find.byKey(const ValueKey('s3-fb-solved')), findsOneWidget);
    expectKeyVisible(tester, 's3-fb-solved', where: '$label step3 정답');
    expectKeyVisible(tester, 's3-next', where: '$label step3 다음');
    await tap(tester, 's3-next', '$label step3');
  }

  expect(find.byKey(const ValueKey('s4-card')), findsOneWidget);
  expectKeyVisible(tester, 's4-card', where: '$label step4 도감');
  expectKeyVisible(tester, 's4-title', where: '$label step4 제목');
  expectKeyVisible(tester, 'reward-bar', where: '$label step4 보상 바');
  _clean(tester, '$label step4');
  await tester.tap(find.byKey(const ValueKey('reward-chip-orb')));
  await settle(tester);
  _clean(tester, '$label 안내 시트');
  expect(find.byKey(const ValueKey('reward-sheet')), findsOneWidget);
  await tester.tap(find.byKey(const ValueKey('reward-sheet-close')));
  await settle(tester);
  _clean(tester, '$label 시트 닫기');
}

void main() {
  setUpAll(loadFonts);

  for (final ch in [...kElemKoChapters, ...kElemKoPlusTerm.chapters]) {
    for (final size in sizes) {
      for (final scale in scales) {
        final label = '${ch.unitCode} ${size.width.toInt()}x${size.height.toInt()} @${scale}x';
        testWidgets('오버플로 0: $label', (tester) async {
          await pumpAt(tester, ChapterFlow(chapter: ch), size, scale: scale);
          await walkChapter(tester, ch, label);
        });
      }
    }
  }

  for (final size in sizes) {
    for (final scale in scales) {
      final label = '${size.width.toInt()}x${size.height.toInt()} @${scale}x';
      testWidgets('오버플로 0 (복습 전용 완료 화면): $label', (tester) async {
        await pumpAt(tester, const CompletionStep(env: ChapterEnv(), result: ChapterResult(step1: 3, step2: 3, step3: 3), reviewOnly: true), size, scale: scale);
        _clean(tester, '$label 복습 완료');
        await tester.tap(find.byKey(const ValueKey('reward-review-only')));
        await settle(tester);
        _clean(tester, '$label 복습 시트');
      });
    }
  }

  tearDownAll(() => debugPrint('오버플로 검증 지점 수: $_checks'));
}
