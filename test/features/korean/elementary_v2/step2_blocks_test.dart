import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers.dart';

Future<void> fill(WidgetTester tester, List<String> blocks) async {
  for (final b in blocks) {
    await tapKey(tester, 's2-block-$b');
  }
}

void main() {
  setUpAll(loadFonts);

  testWidgets('말덩어리: 엉뚱 문장 → 코믹 반응 → 바꿔 끼우기 → 완성 → TTS', (tester) async {
    final sfx = <String>[];
    final speaker = FakeSpeaker();
    int? done;
    await pumpAt(tester, SentenceBlocksStep(env: ChapterEnv(speaker: speaker, onSfx: (s, d) => sfx.add(s.name)), onDone: (n) => done = n), const Size(1280, 720));

    await tapAdvance(tester, 's2-advance');
    // 1문항: 엉뚱 조합 (요구 예시 문장)
    await fill(tester, ['다람쥐가', '연못에서', '깡충깡충', '낮잠을 잤어요']);
    expect(find.byKey(const ValueKey('s2-funny')), findsOneWidget);
    expect(find.text('다람쥐가 연못에서 깡충깡충 낮잠을 잤어요? 어라, 조금 이상한데?'), findsOneWidget);
    expect(find.byKey(const ValueKey('s2-success')), findsNothing);
    expect(find.byIcon(Icons.close), findsNothing);

    // 다시 만들기 후, 틀린 칸을 비우고 올바른 말덩어리를 넣는다
    await tapKey(tester, 's2-retry');
    expect(find.byKey(const ValueKey('s2-block-아기 토끼가')), findsOneWidget);
    await tapKey(tester, 's2-slot-0');
    expect(find.byKey(const ValueKey('s2-funny')), findsNothing);
    await tapKey(tester, 's2-slot-1');
    await tapKey(tester, 's2-slot-3');
    await fill(tester, ['아기 토끼가']); // 누가
    expect(find.byKey(const ValueKey('s2-funny')), findsNothing);
    await fill(tester, ['풀밭에서']);
    await fill(tester, ['뛰어갔어요']);
    expect(find.byKey(const ValueKey('s2-success')), findsOneWidget);
    expect(find.text('아기 토끼가 풀밭에서 깡충깡충 뛰어갔어요.'), findsOneWidget);
    expect(sfx, contains('sentenceDone'));
    expect(sfx, contains('funnyWrong'));

    // 완성 문장 읽어주기
    await tester.tap(find.byKey(const ValueKey('s2-tts-0')));
    await tester.pump();
    expect(speaker.spoken.last, '아기 토끼가 풀밭에서 깡충깡충 뛰어갔어요.');
    speaker.finish();
    await tester.pump();

    await tapKey(tester, 's2-next');
    // 2·3문항은 첫 시도 정답
    for (var i = 1; i < kSentenceItems.length; i++) {
      await tapAdvance(tester, 's2-advance');
      await fill(tester, kSentenceItems[i].answer);
      expect(find.byKey(const ValueKey('s2-success')), findsOneWidget);
      await tapKey(tester, 's2-next');
    }
    expect(done, 2); // 1문항만 첫 도전 실패
  });

  testWidgets('말덩어리: 같은 블록을 다시 누르면 빼기, 같은 색 칸은 교체', (tester) async {
    await pumpAt(tester, SentenceBlocksStep(env: const ChapterEnv(), onDone: (_) {}), const Size(1280, 720));
    await tapAdvance(tester, 's2-advance');
    await fill(tester, ['아기 토끼가']);
    expect(find.descendant(of: find.byKey(const ValueKey('s2-slot-0')), matching: find.text('아기 토끼가')), findsOneWidget);
    await fill(tester, ['다람쥐가']);
    expect(find.descendant(of: find.byKey(const ValueKey('s2-slot-0')), matching: find.text('다람쥐가')), findsOneWidget);
    await fill(tester, ['다람쥐가']);
    expect(find.descendant(of: find.byKey(const ValueKey('s2-slot-0')), matching: find.text('다람쥐가')), findsNothing);
  });

  testWidgets('말덩어리 색: 누가 하늘색 · 어디서 연두색 · 어떻게 노란색 · 무엇을 했어요 살구색', (tester) async {
    await pumpAt(tester, SentenceBlocksStep(env: const ChapterEnv(), onDone: (_) {}), const Size(1280, 720));
    await tapAdvance(tester, 's2-advance');
    Color colorOf(String key) {
      final box = tester.widget<DecoratedBox>(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(DecoratedBox)).first);
      return (box.decoration as BoxDecoration).color!;
    }

    expect(colorOf('s2-block-아기 토끼가'), const Color(0xFFBFE4FF));
    expect(colorOf('s2-block-풀밭에서'), const Color(0xFFCFF0A8));
    expect(colorOf('s2-block-깡충깡충'), const Color(0xFFFFE680));
    expect(colorOf('s2-block-뛰어갔어요'), const Color(0xFFFFCFAE));
  });

  testWidgets('말덩어리 데이터: 정답이 후보에 있고 어색 힌트가 있다', (tester) async {
    for (final it in kSentenceItems) {
      for (var i = 0; i < 4; i++) {
        final k = BlockKind.values[i];
        expect(it.pool[k], contains(it.answer[i]));
        expect(it.pool[k]!.length, 3);
        for (final b in it.pool[k]!.where((b) => b != it.answer[i])) {
          expect(it.oddNotes[b], isNotNull, reason: b);
        }
      }
    }
  });
}
