/// 수요·공급 곡선 모델(설명용, 순수 Dart).
///
/// 기본 곡선(직선): 수요 D: P = a − b·Q, 공급 S: P = c + d·Q, 기본 균형 (Q0=100, P0).
/// P0 = 항구 기준가(기준가 × 항구 역할). 계절·뉴스·분쟁·내 거래(압력)의 배율을
/// 수요 쪽(사려는 사람)과 공급 쪽(팔려는 물건)으로 나눠 곡선을 오른쪽/왼쪽으로 옮겨요.
/// 옮긴 뒤 균형가격 P1 = P0 × (모든 배율의 곱) = 지금 시세(사는 값, 반올림 전)와 같아요.
library;

import 'dart:math' as math;

import 'sail_core.dart';
import 'sail_corp.dart';
import 'sail_types.dart';

enum SailCurveSide { demand, supply }

/// 곡선을 옮긴 원인 하나.
class SailCurveFactor {
  const SailCurveFactor({required this.source, required this.side, required this.mul, required this.text});

  /// '계절' · '뉴스' · '분쟁' · '내 거래'.
  final String source;
  final SailCurveSide side;

  /// 가격 배율(1보다 크면 값이 올라요).
  final double mul;

  /// 학생용 한 줄 설명.
  final String text;

  /// 곡선이 오른쪽으로 갔는지(수요↑ 또는 공급↑).
  bool get right => side == SailCurveSide.demand ? mul > 1 : mul < 1;

  String get arrow => right ? '→ 오른쪽' : '← 왼쪽';
}

class SailCurveModel {
  SailCurveModel({required this.p0, required this.factors, required this.goodName}) {
    final b = slopeD, d = slopeS;
    var dMul = 1.0, sMul = 1.0;
    for (final f in factors) {
      if (f.side == SailCurveSide.demand) {
        dMul *= f.mul;
      } else {
        sMul *= f.mul;
      }
    }
    demandMul = dMul;
    supplyMul = sMul;
    final dpD = p0 * (dMul - 1);
    final dpS = p0 * dMul * (sMul - 1);
    // P1 − P0 = b·d/(b+d) · (ΔQd − ΔQs)
    final k = (b + d) / (b * d);
    shiftD = dpD * k;
    shiftS = -dpS * k;
  }

  static const double q0 = 100;

  /// 기준 균형가격(곡선을 옮기기 전).
  final double p0;
  final List<SailCurveFactor> factors;
  final String goodName;

  late final double demandMul;
  late final double supplyMul;

  /// 수요·공급 곡선이 옮겨 간 거래량(+ 오른쪽, − 왼쪽).
  late final double shiftD;
  late final double shiftS;

  double get slopeD => 1.6 * p0 / q0;
  double get slopeS => 1.2 * p0 / q0;
  double get a => p0 + slopeD * q0;
  double get c => p0 - slopeS * q0;

  double demandAt(double q, {bool shifted = true}) => a - slopeD * (q - (shifted ? shiftD : 0));
  double supplyAt(double q, {bool shifted = true}) => c + slopeS * (q - (shifted ? shiftS : 0));

  double get q1 => (a - c + slopeD * shiftD + slopeS * shiftS) / (slopeD + slopeS);
  double get p1 => c + slopeS * (q1 - shiftS);

  double get totalMul => demandMul * supplyMul;
  int get changePct => ((p1 / p0 - 1) * 100).round();

  bool get demandMoved => (demandMul - 1).abs() > 0.004;
  bool get supplyMoved => (supplyMul - 1).abs() > 0.004;

  /// 그래프 가로축 끝(거래량).
  double get qMax => math.max(200, math.max(q0, q1) + 70 + math.max(0, math.max(shiftD, shiftS)));

  /// 그래프 세로축 끝(가격).
  double get pMax => math.max(a, a + slopeD * math.max(0, shiftD)) * 1.05;

  /// "왜 지금 가격이 올랐는지/내렸는지" 1~2줄.
  List<String> get explain {
    if (factors.isEmpty) {
      return ['지금은 곡선을 움직이는 일이 없어 $goodName 값이 기본 균형가격 근처예요.'];
    }
    final sorted = [...factors]..sort((x, y) => (y.mul - 1).abs().compareTo((x.mul - 1).abs()));
    final top = sorted.take(2).toList();
    final head = changePct == 0
        ? '$goodName 값이 기본과 거의 같아요.'
        : '$goodName 값이 기본보다 ${changePct > 0 ? '$changePct% 올랐어요 ▲' : '${-changePct}% 내렸어요 ▼'}';
    final why = top.map((f) => f.text).join(' ');
    return [head, why];
  }
}

/// 엔진 시세 배율 묶음에서 곡선 모델을 만들어요.
SailCurveModel sailCurveFor({
  required String goodId,
  required String goodName,
  required String portName,
  required SailGoodRole role,
  required SailSeason season,
  required SailPriceParts parts,
  required double pressure,
  SailNews? news,
  SailConflict? conflict,
  String? conflictPortName,
}) {
  final f = <SailCurveFactor>[];
  final s = parts.season;
  if ((s - 1).abs() > 0.004) {
    if (role == SailGoodRole.producer) {
      f.add(SailCurveFactor(
        source: '계절',
        side: SailCurveSide.supply,
        mul: s,
        text: s > 1
            ? '${season.label}에는 $portName의 $goodName 생산이 줄어 공급 곡선이 왼쪽으로 갔어요.'
            : '${season.label}에는 $goodName 수확이 많아 공급 곡선이 오른쪽으로 갔어요.',
      ));
    } else {
      f.add(SailCurveFactor(
        source: '계절',
        side: SailCurveSide.demand,
        mul: s,
        text: s > 1
            ? '${season.label}이라 $goodName을(를) 찾는 사람이 늘어 수요 곡선이 오른쪽으로 갔어요.'
            : '${season.label}에는 $goodName을(를) 덜 찾아서 수요 곡선이 왼쪽으로 갔어요.',
      ));
    }
  }
  final n = parts.news;
  if ((n - 1).abs() > 0.004 && news != null) {
    switch (news.type) {
      case SailNewsType.fad:
        f.add(SailCurveFactor(source: '뉴스', side: SailCurveSide.demand, mul: n, text: '유행 뉴스로 사려는 사람이 몰려 수요 곡선이 오른쪽으로 갔어요.'));
      case SailNewsType.bumper:
        f.add(SailCurveFactor(source: '뉴스', side: SailCurveSide.supply, mul: n, text: '풍년 뉴스로 물건이 넘쳐 공급 곡선이 오른쪽으로 갔어요.'));
      case SailNewsType.festival:
        f.add(SailCurveFactor(source: '뉴스', side: SailCurveSide.demand, mul: n, text: '축제 준비로 사려는 사람이 늘어 수요 곡선이 오른쪽으로 갔어요.'));
      case SailNewsType.drought:
        f.add(SailCurveFactor(source: '뉴스', side: SailCurveSide.supply, mul: n, text: '가뭄에 수확이 줄어 공급 곡선이 왼쪽으로 갔어요.'));
      case SailNewsType.shipmentLoss:
        f.add(SailCurveFactor(source: '뉴스', side: SailCurveSide.supply, mul: n, text: '이 항구에 들어올 화물이 줄어 공급 곡선이 왼쪽으로 갔어요.'));
      default:
        f.add(SailCurveFactor(source: '뉴스', side: SailCurveSide.supply, mul: n, text: '전쟁 뉴스로 물건이 귀해져 공급 곡선이 왼쪽으로 갔어요.'));
    }
  }
  final w = parts.conflict;
  if ((w - 1).abs() > 0.004) {
    final where = conflictPortName ?? '근처';
    f.add(w > 1
        ? SailCurveFactor(
            source: '분쟁',
            side: SailCurveSide.supply,
            mul: w,
            text: '$where 분쟁으로 $goodName 공급이 끊겨 공급 곡선이 왼쪽으로 갔어요.')
        : SailCurveFactor(
            source: '분쟁',
            side: SailCurveSide.demand,
            mul: w,
            text: '$where 분쟁 중이라 사치품을 덜 찾아 수요 곡선이 왼쪽으로 갔어요.'));
  }
  final pm = parts.pressure;
  if ((pm - 1).abs() > 0.01) {
    f.add(pressure > 0
        ? SailCurveFactor(source: '내 거래', side: SailCurveSide.demand, mul: pm, text: '최근 많이 사들여서 수요 곡선이 오른쪽으로 갔어요.')
        : SailCurveFactor(source: '내 거래', side: SailCurveSide.supply, mul: pm, text: '최근 많이 팔아서 공급 곡선이 오른쪽으로 갔어요.'));
  }
  return SailCurveModel(p0: parts.raw, factors: f, goodName: goodName);
}
