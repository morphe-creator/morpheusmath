// 중등 과학: 800×360 · 915×412 · 1280×800 × 글씨 100% · 130% 넘침 0.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/middle/data/mid_science_catalog.dart';
import 'package:morpheusmath/features/science/middle/domain/mid_science_models.dart';
import 'package:morpheusmath/features/science/middle/presentation/games/mid_sci_game_screen.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_dialog_screen.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_home_screen.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_practice_screen.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_unit_map_screen.dart';

import 'mid_science_flow_test.dart' show playPerfect;
import 'mid_science_test_utils.dart';

const sizes = [Size(800, 360), Size(915, 412), Size(1280, 800)];
const scales = [1.0, 1.3];

void main() {
  for (final size in sizes) {
    for (final scale in scales) {
      final tag = '${size.width.toInt()}×${size.height.toInt()} @${(scale * 100).round()}%';

      testWidgets('홈 · 단원 지도 $tag', (tester) async {
        addTearDown(() => resetView(tester));
        final env = await MidSciTestEnv.create();
        for (final g in [1, 2, 3]) {
          await env.pump(tester, MidScienceHomeScreen(initialGrade: g, textScaleModel: fixedScaleModel()), size: size, scale: scale);
          expect(tester.takeException(), isNull, reason: 'home g$g $tag');
        }
        for (final u in MidSciCatalog.allUnits) {
          await env.pump(tester, MidSciUnitMapScreen(unit: u, textScaleModel: fixedScaleModel()), size: size, scale: scale);
          expect(tester.takeException(), isNull, reason: 'map ${u.code} $tag');
        }
      });

      testWidgets('개념 대화 모든 스텝(고르기 전 · 고른 뒤) $tag', (tester) async {
        addTearDown(() => resetView(tester));
        final env = await MidSciTestEnv.create();
        for (final u in MidSciCatalog.allUnits) {
          for (var i = 0; i < u.steps.length; i++) {
            final st = u.steps[i];
            await env.pump(tester, MidSciDialogScreen(key: UniqueKey(), unit: u, initialStep: i, textScaleModel: fixedScaleModel(), onFinished: (_) {}),
                size: size, scale: scale);
            expect(tester.takeException(), isNull, reason: '${st.id} $tag');
            if (st.replies.isNotEmpty) {
              // 가장 긴 반응을 고른다(틀린 확인 답이면 잠긴 단추까지 보임).
              var k = 0;
              for (var j = 1; j < st.replies.length; j++) {
                if (st.replies[j].reaction.length > st.replies[k].reaction.length) k = j;
              }
              await tester.tap(find.byKey(ValueKey('mid-sci-reply-$k')));
              await tester.pump(const Duration(milliseconds: 400));
              expect(tester.takeException(), isNull, reason: '${st.id} reply $k $tag');
            }
          }
        }
      });

      testWidgets('연습 모든 문항(채점 · 해설 펼침) $tag', (tester) async {
        addTearDown(() => resetView(tester));
        final env = await MidSciTestEnv.create();
        for (final u in MidSciCatalog.allUnits) {
          for (var s = 0; s < 2; s++) {
            for (var i = 0; i < u.sets[s].problems.length; i++) {
              final p = u.sets[s].problems[i];
              await env.pump(tester, MidSciPracticeScreen(key: UniqueKey(), unit: u, setIndex: s, initialProblem: i, textScaleModel: fixedScaleModel()),
                  size: size, scale: scale);
              expect(tester.takeException(), isNull, reason: '${p.id} $tag');
              final f = find.byKey(ValueKey('mid-sci-choice-${(p.answer + 1) % 5}'));
              await tester.ensureVisible(f);
              await tester.tap(f);
              await tester.pump(const Duration(milliseconds: 400));
              expect(tester.takeException(), isNull, reason: '${p.id} answered $tag');
            }
          }
        }
      });

      testWidgets('인터랙션 시작 · 결과 $tag', (tester) async {
        addTearDown(() => resetView(tester));
        for (final u in MidSciCatalog.allUnits) {
          final env = await MidSciTestEnv.create();
          await env.pump(tester, MidSciGameScreen(key: UniqueKey(), unit: u, textScaleModel: fixedScaleModel()), size: size, scale: scale);
          expect(tester.takeException(), isNull, reason: '${u.game.id} $tag');
          await playPerfect(tester, u.game);
          expect(tester.takeException(), isNull, reason: '${u.game.id} result $tag');
          expect(find.byKey(const ValueKey('mid-sci-result')), findsOneWidget, reason: u.game.id);
          if (u.game is MidSciLabGame) continue;
        }
      });
    }
  }
}
