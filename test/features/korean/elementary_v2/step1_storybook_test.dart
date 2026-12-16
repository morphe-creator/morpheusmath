import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('그림책: 엉뚱 오답 → 코믹 반응 → 다시 고르기 → 정답 → 다음 장면 (3장면)', (tester) async {
    final sfx = <String>[];
    int? done;
    await pumpAt(tester, StorybookStep(env: ChapterEnv(onSfx: (s, d) => sfx.add('${s.name}:$d')), onDone: (n) => done = n), const Size(1280, 720));

    for (var i = 0; i < kStoryScenes.length; i++) {
      final scene = kStoryScenes[i];
      expect(find.text('${i + 1} / 3'), findsOneWidget);
      expect(find.text(scene.narration), findsOneWidget);
      // 빨간 X / 오답 아이콘 없음
      expect(find.byIcon(Icons.close), findsNothing);
      expect(find.byIcon(Icons.cancel), findsNothing);

      await tapAdvance(tester, 's1-advance', times: 2);
      final wrongs = scene.choices.where((c) => !c.correct).toList();
      for (final w in wrongs) {
        await tapKey(tester, 's1-choice-${w.word}');
        // 코믹 반응 + 호롱이 다시 고르기 유도 + 장면 말풍선
        expect(find.byKey(const ValueKey('s1-reaction')), findsOneWidget);
        expect(find.text(w.reactionNarration), findsNWidgets(2)); // 장면 말풍선 + 해설 카드
        expect(find.text(w.horongSays), findsOneWidget);
        expect(find.byKey(const ValueKey('s1-next')), findsNothing);
        expect(find.byKey(const ValueKey('s1-praise')), findsNothing);
        await tapKey(tester, 's1-retry');
        // 다시 고를 수 있다
        expect(tester.widget<Semantics>(find.descendant(of: find.byKey(ValueKey('s1-choice-${scene.answer.word}')), matching: find.byType(Semantics)).first).properties.enabled, isTrue);
      }
      await tapKey(tester, 's1-choice-${scene.answer.word}');
      expect(find.byKey(const ValueKey('s1-praise')), findsOneWidget);
      expect(find.byKey(const ValueKey('s1-reaction')), findsNothing);
      expect(find.text(scene.answer.horongSays), findsOneWidget);
      await tapKey(tester, 's1-next');
    }
    // 매 장면 엉뚱 오답을 먼저 골랐으니 첫 도전 정답 0
    expect(done, 0);
    expect(sfx.where((e) => e.startsWith('funnyWrong')).length, 6);
    expect(sfx.where((e) => e.startsWith('correct')).length, 3);
    expect(sfx.where((e) => e.startsWith('pageTurn')).length, 3);
  });

  testWidgets('그림책: 첫 시도 정답이면 점수 3', (tester) async {
    int? done;
    await pumpAt(tester, StorybookStep(env: const ChapterEnv(), onDone: (n) => done = n), const Size(1280, 720));
    for (final s in kStoryScenes) {
      await tapAdvance(tester, 's1-advance', times: 2);
      await tapKey(tester, 's1-choice-${s.answer.word}');
      await tapKey(tester, 's1-next');
    }
    expect(done, 3);
  });

  testWidgets('장면 1: 필수 문구와 정답/오답 구성', (tester) async {
    final s = kStoryScenes[0];
    expect(s.answer.word, '깡충깡충');
    expect(s.choices.where((c) => !c.correct).map((c) => c.word), containsAll(['엉금엉금', '어슬렁어슬렁']));
    final slow = s.choices.firstWhere((c) => c.word == '엉금엉금');
    expect(slow.reactionNarration, '어? 토끼가 거북이처럼 엉금엉금 기어가네!');
    expect(slow.horongSays, contains('히히, 진짜 느리다!'));
    expect(slow.horongSays, contains('다시 골라 볼까?'));
    expect(kStoryScenes[1].answer.word, '주룩주룩');
    expect(kStoryScenes[1].choices.where((c) => !c.correct).map((c) => c.word), containsAll(['바삭바삭', '부릉부릉']));
    expect(kStoryScenes[2].answer.word, '동글동글 주먹밥');
    expect(kStoryScenes[2].choices.where((c) => !c.correct).map((c) => c.word), containsAll(['뾰족뾰족 주먹밥', '흐물흐물 주먹밥']));
  });

  testWidgets('읽어주기(TTS) 버튼: 토글·상태 콜백·낭독기 연동', (tester) async {
    final speaker = FakeSpeaker();
    final states = <String>[];
    await pumpAt(tester, StorybookStep(env: ChapterEnv(speaker: speaker, onTtsState: (t, p) => states.add('$p:$t')), onDone: (_) {}), const Size(1280, 720));
    // 글자 없이 스피커 아이콘만. 접근성 라벨·툴팁은 유지.
    expect(find.text('읽어 줘요'), findsNothing);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    expect(find.byTooltip('읽어 줘요'), findsOneWidget);
    expect(find.bySemanticsLabel('읽어 줘요'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('s1-tts-0')));
    await tester.pump();
    expect(speaker.spoken, [kStoryScenes[0].readAloud]);
    expect(find.text('멈춤'), findsNothing);
    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
    expect(find.byTooltip('멈춤'), findsOneWidget);
    expect(find.bySemanticsLabel('멈춤'), findsOneWidget);
    expect(states.last, startsWith('true:'));
    // 다시 누르면 멈춤
    await tester.tap(find.byKey(const ValueKey('s1-tts-0')));
    await tester.pump();
    expect(speaker.stops, 1);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    expect(find.byTooltip('읽어 줘요'), findsOneWidget);
    expect(states.last, startsWith('false:'));
    // 끝까지 읽으면 자동으로 원래 상태
    await tester.tap(find.byKey(const ValueKey('s1-tts-0')));
    await tester.pump();
    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
    expect(find.byTooltip('멈춤'), findsOneWidget);
    speaker.finish();
    await tester.pump();
    await tester.pump();
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    expect(find.byTooltip('읽어 줘요'), findsOneWidget);
    expect(states.where((e) => e.startsWith('true:')).length, 2);
  });
}
