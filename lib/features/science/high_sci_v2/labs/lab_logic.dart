// ════════════════════════════════════════════════════════════════════
//  인터랙션 실험실 계산 (UI 없음 · 테스트 대상)
//   · 돌림힘(토크) 시소: τ = m g d (g = 10 m/s²), 평형 조건 Στ = 0 · ΣF = 0
//   · 포물선 발사대: 30° · 45° · 60°, 처음 속력 10 · 20 · 30 m/s → 값은 모두 「정수 × √n」 꼴
// ════════════════════════════════════════════════════════════════════

const int gAcc = 10;

// ───────── 돌림힘 시소 ─────────
class Weight {
  const Weight(this.kg, this.m);
  final int kg; // 질량 (kg)
  final int m; // 받침점에서 거리 (m)
  int get torque => kg * gAcc * m; // N·m
  String get formula => '$kg × $gAcc × $m';
}

class TorqueMission {
  const TorqueMission(this.title, this.left, this.goal);
  final String title;
  final List<Weight> left; // 왼쪽(반시계 방향 토크) 추
  final String goal;
  int get ccw => left.fold(0, (a, w) => a + w.torque);
  int get leftKg => left.fold(0, (a, w) => a + w.kg);

  /// 오른쪽 추 하나(1~6 kg, 1~4 m)로 평형을 만드는 모든 조합
  List<Weight> get solutions => [
        for (var kg = TorqueLabRange.kgMin; kg <= TorqueLabRange.kgMax; kg++)
          for (var d = TorqueLabRange.dMin; d <= TorqueLabRange.dMax; d++)
            if (kg * gAcc * d == ccw) Weight(kg, d),
      ];
}

abstract final class TorqueLabRange {
  static const kgMin = 1, kgMax = 6, dMin = 1, dMax = 4;
}

const torqueMissions = [
  TorqueMission('추 하나와 평형', [Weight(4, 2)], '왼쪽 **4 kg** 추(2 m)의 토크와 같아지도록 오른쪽 추의 **질량**과 **거리**를 맞추세요.'),
  TorqueMission('멀리 있는 추와 평형', [Weight(3, 4)], '왼쪽 **3 kg** 추가 받침점에서 **4 m** 에 있어요. 가까이 두려면 더 무거운 추가 필요해요.'),
  TorqueMission('두 추의 토크 합', [Weight(2, 4), Weight(4, 1)], '왼쪽 추가 두 개예요. 토크를 **각각 구해 더한 값**과 같아지도록 맞추세요.'),
];

enum Tilt { left, balanced, right }

Tilt tiltOf(TorqueMission ms, Weight right) => right.torque == ms.ccw ? Tilt.balanced : (right.torque < ms.ccw ? Tilt.left : Tilt.right);

/// 받침점이 떠받치는 힘 (판의 질량 무시): N = 전체 무게
int pivotNormal(TorqueMission ms, Weight right) => (ms.leftKg + right.kg) * gAcc;

// ───────── 포물선 발사대 ─────────
/// 「coef × √rad」 (rad = 1 이면 정수)
class Surd {
  const Surd(this.coef, this.rad);
  final int coef, rad;
  double get value => coef * _sqrt(rad);
  static double _sqrt(int r) => r == 1 ? 1 : (r == 2 ? 1.4142135623730951 : 1.7320508075688772);
  /// 수식 마크업 (예: 20\sqrt{3})
  String get tex => rad == 1 ? '$coef' : (coef == 1 ? '\\sqrt{$rad}' : '$coef\\sqrt{$rad}');
  @override
  bool operator ==(Object other) => other is Surd && other.coef == coef && other.rad == rad;
  @override
  int get hashCode => Object.hash(coef, rad);
  @override
  String toString() => rad == 1 ? '$coef' : '$coef√$rad';
}

const launchAngles = [30, 45, 60];
const launchSpeeds = [10, 20, 30];

class Shot {
  const Shot(this.angle, this.speed) : assert(angle == 30 || angle == 45 || angle == 60), assert(speed % 10 == 0);
  final int angle, speed;
  int get _h => speed ~/ 2;
  /// 수평 속도 v cos θ
  Surd get vx => Surd(_h, angle == 30 ? 3 : (angle == 45 ? 2 : 1));
  /// 처음 연직 속도 v sin θ
  Surd get vy => Surd(_h, angle == 30 ? 1 : (angle == 45 ? 2 : 3));
  /// 비행 시간 T = 2 v sin θ / g
  Surd get flightTime => Surd(speed ~/ 10, angle == 30 ? 1 : (angle == 45 ? 2 : 3));
  /// 수평 도달 거리 R = v² sin 2θ / g
  Surd get range => angle == 45 ? Surd(speed * speed ~/ 10, 1) : Surd(speed * speed ~/ 20, 3);
  /// 최고점 높이 (그림용 실수값)
  double get peak => vy.value * vy.value / (2 * gAcc);
  /// 시각 t 의 위치 (m)
  (double, double) at(double t) => (vx.value * t, vy.value * t - gAcc * t * t / 2);
}

class LaunchMission {
  const LaunchMission(this.title, this.target, this.goal, {this.needAngles = 1});
  final String title;
  final Surd target;
  final String goal;
  final int needAngles; // 서로 다른 각도로 몇 번 명중해야 하는지
}

const launchMissions = [
  LaunchMission('40 m 과녁', Surd(40, 1), '**40 m** 떨어진 과녁에 공을 정확히 떨어뜨려 보세요.'),
  LaunchMission('같은 과녁, 두 각도', Surd(20, 3), r'$20\sqrt{3}$ m 과녁을 **서로 다른 두 각도**로 모두 맞혀 보세요.', needAngles: 2),
  LaunchMission('90 m 과녁', Surd(90, 1), '가장 먼 **90 m** 과녁! 어떤 각도가 가장 멀리 보낼까요?'),
];

/// 이 미션 과녁을 맞히는 모든 (각도, 속력)
List<Shot> hitsFor(LaunchMission ms) => [
      for (final a in launchAngles)
        for (final v in launchSpeeds)
          if (Shot(a, v).range == ms.target) Shot(a, v),
    ];
