// 고등 통합과학: 화면 흐름(대화 → 연습 → 인터랙션 → 보상).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_catalog.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_progress.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/games/high_is_game_screen.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_dialog_screen.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_home_screen.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_practice_screen.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_widgets.dart';

import 'high_int_science_test_utils.dart';

HighIntSciUnit _unitWith<T extends HighIntSciGame>() => HighIntSciCatalog.allUnits.firstWhere((u) => u.game is T);

/// 게임을 실수 없이 끝까지 푼다.
Future<void> playPerfect(WidgetTester tester, HighIntSciGame game) async {
  switch (game) {
    case final HighIntSciLabGame g:
      for (final r in g.rounds) {
        await tapKey(tester, 'high-is-lab-value-${g.values.indexOf(r.answer)}');
        await tapKey(tester, 'high-is-lab-run');
        expect(find.byKey(const ValueKey('high-is-lab-next')), findsOneWidget);
        await tapKey(tester, 'high-is-lab-next');
      }
    case final HighIntSciSortGame g:
      for (var i = 0; i < g.items.length; i++) {
        final card = tester.widget<Text>(find.descendant(of: find.byKey(const ValueKey('high-is-sort-card')), matching: find.byType(Text)));
        final item = g.items.firstWhere((e) => e.text == card.data);
        await tapKey(tester, 'high-is-sort-bin-${item.bin}');
      }
    case final HighIntSciMatchGame g:
      for (var l = 0; l < g.pairs.length; l++) {
        await tapKey(tester, 'high-is-match-left-$l');
        for (var r = 0; r < g.pairs.length; r++) {
          final f = find.descendant(of: find.byKey(ValueKey('high-is-match-right-$r')), matching: find.text(g.pairs[l].$2));
          if (f.evaluate().isNotEmpty) {
            await tapKey(tester, 'high-is-match-right-$r');
            break;
          }
        }
      }
    case final HighIntSciOrderGame g:
      for (final s in g.items) {
        final f = find.widgetWithText(HighIntSciButton, s);
        await tester.ensureVisible(f);
        await tester.tap(f);
        await settle(tester);
      }
  }
  await settle(tester);
}

void main() {
  tearDown(() {});

  testWidgets('개념 대화: 고르기 → 반응 → 다음, 확인 스텝은 틀린 단추가 잠김, 마무리에서 연습으로', (tester) async {
    addTearDown(() => resetView(tester));
    final env = await HighIntSciTestEnv.create();
    final u = HighIntSciCatalog.allUnits[1];
    HighIntSciDialogExit? exit;
    await env.pump(tester, HighIntSciDialogScreen(unit: u, textScaleModel: fixedScaleModel(), onFinished: (e) => exit = e));
    var sawWrongLock = false;
    for (var i = 0; i < u.steps.length; i++) {
      final st = u.steps[i];
      expect(find.text('${i + 1} / ${u.steps.length}'), findsOneWidget);
      expect(find.byKey(const ValueKey('high-is-formula')), st.formula == null ? findsNothing : findsOneWidget);
      if (st.kind == HighIntSciStepKind.finale) break;
      expect(find.byKey(const ValueKey('high-is-next')), findsNothing);
      if (st.kind == HighIntSciStepKind.check) {
        final wrong = st.replies.indexWhere((r) => r.correct == false);
        await tapKey(tester, 'high-is-reply-$wrong');
        expect(find.text(st.replies[wrong].reaction), findsOneWidget);
        expect(find.byIcon(Icons.close_rounded), findsOneWidget);
        expect(find.byKey(const ValueKey('high-is-next')), findsNothing);
        sawWrongLock = true;
        await tapKey(tester, 'high-is-reply-${st.replies.indexWhere((r) => r.correct == true)}');
      } else {
        await tapKey(tester, 'high-is-reply-1');
        expect(find.text(st.replies[1].reaction), findsOneWidget);
      }
      await tapKey(tester, 'high-is-next');
    }
    expect(sawWrongLock, isTrue);
    expect(env.prefs.getBool(HighIntSciKeys.concept(u.id)), isTrue);
    await tapKey(tester, 'high-is-finale-practice');
    expect(exit, HighIntSciDialogExit.practice);
  });

  testWidgets('연습: 6문항 모두 맞히면 통과 · 최고 점수 저장', (tester) async {
    addTearDown(() => resetView(tester));
    final env = await HighIntSciTestEnv.create();
    final u = HighIntSciCatalog.allUnits[4];
    await env.pump(tester, HighIntSciPracticeScreen(unit: u, setIndex: 1, textScaleModel: fixedScaleModel()));
    for (final p in u.sets[1].problems) {
      expect(find.byKey(const ValueKey('high-is-prompt')), findsOneWidget);
      expect(find.byKey(const ValueKey('high-is-graph')), p.graph == null ? findsNothing : findsOneWidget);
      expect(find.byKey(const ValueKey('high-is-table')), p.table == null ? findsNothing : findsOneWidget);
      expect(find.byKey(const ValueKey('high-is-bogi')), p.statements.isEmpty ? findsNothing : findsOneWidget);
      for (var k = 0; k < p.statements.length; k++) {
        expect(find.text(p.statements[k]), findsOneWidget);
      }
      expect(find.byType(Image), findsNothing, reason: '문제 화면에는 그림(풀이 단서) 없음');
      await tapKey(tester, 'high-is-choice-${p.answer}');
      expect(find.text('정답이에요!'), findsOneWidget);
      await tapKey(tester, 'high-is-practice-next');
    }
    expect(find.text('6문항 중 6문항 정답'), findsOneWidget);
    expect(env.prefs.getInt(HighIntSciKeys.set(u.id, 2)), 6);
  });

  testWidgets('연습: 오답이면 정답 번호와 해설', (tester) async {
    addTearDown(() => resetView(tester));
    final env = await HighIntSciTestEnv.create();
    final u = HighIntSciCatalog.allUnits[9];
    final p = u.sets[0].problems.first;
    await env.pump(tester, HighIntSciPracticeScreen(unit: u, setIndex: 0, textScaleModel: fixedScaleModel()));
    await tapKey(tester, 'high-is-choice-${(p.answer + 1) % 5}');
    expect(find.textContaining('정답은'), findsOneWidget);
    expect(find.text(p.explain), findsOneWidget);
  });

  for (final kind in ['lab', 'sort', 'match', 'order']) {
    testWidgets('인터랙션 $kind: 실수 없이 끝내면 별 3 + 구슬 +1', (tester) async {
      addTearDown(() => resetView(tester));
      final env = await HighIntSciTestEnv.create();
      final u = switch (kind) {
        'lab' => _unitWith<HighIntSciLabGame>(),
        'sort' => _unitWith<HighIntSciSortGame>(),
        'match' => _unitWith<HighIntSciMatchGame>(),
        _ => _unitWith<HighIntSciOrderGame>(),
      };
      await env.pump(tester, HighIntSciGameScreen(unit: u, textScaleModel: fixedScaleModel()), size: const Size(1280, 800));
      await playPerfect(tester, u.game);
      expect(find.byKey(const ValueKey('high-is-result')), findsOneWidget);
      expect(find.text('완벽해요!'), findsOneWidget);
      expect(find.textContaining('호롱의 구슬 +1'), findsOneWidget);
      expect(env.prefs.getInt(HighIntSciKeys.game(u.id)), 3);
      expect(env.wallet.balance, 1);
    });
  }

  testWidgets('인터랙션: 실수하면 도움말, 실수 3번이면 별 1 · 구슬 없음', (tester) async {
    addTearDown(() => resetView(tester));
    final env = await HighIntSciTestEnv.create();
    final u = _unitWith<HighIntSciLabGame>();
    final g = u.game as HighIntSciLabGame;
    await env.pump(tester, HighIntSciGameScreen(unit: u, textScaleModel: fixedScaleModel()), size: const Size(1280, 800));
    final wrong = g.values.indexWhere((v) => v != g.rounds.first.answer);
    await tapKey(tester, 'high-is-lab-value-$wrong');
    for (var k = 0; k < 3; k++) {
      await tapKey(tester, 'high-is-lab-run');
    }
    expect(find.byKey(const ValueKey('high-is-lab-feedback')), findsOneWidget);
    // 나머지는 바르게
    for (var i = 0; i < g.rounds.length; i++) {
      await tapKey(tester, 'high-is-lab-value-${g.values.indexOf(g.rounds[i].answer)}');
      await tapKey(tester, 'high-is-lab-run');
      await tapKey(tester, 'high-is-lab-next');
    }
    expect(find.byKey(const ValueKey('high-is-result')), findsOneWidget);
    expect(find.byKey(const ValueKey('high-is-reward')), findsNothing);
    expect(env.prefs.getInt(HighIntSciKeys.game(u.id)), 1);
    expect(env.wallet.balance, 0);
  });

  testWidgets('단원 4칸 완료 → 구슬 +2 · 공용 아이템(한 번만)', (tester) async {
    addTearDown(() => resetView(tester));
    final u = _unitWith<HighIntSciSortGame>();
    final env = await HighIntSciTestEnv.create({
      HighIntSciKeys.concept(u.id): true,
      HighIntSciKeys.set(u.id, 1): 5,
      HighIntSciKeys.set(u.id, 2): 4,
    });
    await env.pump(tester, HighIntSciGameScreen(unit: u, textScaleModel: fixedScaleModel()), size: const Size(1280, 800));
    await playPerfect(tester, u.game);
    expect(find.textContaining('단원 완료 호롱의 구슬 +2'), findsOneWidget);
    expect(env.wallet.balance, 3);
    expect(env.items.granted, hasLength(1));
    await tapKey(tester, 'high-is-game-retry');
    await playPerfect(tester, u.game);
    expect(find.byKey(const ValueKey('high-is-reward')), findsNothing);
    expect(env.wallet.balance, 3);
  });

  testWidgets('홈 → 학년 탭 → 단원 지도 → 개념 대화', (tester) async {
    addTearDown(() => resetView(tester));
    // 2단원은 학습 자유이용권이 있어야 열린다.
    final env = await HighIntSciTestEnv.create({
      StorageKeys.directContentUnlocksV1: <String>[LearningPassIds.full('high_int_sci_g2')],
    });
    await env.pump(tester, HighIntScienceHomeScreen(textScaleModel: fixedScaleModel()));
    expect(find.text('고등 통합과학 학습소'), findsOneWidget);
    await tapKey(tester, 'high-is-grade-2');
    final u = HighIntSciCatalog.grade(2).units[1];
    await tapKey(tester, 'high-is-unit-${u.id}');
    expect(find.text('통합과학2 · ${u.title}'), findsOneWidget);
    expect(find.byKey(const ValueKey('high-is-node-2')), findsOneWidget);
    await tapKey(tester, 'high-is-node-0');
    expect(find.byType(HighIntSciDialogScreen), findsOneWidget);
    expect(find.text('1 / ${u.steps.length}'), findsOneWidget);
  });
}
