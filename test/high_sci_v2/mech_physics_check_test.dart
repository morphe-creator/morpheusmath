// 물리 독립 검산 + 실험실 로직/상호작용 + 연습장 · 소리 설정 동작 검사
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'high_sci_v2_test_helpers.dart';
import 'package:morpheusmath/features/science/high_sci_v2/labs/labs.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/template.dart';
import 'package:morpheusmath/features/science/high_sci_v2/mech_units/catalog.dart';

Iterable<Map<String, int>> _all(List<ParamRange> ps, [int i = 0, Map<String, int> acc = const {}]) sync* {
  if (i == ps.length) {
    yield acc;
    return;
  }
  for (var v = ps[i].min; v <= ps[i].max; v += ps[i].step) {
    yield* _all(ps, i + 1, {...acc, ps[i].name: v});
  }
}

/// 분수 정답이 정확히 정수인지 확인하며 계산 (반올림 금지)
int exact(num n, num d) {
  expect(n % d, 0, reason: '$n ÷ $d 가 정수가 아님');
  return n ~/ d;
}

/// 단원·Step 별 물리 공식으로 정답을 다시 계산 (빌더 코드와 독립)
final Map<(String, int), int Function(Map<String, int>)> physics = {
  // 돌림힘 평형: m1 g d1 = m2 g d2
  ('역학-01', 0): (p) => exact(p['m1']! * 10 * p['d1']!, p['m2']! * 10),
  // 3-4-5 빗면: 나란한 성분 = mg sinθ, 수직항력 = mg cosθ
  ('역학-01', 1): (p) {
    final w = p['mass']! * 10, steep = p['steep'] == 1;
    final sin = steep ? (4, 5) : (3, 5), cos = steep ? (3, 5) : (4, 5);
    final f = p['ask'] == 0 ? sin : cos;
    return exact(w * f.$1, f.$2);
  },
  // 수평 던지기: h = 5t², R = v0 t → v0 = R / t
  ('역학-02', 0): (p) {
    final h = p['h']!;
    final t = [1, 2, 3].firstWhere((t) => 5 * t * t == h);
    return exact(p['v0']! * t, t);
  },
  // 구심력 F = m v² / r
  ('역학-02', 1): (p) => exact(p['m']! * p['v']! * p['v']!, p['r']!),
  // 케플러 3법칙: T² ∝ a³ → 반지름 n 배면 주기 n√n 배 (n = 반지름비, 시간 단위 ta·n³ 로 출제)
  ('역학-03', 0): (p) => p['ta']! * p['n']! * p['n']! * p['n']!,
  // 면적 속도 일정: vp rp = va ra
  ('역학-03', 1): (p) => exact(p['vp']! * p['rp']!, p['ra']!),
  // 용수철 탄성 에너지 ½Fx = mgh
  ('역학-04', 0): (p) => exact(p['f']! * p['x']!, 2 * 10 * p['mass']!),
  // 마찰로 잃은 에너지 = f s
  ('역학-04', 1): (p) => exact(p['loss']!, p['s']!),
  // 효율 e = W / Q1, W = ΔP ΔV
  ('역학-05', 0): (p) {
    final w = p['dp']! * p['dv']!, q1 = exact(w * 100, p['e']!);
    return exact(w * 100, q1);
  },
  // 카르노: W = Q1 (1 − T2/T1)
  ('역학-05', 1): (p) => exact(p['q1']! * (p['t1']! - p['t2']!), p['t1']!),
  // 상대론 3-4-5 (γ = 5/4 · 5/3): 시간 팽창은 늘어나고 길이 수축은 줄어듦
  ('역학-06', 0): (p) {
    final k = p['k']!, slow = p['sp'] == 0; // sp 0: 0.6c (γ 5/4), 1: 0.8c (γ 5/3)
    if (p['len'] == 1) return exact(5 * k * (slow ? 4 : 3), 5); // L = L0 / γ
    final proper = slow ? 4 * k : 3 * k;
    return exact(proper * 5, slow ? 4 : 3); // Δt = γ Δt0
  },
  // E = Δm c² (단위 10¹⁶ J 기준 9 × Δm)
  ('역학-06', 1): (p) => 9 * p['dm']!,
};

void main() {
  test('모든 Step 수치 변형 정답 = 물리 공식 독립 재계산', () {
    var n = 0;
    for (final u in allUnits) {
      for (var s = 0; s < u.steps.length; s++) {
        final f = physics[(u.badge, s)];
        expect(f, isNotNull, reason: '${u.badge} Step ${s + 1} 검산식 없음');
        final r = u.steps[s].rule;
        for (final p in _all(r.params)) {
          if (!r.valid(p)) continue;
          expect(r.build(p).correct, f!(p), reason: '${u.badge} Step ${s + 1} $p');
          n++;
        }
        expect(r.build(r.defaults).correct, f!(r.defaults), reason: '${u.badge} Step ${s + 1} 기본값');
      }
    }
    expect(n, greaterThanOrEqualTo(240));
  });

  group('실험실 로직', () {
    test('토크 미션: 평형 조합 수와 기울기 판정', () {
      expect([for (final m in torqueMissions) m.ccw], [80, 120, 120]);
      expect([for (final m in torqueMissions) m.solutions.length], [2, 3, 3]);
      for (final m in torqueMissions) {
        for (final w in m.solutions) {
          expect(w.kg * 10 * w.m, m.ccw);
          expect(tiltOf(m, w), Tilt.balanced);
          expect(pivotNormal(m, w), (m.leftKg + w.kg) * 10);
        }
      }
      expect(tiltOf(torqueMissions[0], const Weight(1, 1)), Tilt.left);
      expect(tiltOf(torqueMissions[0], const Weight(6, 4)), Tilt.right);
    });
    test('발사대: 성분 · 시간 · 거리 공식', () {
      for (final a in launchAngles) {
        for (final v in launchSpeeds) {
          final s = Shot(a, v);
          expect(s.vx.value * s.vx.value + s.vy.value * s.vy.value, closeTo(v * v.toDouble(), 1e-6));
          expect(s.flightTime.value, closeTo(2 * s.vy.value / 10, 1e-9));
          expect(s.range.value, closeTo(s.vx.value * s.flightTime.value, 1e-9));
        }
      }
      expect(Shot(30, 20).range, Shot(60, 20).range);
      expect(hitsFor(launchMissions[0]).map((s) => (s.angle, s.speed)).toList(), [(45, 20)]);
      expect(hitsFor(launchMissions[1]).map((s) => s.angle).toSet(), {30, 60});
      expect(hitsFor(launchMissions[2]).map((s) => (s.angle, s.speed)).toList(), [(45, 30)]);
    });
  });

  UnitSpec unitOf(String b) => allUnits.firstWhere((u) => u.badge == b);
  Future<void> pumpScreen(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(PilotApp(home: w));
    await t.pumpAndSettle();
  }

  testWidgets('토크 실험실: 버튼으로 평형 맞추기 → 다음 미션', (t) async {
    await pumpScreen(t, TorqueLab(unit: unitOf('역학-01')));
    expect(find.textContaining('평형 성공', findRichText: true), findsNothing);
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byKey(const ValueKey('kgUp')));
      await t.pump();
    }
    await t.tap(find.byKey(const ValueKey('distUp')));
    await t.pumpAndSettle(); // 4 kg · 2 m → 80 N·m
    expect(find.textContaining('평형 성공', findRichText: true), findsWidgets);
    await t.tap(find.byKey(const ValueKey('nextMission')));
    await t.pumpAndSettle();
    final st = t.state<TorqueLabState>(find.byType(TorqueLab));
    expect(st.mission, 1);
    expect(find.textContaining('평형 성공', findRichText: true), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('발사대: 45° · 20 m/s 발사 → 명중, 미션 2 는 두 각도 필요', (t) async {
    await pumpScreen(t, ProjectileLab(unit: unitOf('역학-02')));
    await t.tap(find.byKey(const ValueKey('angle_45')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('speedUp')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('launch')));
    await t.pump(const Duration(milliseconds: 1000));
    await t.pumpAndSettle();
    expect(find.textContaining('명중', findRichText: true), findsWidgets);
    await t.tap(find.byKey(const ValueKey('nextMission')));
    await t.pumpAndSettle();
    final st = t.state<ProjectileLabState>(find.byType(ProjectileLab));
    expect(st.mission, 1);
    // 30° 로 명중 → 아직 다른 각도 필요
    await t.tap(find.byKey(const ValueKey('angle_30')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('launch')));
    await t.pumpAndSettle();
    expect(find.textContaining('다른 각도', findRichText: true), findsWidgets);
    await t.tap(find.byKey(const ValueKey('angle_60')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('launch')));
    await t.pumpAndSettle();
    expect(find.textContaining('모두 명중', findRichText: true), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('연습장 토글: 자료 자리에 필기판 → 자료 보기로 복귀', (t) async {
    // 연습장 버튼이 있는 첫 화면을 찾는다 (심화 실전)
    final u = unitOf('역학-05');
    await pumpScreen(t, MockExamNodeScreen(unit: u, index: 0));
    expect(find.byKey(const ValueKey('scratchToggle')), findsOneWidget);
    expect(find.byKey(const ValueKey('scratchPad')), findsNothing);
    await t.tap(find.byKey(const ValueKey('scratchToggle')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('scratchPad')), findsOneWidget);
    expect(find.text('연습장 닫기', findRichText: true), findsWidgets);
    await t.drag(find.byKey(const ValueKey('scratchPad')), const Offset(120, 40));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('scratchBack')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('scratchPad')), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('BGM · 효과음 토글 (TTS 없음)', (t) async {
    final u = unitOf('역학-01');
    await pumpScreen(t, ConceptNodeScreen(unit: u, stepIndex: 0));
    expect(find.byIcon(Icons.volume_up_rounded), findsNothing);
    final b0 = SoundPrefs.bgm.value, s0 = SoundPrefs.sfx.value;
    await t.tap(find.byKey(const ValueKey('bgmToggle')));
    await t.tap(find.byKey(const ValueKey('sfxToggle')));
    await t.pumpAndSettle();
    expect(SoundPrefs.bgm.value, !b0);
    expect(SoundPrefs.sfx.value, !s0);
    SoundPrefs.bgm.value = b0;
    SoundPrefs.sfx.value = s0;
  });

  testWidgets('단원 트리: 역학-01 · 02 에 실험실 노드, 나머지는 없음', (t) async {
    for (final u in allUnits) {
      await pumpScreen(t, UnitTreeMapScreen(unit: u, done: 0));
      expect(find.text('실험실', findRichText: true).evaluate().isNotEmpty, u.lab != null, reason: u.badge);
    }
    await pumpScreen(t, LabNodeScreen(unit: unitOf('역학-02')));
    expect(find.byType(ProjectileLab), findsOneWidget);
  });
}
