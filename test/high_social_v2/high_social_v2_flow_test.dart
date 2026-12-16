// 고등 사회 v2 앱 연결(10과목 67단원): 과목 목록 · 노드 순서 · 버튼 흐름 · 홈 → 단원 → 노드 끝까지 실제로 풀기 · 진도 저장 · 보상 훅.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_home_screen.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_progress.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_rewards.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_tracks.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_unit_flow.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/template/template.dart';

import 'high_social_v2_test_helpers.dart';

int _primaries(ScreenSpec s) => s.actions.expand((r) => r).where((a) => a.kind == Act.primary).length;

class _Calls {
  final shards = <String>[];
  final crystals = <String>[];
  final orbs = <String>[];
  HighSocV2RewardHook hook({bool eligible = true}) => HighSocV2RewardHook(
        earnOrb: (amount, {required reason, dedupeKey}) async {
          orbs.add('$dedupeKey+$amount');
          return true;
        },
        earnCrystal: (amount, {required reason, dedupeKey}) async {
          crystals.add('$dedupeKey+$amount');
          return true;
        },
        dropShard: ({required correct, required total, dedupeKey, contentGrade}) async {
          shards.add('$dedupeKey $correct/$total g$contentGrade');
          return 1;
        },
        eligible: (_) async => eligible,
      );
}

/// 인터랙션 게임 노드를 실제 조작으로 끝까지 푼다(슬라이더 +/− · 분류 칸 · 선택) → 「실전 문항으로」.
Future<void> _playGame(WidgetTester tester) async {
  final st = tester.state<GameNodeState>(find.byType(GameNodeScreen));
  final g = st.widget.unit.game!;
  expect(st.phase, GamePhase.intro);
  await tester.tap(find.byKey(const ValueKey('gameStart')));
  await tester.pumpAndSettle();
  expect(st.phase, GamePhase.play);
  switch (g) {
    case SliderGame():
      for (var r = 0; r < g.rounds.length; r++) {
        final target = g.rounds[r].example;
        for (var i = 0; i < target.length; i++) {
          while (st.vals[i] != target[i]) {
            await tester.tap(find.byKey(ValueKey(st.vals[i] < target[i] ? 'sl_${i}_plus' : 'sl_${i}_minus')));
            await tester.pump();
          }
        }
        await tester.tap(find.byKey(const ValueKey('gameJudge')));
        await tester.pumpAndSettle();
        expect(st.lastOk, isTrue);
        await tester.tap(find.byKey(const ValueKey('gameNext')));
        await tester.pumpAndSettle();
      }
    case SortGame():
      for (var r = 0; r < g.cards.length; r++) {
        await tester.tap(find.byKey(ValueKey('bin_${g.cards[r].bin}')));
        await tester.pumpAndSettle();
        expect(st.lastOk, isTrue);
        await tester.tap(find.byKey(const ValueKey('gameNext')));
        await tester.pumpAndSettle();
      }
    case ChoiceGame():
      for (var r = 0; r < g.rounds.length; r++) {
        await tester.tap(find.byKey(ValueKey('opt_${g.rounds[r].options.indexWhere((o) => o.ok)}')));
        await tester.pumpAndSettle();
        expect(st.lastOk, isTrue);
        await tester.tap(find.byKey(const ValueKey('gameNext')));
        await tester.pumpAndSettle();
      }
  }
  expect(st.phase, GamePhase.done);
  expect(st.score, g.total, reason: '모두 맞히면 만점');
  await tester.tap(find.byKey(const ValueKey('gameExit')));
  await tester.pumpAndSettle();
}

/// 지금 화면의 노드를 끝까지 푼다: 보기가 있으면 차례로 눌러 정답을 찾고, 없으면 주 버튼을 누른다.
Future<int> _playNode(WidgetTester tester, {int maxTaps = 120}) async {
  var taps = 0;
  while (taps < maxTaps) {
    if (find.byType(GameNodeScreen).evaluate().isNotEmpty) {
      await _playGame(tester);
      taps++;
      continue;
    }
    if (find.byType(UnitTreeMapScreen).evaluate().isNotEmpty && find.byKey(const ValueKey('hsv2Primary')).evaluate().isEmpty && find.byKey(const ValueKey('hsv2Opt0')).evaluate().isEmpty && find.byKey(const ValueKey('hsv2Opt1')).evaluate().isEmpty) {
      return taps;
    }
    final opt = [for (var i = 0; i < 5; i++) find.byKey(ValueKey('hsv2Opt$i'))].where((f) => f.evaluate().isNotEmpty).firstOrNull;
    if (opt != null) {
      await tester.tap(opt, warnIfMissed: false);
    } else {
      expect(find.byKey(const ValueKey('hsv2Primary')), findsOneWidget, reason: '주 버튼이 있어야 다음으로 넘어간다');
      await tester.tap(find.byKey(const ValueKey('hsv2Primary')), warnIfMissed: false);
    }
    await tester.pumpAndSettle();
    taps++;
  }
  fail('노드를 $maxTaps번 안에 끝내지 못함');
}

void main() {
  setUpAll(loadHighSocV2Fonts);

  test('과목 목록: 사회 5과목 37 + 역사 선택 2과목 12 + 한국사 · 지리 3과목 18 = 10과목 67단원, 준비 중 0', () {
    expect(highSocV2Subjects.length, 10);
    expect(highSocV2AllUnits.length, 67);
    expect({for (final s in highSocV2Subjects) s.id: s.units.length}, {'tongsa': 10, 'ethics': 7, 'soccul': 6, 'polilaw': 7, 'econ': 7, 'eastasia': 6, 'worldhist': 6, 'korhist': 6, 'korgeo': 6, 'worldgeo': 6});
    expect(highSocV2Subjects.where((s) => s.track == HighSocV2Track.history).length, 2);
    expect(highSocV2Subjects.where((s) => s.track == HighSocV2Track.koreaGeo).map((s) => s.id), ['korhist', 'korgeo', 'worldgeo']);
    expect(highSocV2AllUnits.where((u) => u.area == SubjArea.eastasia || u.area == SubjArea.worldhist).where((u) => u.game != null).length, 4, reason: '역사 인터랙션 4종');
    final hgGames = highSocV2AllUnits.where((u) => u.area == SubjArea.korhist || u.area == SubjArea.korgeo || u.area == SubjArea.worldgeo).where((u) => u.game != null).toList();
    expect(hgGames.map((u) => u.badge), ['한사1-03', '한사1-05', '한지1-03', '한지1-05', '세지1-02', '세지1-05'], reason: '한국사 · 지리 인터랙션 6종');
    expect(hgGames.map((u) => u.game!.title).toSet().length, 6);
    expect({for (final s in highSocV2Subjects.where((s) => s.track == HighSocV2Track.koreaGeo)) s.id: s.contentGrade}, {'korhist': 10, 'korgeo': 11, 'worldgeo': 11}, reason: '한국사 고1 · 한지 · 세지 고2');
    expect(highSocV2PendingSubjects, isEmpty, reason: '준비 중 과목 없음');
    final ids = highSocV2AllUnits.map(highSocV2UnitId).toSet();
    expect(ids.length, 67, reason: '단원 id 중복 금지');
    expect(highSocV2AllUnits.every((u) => HighSocV2Keys.owns(HighSocV2Keys.done(u))), isTrue);
    expect(HighSocV2Keys.owns('mid_sci_v2_u01:done'), isFalse);
  });

  test('노드 순서 = 단원 지도(개념 → Step → [게임] → [실전] → 심화), 화면마다 주 버튼 1개', () {
    for (final u in highSocV2AllUnits) {
      final n = highSocV2NodeCount(u);
      final kinds = [for (var i = 0; i < n; i++) highSocV2NodeKind(u, i)];
      expect(kinds.first, HighSocV2NodeKind.concept, reason: u.badge);
      expect(kinds.last, HighSocV2NodeKind.deep, reason: u.badge);
      expect(kinds.where((k) => k == HighSocV2NodeKind.step).length, u.steps.length, reason: u.badge);
      expect(kinds.contains(HighSocV2NodeKind.game), u.game != null, reason: u.badge);
      expect(kinds.contains(HighSocV2NodeKind.mock), u.mock.isNotEmpty, reason: u.badge);
      for (final s in [...u.concept, ...u.deep, for (final st in u.steps) ...st.dialogue]) {
        expect(_primaries(s), 1, reason: '${u.badge} 개념 · 심화 · 자료 소통 화면 주 버튼');
      }
      for (var i = 0; i < u.mock.length; i++) {
        expect(_primaries(mockScreen(u.mock[i], solution: true)), 1, reason: '${u.badge} 실전 ${i + 1} 해설 주 버튼');
        final (opts, ans) = mockOptions(u.mock[i]);
        expect(ans, inInclusiveRange(0, opts.length - 1));
      }
      for (var s = 0; s < u.steps.length; s++) {
        final all = highSocV2AllParams(u.steps[s].rule);
        expect(all.length, greaterThanOrEqualTo(kHighSocV2VariantsPerStep), reason: '${u.badge} Step ${s + 1} 변형 수');
        for (final p in all.take(20)) {
          expect(highSocV2PracticeAnswer(u.steps[s].rule, p), inInclusiveRange(0, 4));
          expect(_primaries(practiceScreen(u, s, p, solution: true, no: 1, total: 3)), 1);
        }
      }
    }
  });

  test('보상 훅: Step · 실전 = 별빛 파편(첫 시도 점수 · 학년), 심화 = 별빛 결정 +1, 완료 = 구슬 +2, 아래 학년은 구슬 · 결정 없음', () async {
    final u = highSocV2AllUnits.firstWhere((e) => e.badge == '통사1-01');
    final n = highSocV2NodeCount(u);
    final c = _Calls();
    final h = c.hook();
    expect(await h.onNodeDone(u, 0, 1), isNull, reason: '개념은 보상 없음');
    expect(await h.onNodeDone(u, 1, 2, correct: 3, total: 3), contains('별빛 파편'));
    expect(c.shards.single, 'high-soc-v2-step:통사1-01:1 3/3 g10');
    expect(await h.onNodeDone(u, n - 1, n), allOf(contains('별빛 결정 +1'), contains('호롱의 구슬 +2')));
    expect(c.crystals.single, 'high-soc-v2-deep:통사1-01+1');
    expect(c.orbs.single, 'high-soc-v2-unit-complete:통사1-01+2');
    final low = _Calls();
    final lh = low.hook(eligible: false);
    final e = highSocV2AllUnits.firstWhere((e) => e.badge == '생윤1-01');
    await lh.onNodeDone(e, highSocV2NodeCount(e) - 1, highSocV2NodeCount(e));
    expect(low.crystals, isEmpty);
    expect(low.orbs, isEmpty);
  });

  testWidgets('홈 화면: 폰 가로 · 태블릿 × 글자 100 %/130 % 넘침 0 (과목 10개 모두)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    for (final size in const [Size(1280, 800), Size(915, 412), Size(800, 360)]) {
      for (final ts in const [1.0, 1.3]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        for (var i = 0; i < highSocV2Subjects.length; i++) {
          await tester.pumpWidget(ProviderScope(child: PilotApp(textScale: ts, home: HighSocV2HomeScreen(key: UniqueKey(), initialSubject: i))));
          await tester.pumpAndSettle();
          final ex = tester.takeException();
          expect(ex, isNull, reason: '${highSocV2Subjects[i].label} @ ${size.width.toInt()}x${size.height.toInt()} x$ts: $ex');
        }
      }
    }
    tester.view.resetPhysicalSize();
  });

  testWidgets('게임 결과 화면 「실전 문항으로」 → 흐름에 점수 전달', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final u = highSocV2AllUnits.firstWhere((e) => e.game != null);
    (int, int)? got;
    await tester.pumpWidget(PilotApp(home: SocFlowScope(onGameDone: (s, t) => got = (s, t), child: GameNodeScreen(unit: u, demo: 3))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('gameExit')));
    expect(got, isNotNull);
    expect(got!.$2, u.game!.total);
  });

  testWidgets('홈 → 과목 탭 → 단원 → 단원 지도 노드 5칸을 실제로 풀어 완료 · 진도 저장 · 보상', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final calls = _Calls();
    final store = HighSocV2ProgressStore();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        highSocV2ProgressProvider.overrideWithValue(store),
        highSocV2RewardHookProvider.overrideWithValue(calls.hook()),
      ],
      child: const PilotApp(home: HighSocV2HomeScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('hsv2Pending_한국사')), findsNothing, reason: '준비 중 칸 없음');
    for (final id in ['korhist', 'korgeo', 'worldgeo']) {
      expect(find.byKey(ValueKey('hsv2Subject_$id')), findsOneWidget);
    }
    // 역사 선택 탭이 실제로 열린다
    await tester.ensureVisible(find.byKey(const ValueKey('hsv2Subject_worldhist')));
    await tester.tap(find.byKey(const ValueKey('hsv2Subject_worldhist')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('hsv2Unit_세사1-01')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('hsv2Subject_tongsa')));
    await tester.tap(find.byKey(const ValueKey('hsv2Subject_tongsa')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('hsv2Unit_통사1-01')));
    await tester.pumpAndSettle();
    final u = highSocV2AllUnits.firstWhere((e) => e.badge == '통사1-01');
    final n = highSocV2NodeCount(u);
    expect(u.game, isNull);
    expect(find.byType(UnitTreeMapScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('hsv2Node1')), findsNothing, reason: '아직 안 연 노드는 잠김');
    for (var i = 0; i < n; i++) {
      await tester.tap(find.byKey(const ValueKey('hsv2NodeStart')));
      await tester.pumpAndSettle();
      expect(find.byType(UnitTreeMapScreen), findsNothing, reason: '노드 $i 화면이 열림');
      await _playNode(tester);
      expect(find.byKey(ValueKey('hsv2Road${i + 1}')), findsOneWidget, reason: '노드 $i 완료 → 지도 다음 칸');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }
    expect(await store.load(u), n);
    expect(calls.shards.length, 3, reason: 'Step 1 · 2 + 실전');
    expect(calls.crystals, ['high-soc-v2-deep:통사1-01+1']);
    expect(calls.orbs, ['high-soc-v2-unit-complete:통사1-01+2']);
    // 마친 노드는 다시 열 수 있고, 다시 마쳐도 보상은 다시 부르지 않는다
    await tester.tap(find.byKey(const ValueKey('hsv2Node0')));
    await tester.pumpAndSettle();
    await _playNode(tester);
    expect(calls.shards.length, 3);
    // 뒤로 → 홈 카드에 완료 표시
    await tester.tap(find.byKey(const ValueKey('hsv2Back')));
    await tester.pumpAndSettle();
    expect(find.text('완료 🏅', findRichText: true), findsOneWidget);
  });

  testWidgets('Step: 틀린 보기는 빨간 표시로 남고 첫 시도 점수에 들어가지 않는다', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final u = highSocV2AllUnits.firstWhere((e) => e.badge == '세사1-01');
    (int, int, int)? done;
    await tester.pumpWidget(PilotApp(
      home: HighSocV2UnitFlowScreen(unit: u, initialDone: 1, random: math.Random(7), onNodeDone: (n, c, t) => done = (n, c, t)),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('hsv2NodeStart')));
    await tester.pumpAndSettle();
    // 자료 소통 넘기기
    for (var d = 0; d < u.steps[0].dialogue.length; d++) {
      await tester.tap(find.byKey(const ValueKey('hsv2Primary')));
      await tester.pumpAndSettle();
    }
    // 매 변형마다 일부러 오답부터 누른다
    for (var v = 0; v < kHighSocV2VariantsPerStep; v++) {
      for (var i = 0; i < 5; i++) {
        final f = find.byKey(ValueKey('hsv2Opt$i'));
        if (f.evaluate().isEmpty) continue;
        await tester.tap(f);
        await tester.pumpAndSettle();
        if (find.byKey(const ValueKey('hsv2Opt0')).evaluate().isEmpty && find.byKey(const ValueKey('hsv2Opt1')).evaluate().isEmpty && find.byKey(const ValueKey('hsv2Opt2')).evaluate().isEmpty && find.byKey(const ValueKey('hsv2Opt3')).evaluate().isEmpty && find.byKey(const ValueKey('hsv2Opt4')).evaluate().isEmpty) break;
      }
      await tester.tap(find.byKey(const ValueKey('hsv2Primary')));
      await tester.pumpAndSettle();
    }
    expect(done, isNotNull);
    expect(done!.$1, 1);
    expect(done!.$3, kHighSocV2VariantsPerStep);
    expect(done!.$2, lessThanOrEqualTo(kHighSocV2VariantsPerStep));
  });

  for (final (id, badge, grade) in const [('korhist', '한사1-03', 10), ('korgeo', '한지1-05', 11), ('worldgeo', '세지1-02', 11)]) {
    testWidgets('홈 → $id 탭 → $badge(인터랙션 포함) 노드 전부 실제로 풀어 완료 · 진도 저장 · 보상(g$grade)', (tester) async {
      // 첫 단원이 아닌 단원은 학습 자유이용권이 있어야 열린다.
      SharedPreferences.setMockInitialValues({
        StorageKeys.directContentUnlocksV1: <String>[LearningPassIds.full('high_soc_v2.$id')],
      });
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      final calls = _Calls();
      final store = HighSocV2ProgressStore();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          highSocV2ProgressProvider.overrideWithValue(store),
          highSocV2RewardHookProvider.overrideWithValue(calls.hook()),
        ],
        child: const PilotApp(home: HighSocV2HomeScreen()),
      ));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(ValueKey('hsv2Subject_$id')));
      await tester.tap(find.byKey(ValueKey('hsv2Subject_$id')));
      await tester.pumpAndSettle();
      final card = find.byKey(ValueKey('hsv2Unit_$badge'));
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      final u = highSocV2AllUnits.firstWhere((e) => e.badge == badge);
      final n = highSocV2NodeCount(u);
      expect(u.game, isNotNull);
      expect(find.byType(UnitTreeMapScreen), findsOneWidget);
      var sawGame = false;
      for (var i = 0; i < n; i++) {
        await tester.tap(find.byKey(const ValueKey('hsv2NodeStart')));
        await tester.pumpAndSettle();
        expect(find.byType(UnitTreeMapScreen), findsNothing, reason: '노드 $i 화면이 열림');
        if (highSocV2NodeKind(u, i) == HighSocV2NodeKind.game) {
          expect(find.byType(GameNodeScreen), findsOneWidget);
          sawGame = true;
        }
        await _playNode(tester, maxTaps: 200);
        expect(find.byKey(ValueKey('hsv2Road${i + 1}')), findsOneWidget, reason: '노드 $i 완료 → 지도 다음 칸');
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }
      expect(sawGame, isTrue);
      expect(await store.load(u), n);
      expect(calls.shards.length, u.steps.length + (u.mock.isNotEmpty ? 1 : 0), reason: 'Step + 실전');
      expect(calls.shards.every((e) => e.endsWith('g$grade')), isTrue, reason: calls.shards.join(' / '));
      expect(calls.crystals, ['high-soc-v2-deep:$badge+1']);
      expect(calls.orbs, ['high-soc-v2-unit-complete:$badge+2']);
      await tester.tap(find.byKey(const ValueKey('hsv2Back')));
      await tester.pumpAndSettle();
      expect(find.text('완료 🏅', findRichText: true), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
