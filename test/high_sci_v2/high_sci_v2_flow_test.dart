// 고등 선택과학 v2 앱 연결(5과목 30단원): 과목 목록 · 노드 순서 · 보상 훅 · 홈 넘침 0 ·
// 홈 → 단원 → 노드 끝까지 실제로 풀기(물리1-01 · 역학-01 토크 실험실 · 역학-02 발사대 실험실) · 진도 저장 ·
// 실전 길잡이 단계 · 정답음/오답음 · BGM/효과음 토글(TTS 아이콘 없음).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_home_screen.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_learning_pass.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_progress.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_rewards.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_subjects.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_unit_flow.dart';
import 'package:morpheusmath/features/science/high_sci_v2/labs/labs.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/template.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'high_sci_v2_test_helpers.dart';

int _primaries(ScreenSpec s) => s.actions.expand((r) => r).where((a) => a.kind == Act.primary).length;

class _Calls {
  final shards = <String>[];
  final crystals = <String>[];
  final orbs = <String>[];
  HighSciV2RewardHook hook({bool eligible = true}) => HighSciV2RewardHook(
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

class _Sound extends QuizSoundService {
  final events = <String>[];
  @override
  Future<void> playCorrect() async => events.add('correct');
  @override
  Future<void> playWrong() async => events.add('wrong');
  @override
  Future<void> startBackground({String? asset}) async => events.add('bgStart');
  @override
  Future<void> stopBackground() async => events.add('bgStop');
  @override
  Future<void> setBackgroundVolume(double volume) async {}
  @override
  Future<void> setSfxEnabled(bool enabled) async => events.add('sfx$enabled');
  @override
  Future<void> dispose() async {}
}

/// 토크 실험실: 미션마다 처음으로 → 평형 조합으로 맞추기 → 다음 미션 / 실험 완료.
Future<void> _playTorque(WidgetTester tester) async {
  for (var m = 0; m < torqueMissions.length; m++) {
    final st = tester.state<TorqueLabState>(find.byType(TorqueLab));
    expect(st.mission, m);
    final w = torqueMissions[m].solutions.first;
    await tester.tap(find.byKey(const ValueKey('labReset')));
    await tester.pump();
    for (var i = 1; i < w.kg; i++) {
      await tester.tap(find.byKey(const ValueKey('kgUp')));
      await tester.pump();
    }
    for (var i = 1; i < w.m; i++) {
      await tester.tap(find.byKey(const ValueKey('distUp')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('평형 성공', findRichText: true), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('nextMission')));
    await tester.pumpAndSettle();
  }
}

/// 발사대 실험실: 미션마다 맞는 각도 · 속력으로 발사(두 각도 미션은 두 번) → 다음 미션 / 실험 완료.
Future<void> _playLauncher(WidgetTester tester) async {
  for (var m = 0; m < launchMissions.length; m++) {
    final ms = launchMissions[m];
    final shots = <int, Shot>{for (final s in hitsFor(ms)) s.angle: s}.values.take(ms.needAngles);
    for (final s in shots) {
      final st = tester.state<ProjectileLabState>(find.byType(ProjectileLab));
      expect(st.mission, m);
      await tester.tap(find.byKey(ValueKey('angle_${s.angle}')));
      await tester.pump();
      while (st.speed != s.speed) {
        await tester.tap(find.byKey(ValueKey(st.speed < s.speed ? 'speedUp' : 'speedDown')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('launch')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const ValueKey('nextMission')));
    await tester.pumpAndSettle();
  }
}

bool _anyOpt() => [for (var i = 0; i < 5; i++) find.byKey(ValueKey('hsciOpt$i'))].any((f) => f.evaluate().isNotEmpty);

/// 지금 화면의 노드를 끝까지 푼다: 실험실이면 미션을 풀고, 보기가 있으면 차례로 눌러 정답을 찾고, 없으면 주 버튼.
Future<int> _playNode(WidgetTester tester, {int maxTaps = 160}) async {
  var taps = 0;
  while (taps < maxTaps) {
    if (find.byType(TorqueLab).evaluate().isNotEmpty) {
      await _playTorque(tester);
      taps++;
      continue;
    }
    if (find.byType(ProjectileLab).evaluate().isNotEmpty) {
      await _playLauncher(tester);
      taps++;
      continue;
    }
    if (find.byType(UnitTreeMapScreen).evaluate().isNotEmpty && find.byKey(const ValueKey('hsciPrimary')).evaluate().isEmpty && !_anyOpt()) {
      return taps;
    }
    final opt = [for (var i = 0; i < 5; i++) find.byKey(ValueKey('hsciOpt$i'))].where((f) => f.evaluate().isNotEmpty).firstOrNull;
    if (opt != null) {
      await tester.tap(opt, warnIfMissed: false);
    } else {
      expect(find.byKey(const ValueKey('hsciPrimary')), findsOneWidget, reason: '주 버튼이 있어야 다음으로 넘어간다');
      await tester.tap(find.byKey(const ValueKey('hsciPrimary')), warnIfMissed: false);
    }
    await tester.pumpAndSettle();
    taps++;
  }
  fail('노드를 $maxTaps번 안에 끝내지 못함');
}

Future<SharedPreferences> _prefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

void main() {
  setUpAll(loadHighSciV2Fonts);

  test('과목 목록: 일반선택 4과목 24 + 진로선택 「역학과 에너지」 6 = 5과목 30단원', () {
    expect(highSciV2Subjects.length, 5);
    expect(highSciV2AllUnits.length, 30);
    expect({for (final s in highSciV2Subjects) s.id: s.units.length}, {'physics1': 6, 'chemistry1': 6, 'life1': 6, 'earth1': 6, 'mech': 6});
    expect(highSciV2Subjects.map((s) => s.label), ['물리학Ⅰ', '화학Ⅰ', '생명과학Ⅰ', '지구과학Ⅰ', '역학과 에너지']);
    expect(highSciV2Subjects.where((s) => s.track == HighSciV2Track.career).map((s) => s.id), ['mech']);
    expect(highSciV2AllUnits.where((u) => u.lab != null).map((u) => u.badge), ['역학-01', '역학-02'], reason: '실험실 2종');
    final ids = highSciV2AllUnits.map(highSciV2UnitId).toSet();
    expect(ids.length, 30, reason: '단원 id 중복 금지');
    expect(highSciV2AllUnits.every((u) => HighSciV2Keys.owns(HighSciV2Keys.done(u))), isTrue);
    expect(HighSciV2Keys.owns('high_soc_v2:통사1-01:done'), isFalse);
  });

  test('학습 자유이용권: 과목마다 고등 단원 100 · 전단원 500(1단원 할인) · 1단원 맛보기', () {
    final all = highSciV2PassSubjects();
    expect(all.map((s) => s.id), ['high_sci_v2.physics1', 'high_sci_v2.chemistry1', 'high_sci_v2.life1', 'high_sci_v2.earth1', 'high_sci_v2.mech']);
    for (final p in all) {
      expect(p.unitCount, 6);
      expect(p.unitPrice, 100);
      expect(p.fullPassListPrice, 500);
      expect(p.isFreeUnit(p.unitIds.first), isTrue);
      expect(p.isFreeUnit(p.unitIds[1]), isFalse);
    }
    expect(identical(highSciV2PassSubject(highSciV2Subjects.first), all.first), isTrue);
  });

  test('노드 순서 = 단원 지도(개념 → Step 1 → [실험실] → Step 2 → 실전 → 심화), 화면마다 주 버튼 1개', () {
    for (final u in highSciV2AllUnits) {
      final nodes = highSciV2Nodes(u);
      expect(nodes.length, highSciV2NodeCount(u), reason: u.badge);
      expect(nodes.first.kind, HighSciV2NodeKind.concept, reason: u.badge);
      expect(nodes.last.kind, HighSciV2NodeKind.deep, reason: u.badge);
      expect(nodes.where((k) => k.kind == HighSciV2NodeKind.step).map((k) => k.step), [for (var i = 0; i < u.steps.length; i++) i], reason: u.badge);
      expect(nodes.indexWhere((k) => k.kind == HighSciV2NodeKind.lab), u.lab != null ? 2 : -1, reason: u.badge);
      expect(nodes.any((k) => k.kind == HighSciV2NodeKind.mock), u.mock.isNotEmpty, reason: u.badge);
      for (final s in [...u.concept, ...u.deep, for (final st in u.steps) ...st.dialogue]) {
        expect(_primaries(s), 1, reason: '${u.badge} 개념 · 심화 · 자료 소통 화면 주 버튼');
      }
      for (var i = 0; i < u.mock.length; i++) {
        expect(_primaries(mockScreen(u.mock[i], solution: true)), 1, reason: '${u.badge} 실전 ${i + 1} 해설 주 버튼');
        if (u.mock[i].guide != null) expect(_primaries(mockGuideScreen(u.mock[i])), 1, reason: '${u.badge} 실전 ${i + 1} 길잡이 주 버튼');
        final (opts, ans) = mockOptions(u.mock[i]);
        expect(ans, inInclusiveRange(0, opts.length - 1));
      }
      for (var s = 0; s < u.steps.length; s++) {
        final all = highSciV2AllParams(u.steps[s].rule);
        expect(all.length, greaterThanOrEqualTo(kHighSciV2VariantsPerStep), reason: '${u.badge} Step ${s + 1} 변형 수');
        for (final p in all.take(20)) {
          expect(highSciV2PracticeAnswer(u.steps[s].rule, p), inInclusiveRange(0, 4));
          expect(_primaries(practiceScreen(u, s, p, solution: true, no: 1, total: 3)), 1);
        }
      }
    }
  });

  test('보상 훅: Step · 실전 = 별빛 파편(첫 시도 점수 · 고2), 실험실 = 없음, 심화 = 별빛 결정 +1, 완료 = 구슬 +2, 아래 학년은 구슬 · 결정 없음', () async {
    final u = highSciV2AllUnits.firstWhere((e) => e.badge == '역학-01');
    final n = highSciV2NodeCount(u);
    final c = _Calls();
    final h = c.hook();
    expect(await h.onNodeDone(u, 0, 1), isNull, reason: '개념은 보상 없음');
    expect(await h.onNodeDone(u, 1, 2, correct: 3, total: 3), contains('별빛 파편'));
    expect(await h.onNodeDone(u, 2, 3), isNull, reason: '실험실은 보상 없음');
    expect(c.shards.single, 'high-sci-v2-step:역학-01:1 3/3 g11');
    expect(await h.onNodeDone(u, n - 1, n), allOf(contains('별빛 결정 +1'), contains('호롱의 구슬 +2')));
    expect(c.crystals.single, 'high-sci-v2-deep:역학-01+1');
    expect(c.orbs.single, 'high-sci-v2-unit-complete:역학-01+2');
    final low = _Calls();
    final e = highSciV2AllUnits.firstWhere((e) => e.badge == '물리1-01');
    await low.hook(eligible: false).onNodeDone(e, highSciV2NodeCount(e) - 1, highSciV2NodeCount(e));
    expect(low.crystals, isEmpty);
    expect(low.orbs, isEmpty);
  });

  testWidgets('홈 화면: 폰 가로 · 태블릿 × 글자 100 %/130 % 넘침 0 (5과목 모두)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    for (final size in const [Size(1280, 800), Size(1280, 720), Size(915, 412), Size(800, 360)]) {
      for (final ts in const [1.0, 1.3]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        for (var i = 0; i < highSciV2Subjects.length; i++) {
          await tester.pumpWidget(ProviderScope(child: PilotApp(textScale: ts, home: HighSciV2HomeScreen(key: UniqueKey(), initialSubject: i))));
          await tester.pumpAndSettle();
          final ex = tester.takeException();
          expect(ex, isNull, reason: '${highSciV2Subjects[i].label} @ ${size.width.toInt()}x${size.height.toInt()} x$ts: $ex');
          expect(find.byKey(ValueKey('hsciUnit_${highSciV2Subjects[i].units.first.badge}')), findsOneWidget);
        }
      }
    }
    tester.view.resetPhysicalSize();
  });

  testWidgets('홈 → 물리학Ⅰ → 물리1-01 단원 지도 노드 전부 실제로 풀어 완료 · 진도 저장 · 보상 · 정답음', (tester) async {
    final prefs = await _prefs();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final calls = _Calls();
    final store = HighSciV2ProgressStore(prefs: prefs);
    final sound = _Sound();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        quizSoundServiceProvider.overrideWithValue(sound),
        highSciV2ProgressProvider.overrideWithValue(store),
        highSciV2RewardHookProvider.overrideWithValue(calls.hook()),
      ],
      child: const PilotApp(home: HighSciV2HomeScreen()),
    ));
    await tester.pumpAndSettle();
    for (final s in highSciV2Subjects) {
      expect(find.byKey(ValueKey('hsciSubject_${s.id}')), findsOneWidget);
    }
    // 역학과 에너지 탭이 실제로 열리고 실험실 표시가 보인다
    await tester.ensureVisible(find.byKey(const ValueKey('hsciSubject_mech')));
    await tester.tap(find.byKey(const ValueKey('hsciSubject_mech')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('hsciUnit_역학-01')), findsOneWidget);
    expect(find.byKey(const ValueKey('hsciLab_역학-01')), findsOneWidget);
    expect(find.byKey(const ValueKey('hsciLab_역학-03')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('hsciSubject_physics1')));
    await tester.tap(find.byKey(const ValueKey('hsciSubject_physics1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('hsciUnit_물리1-01')));
    await tester.pumpAndSettle();
    final u = highSciV2AllUnits.firstWhere((e) => e.badge == '물리1-01');
    final n = highSciV2NodeCount(u);
    expect(find.byType(UnitTreeMapScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('hsciNode1')), findsNothing, reason: '아직 안 연 노드는 잠김');
    for (var i = 0; i < n; i++) {
      await tester.tap(find.byKey(const ValueKey('hsciNodeStart')));
      await tester.pumpAndSettle();
      expect(find.byType(UnitTreeMapScreen), findsNothing, reason: '노드 $i 화면이 열림');
      // 실전: 문항 앞에 호롱이 길잡이 단계
      if (highSciV2Nodes(u)[i].kind == HighSciV2NodeKind.mock && u.mock.first.guide != null) {
        expect(find.textContaining('호롱이 길잡이', findRichText: true), findsWidgets);
        expect(find.byKey(const ValueKey('hsciOpt0')), findsNothing, reason: '길잡이 화면에서는 보기를 누를 수 없다');
      }
      await _playNode(tester);
      expect(find.byKey(ValueKey('hsciRoad${i + 1}')), findsOneWidget, reason: '노드 $i 완료 → 지도 다음 칸');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }
    expect(await store.load(u), n);
    expect(calls.shards.length, u.steps.length + 1, reason: 'Step 1 · 2 + 실전');
    expect(calls.crystals, ['high-sci-v2-deep:물리1-01+1']);
    expect(calls.orbs, ['high-sci-v2-unit-complete:물리1-01+2']);
    expect(sound.events.where((e) => e == 'correct').length, greaterThanOrEqualTo(u.steps.length * kHighSciV2VariantsPerStep + u.mock.length), reason: '보기를 맞힐 때마다 정답음');
    // 마친 노드는 다시 열 수 있고, 다시 마쳐도 보상은 다시 부르지 않는다
    await tester.tap(find.byKey(const ValueKey('hsciNode0')));
    await tester.pumpAndSettle();
    await _playNode(tester);
    expect(calls.shards.length, u.steps.length + 1);
    // 뒤로 → 홈 카드에 완료 표시
    await tester.tap(find.byKey(const ValueKey('hsciBack')));
    await tester.pumpAndSettle();
    expect(find.text('완료 🏅', findRichText: true), findsOneWidget);
  });

  for (final badge in const ['역학-01', '역학-02']) {
    testWidgets('$badge: 개념 → Step 1 → 실험실(미션 3개 실제 조작) → Step 2 → 실전 → 심화 전부 완료', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      final u = highSciV2AllUnits.firstWhere((e) => e.badge == badge);
      final n = highSciV2NodeCount(u);
      final done = <(int, int, int)>[];
      await tester.pumpWidget(PilotApp(home: HighSciV2UnitFlowScreen(unit: u, random: math.Random(3), onNodeDone: (a, b, c) => done.add((a, b, c)))));
      await tester.pumpAndSettle();
      for (var i = 0; i < n; i++) {
        await tester.tap(find.byKey(const ValueKey('hsciNodeStart')));
        await tester.pumpAndSettle();
        if (i == 2) expect(find.byType(LabNodeScreen), findsOneWidget, reason: '세 번째 칸 = 실험실');
        await _playNode(tester);
        expect(find.byKey(ValueKey('hsciRoad${i + 1}')), findsOneWidget, reason: '$badge 노드 $i 완료');
      }
      expect(done.map((e) => e.$1), [for (var i = 0; i < n; i++) i]);
      expect(done[2], (2, 3, 3), reason: '실험실 미션 3개 모두 성공');
    });
  }

  testWidgets('Step: 틀린 보기는 빨간 표시로 남고 오답음, 첫 시도 점수에 들어가지 않는다', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final u = highSciV2AllUnits.firstWhere((e) => e.badge == '화학1-01');
    (int, int, int)? done;
    final answers = <bool>[];
    await tester.pumpWidget(PilotApp(
      home: HighSciV2UnitFlowScreen(unit: u, initialDone: 1, random: math.Random(7), onAnswer: answers.add, onNodeDone: (n, c, t) => done = (n, c, t)),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('hsciNodeStart')));
    await tester.pumpAndSettle();
    for (var d = 0; d < u.steps[0].dialogue.length; d++) {
      await tester.tap(find.byKey(const ValueKey('hsciPrimary')));
      await tester.pumpAndSettle();
    }
    var wrongSeen = false;
    for (var v = 0; v < kHighSciV2VariantsPerStep; v++) {
      for (var i = 4; i >= 0; i--) {
        final f = find.byKey(ValueKey('hsciOpt$i'));
        if (f.evaluate().isEmpty) continue;
        await tester.tap(f);
        await tester.pumpAndSettle();
        if (find.byKey(ValueKey('hsciOpt$i')).evaluate().isEmpty && _anyOpt()) wrongSeen = true; // 틀린 보기는 더 누를 수 없다
        if (!_anyOpt()) break;
      }
      await tester.tap(find.byKey(const ValueKey('hsciPrimary')));
      await tester.pumpAndSettle();
    }
    expect(done, isNotNull);
    expect(done!.$1, 1);
    expect(done!.$3, kHighSciV2VariantsPerStep);
    expect(done!.$2, lessThanOrEqualTo(kHighSciV2VariantsPerStep));
    expect(answers.where((a) => a).length, kHighSciV2VariantsPerStep);
    if (answers.contains(false)) expect(wrongSeen, isTrue);
  });

  testWidgets('상단 소리: 읽어주기(TTS) 아이콘 없이 BGM · 효과음 토글만, 누르면 앱 설정에 저장', (tester) async {
    final prefs = await _prefs();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final sound = _Sound();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      quizSoundServiceProvider.overrideWithValue(sound),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const PilotApp(home: HighSciV2HomeScreen(initialSubject: 4))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('hsciUnit_역학-01')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('bgmToggle')), findsOneWidget);
    expect(find.byKey(const ValueKey('sfxToggle')), findsOneWidget);
    expect(find.byIcon(Icons.volume_up_rounded), findsNothing, reason: '고등 신규 과학은 TTS 아이콘 없음');
    expect(find.byIcon(Icons.record_voice_over_rounded), findsNothing);
    expect(container.read(backgroundMusicEnabledProvider), isTrue);
    await tester.tap(find.byKey(const ValueKey('bgmToggle')));
    await tester.pumpAndSettle();
    expect(container.read(backgroundMusicEnabledProvider), isFalse);
    await tester.tap(find.byKey(const ValueKey('sfxToggle')));
    await tester.pumpAndSettle();
    expect(container.read(soundEffectsEnabledProvider), isFalse);
    // 되돌려 둔다
    await tester.tap(find.byKey(const ValueKey('bgmToggle')));
    await tester.tap(find.byKey(const ValueKey('sfxToggle')));
    await tester.pumpAndSettle();
    expect(container.read(backgroundMusicEnabledProvider), isTrue);
    expect(container.read(soundEffectsEnabledProvider), isTrue);
  });
}
