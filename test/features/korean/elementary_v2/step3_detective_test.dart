import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  Text bubble(WidgetTester t) => t.widget<Text>(find.byKey(const ValueKey('s3-bubble-text')));

  testWidgets('탐정: 대사 스티커와 문장부호를 말풍선에 붙인다 (3문항, 오답은 코믹 반응)', (tester) async {
    final sfx = <String>[];
    int? done;
    await pumpAt(tester, DetectiveStep(env: ChapterEnv(onSfx: (s, d) => sfx.add(s.name)), onDone: (n) => done = n), const Size(1280, 720));
    expect(bubble(tester).data, '…');

    await tapAdvance(tester, 's3-advance');
    // 1) 속상한 다람쥐: 엉뚱한 대사 → 코믹 반응
    await tapKey(tester, 's3-sticker-1');
    expect(bubble(tester).data, '야호, 소풍 간다');
    expect(find.byKey(const ValueKey('s3-fb-oops')), findsOneWidget);
    expect(find.textContaining('도시락이 떨어졌는데 신이 날까요?'), findsOneWidget);
    // 맞는 대사 → 문장부호 안내
    await tapKey(tester, 's3-retry');
    await tapKey(tester, 's3-sticker-0');
    expect(find.byKey(const ValueKey('s3-fb-nudge')), findsOneWidget);
    // 틀린 문장부호 !
    await tapKey(tester, 's3-punct-!');
    expect(bubble(tester).data, '아이고, 도시락이 떨어졌어!');
    expect(find.byKey(const ValueKey('s3-fb-oops')), findsOneWidget);
    expect(find.textContaining('속상할 땐 조용히 말할 것 같아요'), findsOneWidget);
    await tapKey(tester, 's3-retry');
    await tapKey(tester, 's3-punct-.');
    expect(find.byKey(const ValueKey('s3-fb-solved')), findsOneWidget);
    expect(bubble(tester).data, '아이고, 도시락이 떨어졌어.');
    expect(find.textContaining('마침표(.)'), findsOneWidget);
    await tapKey(tester, 's3-next');

    // 2) 깜짝 놀란 토끼: 첫 시도 정답
    expect(find.text('2 / 3'), findsOneWidget);
    await tapAdvance(tester, 's3-advance');
    await tapKey(tester, 's3-sticker-1');
    await tapKey(tester, 's3-punct-!');
    expect(bubble(tester).data, '우아, 무지개다!');
    expect(find.byKey(const ValueKey('s3-fb-solved')), findsOneWidget);
    await tapKey(tester, 's3-next');

    // 3) 길 잃은 아기 곰에게 묻는 호롱이: 물음표
    expect(find.text('3 / 3'), findsOneWidget);
    await tapAdvance(tester, 's3-advance');
    await tapKey(tester, 's3-punct-?'); // 대사보다 먼저 눌러도 괜찮다
    expect(find.byKey(const ValueKey('s3-fb-nudge')), findsOneWidget);
    await tapKey(tester, 's3-sticker-1');
    expect(bubble(tester).data, '아기 곰아, 어디로 가고 싶니?');
    expect(find.byKey(const ValueKey('s3-fb-solved')), findsOneWidget);
    expect(find.textContaining('물음표(?)'), findsOneWidget);
    await tapKey(tester, 's3-next');
    expect(done, 2);
    expect(sfx.where((e) => e == 'funnyWrong').length, 2);
  });

  testWidgets('탐정 데이터: 느낌표·물음표·마침표가 모두 한 번씩 정답', (tester) async {
    expect(kDetectiveItems.map((e) => e.correctPunct).toSet(), {'!', '?', '.'});
    expect(kDetectiveItems.map((e) => e.art), [ArtScene.squirrelSad, ArtScene.rainbowBunny, ArtScene.bearLost]);
    for (final it in kDetectiveItems) {
      expect(it.lines.length, 3);
      for (var i = 0; i < 3; i++) {
        if (i != it.correctLine) expect(it.lineOops[i], isNotNull);
      }
      for (final p in kPunctMarks.where((p) => p != it.correctPunct)) {
        expect(it.punctOops[p], isNotNull);
      }
    }
  });
}
