// 인터랙션 게임 동작 테스트: 실제 조작(슬라이더 +/− · 드래그, 카드 분류, 선택) → 판정 · 피드백 · 점수
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'high_social_v2_test_helpers.dart';
import 'package:morpheusmath/features/social/high_v2/common.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/template/template.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/catalog.dart';


void main() {
  setUpAll(loadHighSocV2Fonts);

  final games = [for (final u in allUnits) if (u.game != null) u];

  test('게임 데이터 무결성: 미션마다 정답 예가 실제로 통과 · 처음 값은 통과 못 함', () {
    for (final u in games) {
      final g = u.game!;
      expect(g.intro.length, 2, reason: '${u.badge} 설명 우선 2문단');
      expect(g.intro.join().length, greaterThan(150), reason: '${u.badge} 충분한 설명');
      switch (g) {
        case SliderGame():
          expect(g.rounds.length, greaterThanOrEqualTo(3), reason: '${u.badge} 미션 3개 이상');
          final init = [for (final s in g.sliders) s.init];
          for (final r in g.rounds) {
            expect(r.example.length, g.sliders.length);
            for (var i = 0; i < r.example.length; i++) {
              final s = g.sliders[i];
              expect(r.example[i] >= s.min && r.example[i] <= s.max && (r.example[i] - s.min) % s.step == 0, isTrue, reason: '${u.badge} 정답 예 범위');
            }
            expect(r.check(r.example), isTrue, reason: '${u.badge} 정답 예 통과: ${r.prompt}');
            expect(r.check(init), isFalse, reason: '${u.badge} 처음 값으로는 통과 불가: ${r.prompt}');
            g.view(r.example);
            g.meters(r.example);
          }
        case SortGame():
          expect(g.cards.length, greaterThanOrEqualTo(6), reason: '${u.badge} 카드 6장 이상');
          for (var b = 0; b < g.bins.length; b++) {
            expect(g.cards.any((c) => c.bin == b), isTrue, reason: '${u.badge} 칸 ${g.bins[b]} 에 카드가 하나 이상');
          }
          if (g.scale) expect(g.bins.length, 2);
        case ChoiceGame():
          expect(g.rounds.length, greaterThanOrEqualTo(3));
          expect(g.init.length, g.meters.length);
          for (final r in g.rounds) {
            expect(r.options.where((o) => o.ok).length, 1, reason: '${u.badge} 상황마다 좋은 판단 하나');
            expect(r.options.length, inInclusiveRange(2, 4));
          }
      }
    }
  });

  for (final u in games) {
    testWidgets('${u.badge} 게임 실제 조작 → 판정 · 점수', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(PilotApp(home: GameNodeScreen(unit: u)));
      final st = tester.state<GameNodeState>(find.byType(GameNodeScreen));
      expect(st.phase, GamePhase.intro);
      await tester.tap(find.byKey(const ValueKey('gameStart')));
      await tester.pump();
      expect(st.phase, GamePhase.play);
      final g = u.game!;
      switch (g) {
        case SliderGame():
          // 처음 값 그대로 판정 → 피드백만, 점수 0
          await tester.tap(find.byKey(const ValueKey('gameJudge')));
          await tester.pump();
          expect(st.score, 0);
          expect(st.lastOk, isFalse);
          expect(find.byKey(const ValueKey('gameFeedback')), findsOneWidget);
          // 슬라이더 드래그로 값이 바뀌는지
          final before = st.vals[0];
          await tester.drag(find.byKey(const ValueKey('sl_0')), const Offset(-200, 0));
          await tester.pump();
          expect(st.vals[0], isNot(before), reason: '드래그로 슬라이더 값 변경');
          for (var r = 0; r < g.rounds.length; r++) {
            final target = g.rounds[r].example;
            for (var i = 0; i < target.length; i++) {
              while (st.vals[i] != target[i]) {
                await tester.tap(find.byKey(ValueKey(st.vals[i] < target[i] ? 'sl_${i}_plus' : 'sl_${i}_minus')));
                await tester.pump();
              }
            }
            await tester.tap(find.byKey(const ValueKey('gameJudge')));
            await tester.pump();
            expect(st.lastOk, isTrue, reason: '미션 ${r + 1}');
            await tester.tap(find.byKey(const ValueKey('gameNext')));
            await tester.pump();
          }
          expect(st.score, g.rounds.length - 1, reason: '첫 미션은 한 번 틀려서 점수 없음');
        case SortGame():
          const nextKey = ValueKey('gameNext');
          Finder binButton(int n) => find.byKey(ValueKey('bin_$n'));
          OptState binState(int n) => tester.widget<OptBtn>(
                find.descendant(of: binButton(n), matching: find.byType(OptBtn)),
              ).state;
          for (var r = 0; r < g.cards.length; r++) {
            final card = g.cards[r];
            final target = card.bin;
            expect(st.tries, 0, reason: '다음 카드는 시도 기록 초기화');
            if (r == 0) {
              final wrong = (target + 1) % g.bins.length;
              await tester.tap(binButton(wrong));
              await tester.pump();
              expect(st.lastOk, isFalse);
              expect(st.chosen, wrong);
              expect(st.placed[r], isNull, reason: '재선택 전까지 카드 미배치');
              expect(binState(wrong), OptState.wrong);
              expect(binState(target), OptState.normal);
              expect(st.feedback, contains(g.bins[wrong]));
              expect(st.feedback, isNot(contains(card.why)));
              if (card.retryHint != null) {
                expect(st.feedback, contains(card.retryHint!));
                expect(st.feedback, isNot(contains(g.bins[target])));
              }
              expect(find.byKey(nextKey), findsNothing);
              expect(st.score, 0);
              st.next();
              expect(st.round, 0, reason: '오답 상태에서는 넘길 수 없음');
            }
            await tester.tap(binButton(target));
            await tester.pump();
            expect(st.lastOk, isTrue);
            expect(st.placed[r], target);
            expect(binState(target), OptState.correct);
            expect(st.feedback, contains(card.why));
            expect(st.score, r, reason: '재선택한 첫 카드만 점수 없음');
            await tester.tap(find.byKey(nextKey));
            await tester.pump();
          }
          expect(st.score, g.cards.length - 1);
        case ChoiceGame():
          for (var r = 0; r < g.rounds.length; r++) {
            final ok = g.rounds[r].options.indexWhere((o) => o.ok);
            final pick = r == 0 ? (ok + 1) % g.rounds[r].options.length : ok;
            final before = [...st.meters];
            await tester.tap(find.byKey(ValueKey('opt_$pick')));
            await tester.pump();
            expect(st.lastOk, r != 0);
            final eff = g.rounds[r].options[pick].effects;
            for (final e in eff.entries) {
              expect(st.meters[e.key], (before[e.key] + e.value).clamp(0, 100), reason: '지표 변화 반영');
            }
            await tester.tap(find.byKey(const ValueKey('gameNext')));
            await tester.pump();
          }
          expect(st.score, g.rounds.length - 1);
      }
      expect(st.phase, GamePhase.done);
      expect(find.textContaining('점 만점에', findRichText: true), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('gameRetry')));
      await tester.pump();
      expect(st.phase, GamePhase.intro);
      expect(st.score, 0);
      expect(st.tries, 0);
      expect(st.chosen, isNull);
      expect(st.placed, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}
