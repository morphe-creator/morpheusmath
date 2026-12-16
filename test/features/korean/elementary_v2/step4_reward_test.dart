import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('완료: 도감 카드 + 보상 바(구슬·별빛 파편) + 칩 탭 → 블록게임 안내 시트', (tester) async {
    final sfx = <String>[];
    final tapped = <String>[];
    await pumpAt(
      tester,
      CompletionStep(
        env: ChapterEnv(onSfx: (s, d) => sfx.add('${s.name}:$d')),
        result: const ChapterResult(step1: 3, step2: 3, step3: 2),
        onRewardTap: (r) => tapped.add(r.name),
      ),
      const Size(1280, 720),
    );
    expect(find.byKey(const ValueKey('s4-card')), findsOneWidget);
    expect(find.text('「숲속 소풍」 동화 도감 카드를 얻었어요!'), findsOneWidget);
    expect(find.text('숲속 소풍'), findsOneWidget); // 카드 이름표
    expect(find.text('첫 도전 정답 8 / 9'), findsOneWidget);
    expect(find.byKey(const ValueKey('reward-bar')), findsOneWidget);
    expect(find.text('호롱의 구슬 +2'), findsOneWidget);
    expect(find.text('별빛 파편 +1'), findsOneWidget);
    expect(find.text('숲속 소풍 챕터를 끝까지 마쳤어요'), findsOneWidget); // 사유
    expect(find.text('첫 도전으로 8/9개 맞혔어요'), findsOneWidget);
    expect(sfx, contains('stickerGet:$kChapterId'));
    expect(sfx.any((e) => e.startsWith('orbGet')), isTrue);
    expect(sfx.any((e) => e.startsWith('shardGet')), isTrue);

    expect(find.byKey(const ValueKey('reward-sheet')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('reward-chip-orb')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('reward-sheet')), findsOneWidget);
    expect(find.text(kOrbGuideTitle), findsOneWidget);
    expect(find.textContaining('블록게임'), findsWidgets);
    expect(find.textContaining('대항해'), findsNothing); // 초등은 블록게임 안내만
    expect(tapped, ['호롱의 구슬']);

    await tester.tap(find.byKey(const ValueKey('reward-sheet-close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('reward-sheet')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('reward-chip-shard')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('reward-sheet')), findsOneWidget);
    expect(tapped, ['호롱의 구슬', '별빛 파편']);
  });

  testWidgets('완료: 복습 전용이면 보상 칩 없이 안내 문구', (tester) async {
    await pumpAt(tester, const CompletionStep(env: ChapterEnv(), result: ChapterResult(step1: 3, step2: 3, step3: 3), reviewOnly: true), const Size(1280, 720));
    expect(find.byKey(const ValueKey('reward-chip-orb')), findsNothing);
    expect(find.text(kReviewOnlyText), findsOneWidget);
    expect(find.byKey(const ValueKey('s4-card')), findsOneWidget); // 도감은 그대로
  });

  test('보상 규칙: 구슬 +2는 항상, 별빛 파편은 첫 도전 정답률로', () {
    List<RewardItem> r(int c) => buildRewards(ChapterResult(step1: c.clamp(0, 3), step2: (c - 3).clamp(0, 3), step3: (c - 6).clamp(0, 3)));
    expect(r(9).map((e) => '${e.kind.name}${e.qty}'), ['orb2', 'shard2']);
    expect(r(6).map((e) => '${e.kind.name}${e.qty}'), ['orb2', 'shard1']);
    expect(r(2).map((e) => '${e.kind.name}${e.qty}'), ['orb2']);
    expect(buildRewards(const ChapterResult(step1: 3, step2: 3, step3: 3), reviewOnly: true), isEmpty);
    expect(buildRewards(const ChapterResult(step1: 0, step2: 0, step3: 0), shardDrop: (_) => 3).last.qty, 3);
  });
}
