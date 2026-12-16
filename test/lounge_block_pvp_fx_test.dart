// 대전 보드 타일 연출이 개인모드와 같은 연출(파편·충격파·떠오르는 글자·함정 낙하)을 내는지 확인한다.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_effects.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_sound.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_board_fx.dart';

void main() {
  Future<(GlobalKey<PvpBoardFxLayerState>, ValueNotifier<Set<LoungeBlockPos>>)> mount(WidgetTester t) async {
    final key = GlobalKey<PvpBoardFxLayerState>();
    final hidden = ValueNotifier<Set<LoungeBlockPos>>(<LoungeBlockPos>{});
    await t.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(width: 400, height: 400, child: PvpBoardFxLayer(key: key, cell: 50, hidden: hidden)),
        ),
      ),
    );
    return (key, hidden);
  }

  testWidgets('깨짐: 파편·충격파·점수/콤보 글자가 나오고 끝나면 정리된다(개인모드와 같은 위젯)', (t) async {
    final (key, _) = await mount(t);
    final res = PvpMoveResult(
      steps: [
        LoungeBlockClearStep(
          combo: 1,
          cleared: const [LoungeBlockPos(1, 1), LoungeBlockPos(2, 1), LoungeBlockPos(1, 2), LoungeBlockPos(2, 2)],
          colors: const [1, 1, 1, 1],
          points: 40,
        ),
        LoungeBlockClearStep(
          combo: 2,
          cleared: const [LoungeBlockPos(5, 5), LoungeBlockPos(6, 5), LoungeBlockPos(5, 6), LoungeBlockPos(6, 6)],
          colors: const [2, 2, 2, 2],
          points: 80,
        ),
      ],
      gained: 120,
      comboEnded: false,
      endedCombo: 0,
    );
    final plan = key.currentState!.play(res);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(LoungeFloatingText), findsWidgets);
    expect(find.text('2 COMBO!'), findsOneWidget);
    expect(plan.shake, greaterThan(0));
    expect(plan.sounds.map((s) => s.$1), contains(LoungeBlockSound.combo2));
    expect(key.currentState!.activeCount, greaterThan(8));
    await t.pump(const Duration(milliseconds: 2500));
    expect(key.currentState!.activeCount, 0);
  });

  testWidgets('함정 낙하: 떨어지는 동안 보드 그림에서 숨기고, 착지 이펙트 뒤 되돌린다', (t) async {
    final (key, hidden) = await mount(t);
    final res = PvpMoveResult(
      steps: const [],
      gained: 0,
      comboEnded: true,
      endedCombo: 0,
      dropped: const [LoungeBlockPos(3, 0), LoungeBlockPos(4, 0)],
      droppedCodes: const [LoungeBlockCell.stone, LoungeBlockCell.steel],
    );
    final plan = key.currentState!.play(res);
    await t.pump();
    expect(hidden.value, {const LoungeBlockPos(3, 0), const LoungeBlockPos(4, 0)});
    expect(find.byType(LoungeObstacleDrop), findsNWidgets(2));
    expect(find.text('STEEL!'), findsNothing); // 착지 시점 전에는 글자가 없다.
    expect(plan.shake, 0.3);
    expect(plan.shakeDelay, greaterThan(Duration.zero));
    expect(plan.sounds.map((s) => s.$1), containsAll([LoungeBlockSound.obstacleLand, LoungeBlockSound.steelGlint]));
    await t.pump(const Duration(milliseconds: 700));
    expect(find.text('STEEL!'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 2500));
    expect(hidden.value, isEmpty);
    expect(key.currentState!.activeCount, 0);
  });
}
