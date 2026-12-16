import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers.dart';

Future<void> playStep1(WidgetTester t) async {
  for (final s in kStoryScenes) {
    await tapAdvance(t, 's1-advance', times: 2);
    await tapKey(t, 's1-choice-${s.answer.word}');
    await tapKey(t, 's1-next');
  }
}

Future<void> playStep2(WidgetTester t) async {
  for (final it in kSentenceItems) {
    await tapAdvance(t, 's2-advance');
    for (var i = 0; i < 4; i++) {
      await tapKey(t, 's2-block-${it.answer[i]}');
    }
    await tapKey(t, 's2-next');
  }
}

Future<void> playStep3(WidgetTester t) async {
  for (final it in kDetectiveItems) {
    await tapAdvance(t, 's3-advance');
    await tapKey(t, 's3-sticker-${it.correctLine}');
    await tapKey(t, 's3-punct-${it.correctPunct}');
    await tapKey(t, 's3-next');
  }
}

void main() {
  setUpAll(loadFonts);

  testWidgets('챕터 전체: 4단계를 지나 도감·보상 바 (완벽 플레이 → 구슬 2 + 파편 2)', (tester) async {
    final steps = <int>[];
    ChapterResult? result;
    await pumpAt(tester, ChapterFlow(onStepChanged: steps.add, onCompleted: (r) => result = r), const Size(1280, 720));
    expect(find.byKey(const ValueKey('chapter-header')), findsOneWidget);
    await playStep1(tester);
    expect(find.text('말덩어리로 문장 만들기'), findsOneWidget);
    await playStep2(tester);
    expect(find.text('표정·말풍선 탐정'), findsWidgets);
    await playStep3(tester);
    expect(steps, [2, 3, 4]);
    expect(result!.correct, 9);
    expect(find.byKey(const ValueKey('s4-card')), findsOneWidget);
    expect(find.text('호롱의 구슬 +2'), findsOneWidget);
    expect(find.text('별빛 파편 +2'), findsOneWidget);
    expect(find.text('첫 도전 정답 9 / 9'), findsOneWidget);
  });

  testWidgets('챕터 전체: 다시 놀기 → 1단계로 돌아가고 점수 초기화', (tester) async {
    await pumpAt(tester, const ChapterFlow(), const Size(1280, 720));
    await playStep1(tester);
    await playStep2(tester);
    await playStep3(tester);
    await tapKey(tester, 's4-replay');
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.byKey(const ValueKey('s1-advance')), findsOneWidget);
  });

  testWidgets('챕터: TTS·효과음 콜백이 흐름 내내 전달된다', (tester) async {
    final speaker = FakeSpeaker();
    final sfx = <ElemKoSfx>{};
    await pumpAt(tester, ChapterFlow(speaker: speaker, onSfx: (s, _) => sfx.add(s)), const Size(1280, 720));
    await tester.tap(find.byKey(const ValueKey('s1-tts-0')));
    await tester.pump();
    expect(speaker.spoken, hasLength(1));
    await playStep1(tester); // 읽는 중에 다음으로 넘어가도 안전(정지 호출)
    expect(speaker.stops, greaterThanOrEqualTo(1));
    await playStep2(tester);
    await playStep3(tester);
    expect(sfx, containsAll([ElemKoSfx.correct, ElemKoSfx.pageTurn, ElemKoSfx.blockSnap, ElemKoSfx.sentenceDone, ElemKoSfx.stickerGet, ElemKoSfx.orbGet, ElemKoSfx.shardGet]));
  });

  test('콘텐츠 점검: 은설/흑설/고양이귀 표현 없음, 자체 창작 문구', () {
    final all = StringBuffer();
    for (final s in kStoryScenes) {
      all.writeln(s.narration);
      for (final c in s.choices) {
        all.writeln('${c.word}${c.reactionNarration}${c.horongSays}');
      }
    }
    for (final d in kDetectiveItems) {
      all.writeln(d.clue);
    }
    final txt = all.toString();
    for (final bad in ['은설', '흑설', '고양이']) {
      expect(txt.contains(bad), isFalse, reason: bad);
    }
  });
}
