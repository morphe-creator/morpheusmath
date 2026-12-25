/// 「대항해 모페 거상」 피로도 도메인(Patch 1A, 순수 함수).
///
/// 오래 쉬었다고 현금 보너스를 주지 않아요. 대신 피로도가 높으면 동료와
/// 선원의 유효 수치와 직무 성공률이 작아지고, 쉬면 정상 성능(100%)으로
/// 돌아와요. 휴식은 보너스를 만드는 행위가 아니라 회복이에요.
///
/// Patch 2부터 누적·회복을 실제 시간 흐름에 연결해요: 항해가 정산될 때
/// 피로도가 쌓이고, 항구에 정박한 시간만큼(숙소 휴식이면 더 빠르게)
/// 회복해요. Lv1에서는 피로도 변수가 잠겨 있어 누적도 효과도 중립이에요.
library;

/// 피로도 구간(화면 표시용).
enum SailFatigueBand { normal, slightlyTired, tired, veryTired, exhausted }

extension SailFatigueBandText on SailFatigueBand {
  String get label => switch (this) {
        SailFatigueBand.normal => '정상',
        SailFatigueBand.slightlyTired => '조금 지침',
        SailFatigueBand.tired => '지침',
        SailFatigueBand.veryTired => '많이 지침',
        SailFatigueBand.exhausted => '탈진 직전',
      };
}

/// 피로도를 0~100으로 잘라요. NaN은 0으로 봐요.
double sailFatigueClamp(double fatigue) {
  if (fatigue.isNaN) return 0;
  return fatigue.clamp(0, 100).toDouble();
}

/// 피로도 구간: 0~29 정상, 30~49 조금 지침, 50~69 지침,
/// 70~84 많이 지침, 85~100 탈진 직전.
SailFatigueBand sailFatigueBand(double fatigue) {
  final f = sailFatigueClamp(fatigue);
  if (f >= 85) return SailFatigueBand.exhausted;
  if (f >= 70) return SailFatigueBand.veryTired;
  if (f >= 50) return SailFatigueBand.tired;
  if (f >= 30) return SailFatigueBand.slightlyTired;
  return SailFatigueBand.normal;
}

/// 출항 전 강한 경고가 필요한지(85 이상).
bool sailFatigueNeedsWarning(double fatigue) => sailFatigueClamp(fatigue) >= 85;

// 구간 시작값을 닻으로 연속 보간해요.
// 피로도:    0     30     50     70     85     100
// 유효 배율: 1.00  0.92   0.82   0.70   0.58   0.58
// 성공률 보정: 0   -3%p   -7%p  -12%p  -18%p  -18%p
const List<double> _anchors = [0, 30, 50, 70, 85, 100];
const List<double> _multipliers = [1.0, 0.92, 0.82, 0.70, 0.58, 0.58];
const List<double> _successAdjustments = [0, -0.03, -0.07, -0.12, -0.18, -0.18];

double _interpolate(double fatigue, List<double> values) {
  final f = sailFatigueClamp(fatigue);
  for (var i = 1; i < _anchors.length; i++) {
    if (f <= _anchors[i]) {
      final span = _anchors[i] - _anchors[i - 1];
      final t = span == 0 ? 0.0 : (f - _anchors[i - 1]) / span;
      return values[i - 1] + (values[i] - values[i - 1]) * t;
    }
  }
  return values.last;
}

/// 유효 수치 배율(0.58~1.0). 피로도 0이면 정확히 1.0이라 기존 계산과 같아요.
double sailFatigueMultiplier(double fatigue) => _interpolate(fatigue, _multipliers);

/// 직무 성공률 보정(비율, 예: -0.03 = -3%p).
double sailFatigueSuccessAdjustment(double fatigue) =>
    _interpolate(fatigue, _successAdjustments);

/// 기본 능력치에 피로도를 반영한 유효 능력치(소수 유지).
/// 기본 능력치 자체는 지우지 않아요.
double sailEffectiveStat(num baseStat, double fatigue) =>
    baseStat * sailFatigueMultiplier(fatigue);

/// 항해 뒤 피로도(Patch 2 연결, 봇 시뮬레이션으로 조정할 초기값).
///
/// 항해일, 악천후, 해적 조우, 보급 부족, 과적재, 도착 후 빠른 재출항이
/// 피로도를 올려요.
double sailFatigueAfterVoyage(
  double current, {
  required double voyageDays,
  double badWeatherDays = 0,
  int pirateEncounters = 0,
  double supplyShortageDays = 0,
  bool overloaded = false,
  bool quickTurnaround = false,
}) {
  final gain = voyageDays.clamp(0, double.infinity) * 2.5 +
      badWeatherDays.clamp(0, double.infinity) * 4 +
      pirateEncounters.clamp(0, 1 << 30) * 8 +
      supplyShortageDays.clamp(0, double.infinity) * 5 +
      (overloaded ? 6 : 0) +
      (quickTurnaround ? 5 : 0);
  return sailFatigueClamp(sailFatigueClamp(current) + gain);
}

/// 휴식 뒤 피로도(Patch 2 연결, 봇 시뮬레이션으로 조정할 초기값).
///
/// [restDays]는 게임 일 기준이에요. 항구 정박은 하루에 12, 숙소 휴식은
/// 하루에 25씩 회복해요. 아무리 쉬어도 성능은 100%를 넘지 않아요.
double sailFatigueAfterRest(
  double current, {
  required double restDays,
  bool lodging = false,
}) {
  final recovery = restDays.clamp(0, double.infinity) * (lodging ? 25 : 12);
  return sailFatigueClamp(sailFatigueClamp(current) - recovery);
}

/// 피로도가 높을 때 원인과 회복 방법을 함께 보여 주는 안내.
/// 숫자만 보여 주지 않고 "왜 약해졌는지, 어떻게 회복하는지"를 말해요.
String sailFatigueAdvice(String name, double fatigue) {
  final band = sailFatigueBand(fatigue);
  if (band == SailFatigueBand.normal) {
    return '$name은(는) 정상 컨디션이에요.';
  }
  final pct = ((1 - sailFatigueMultiplier(fatigue)) * 100).round();
  return '$name이(가) ${band.label} 상태라 유효 능력치가 약 $pct% 낮아졌어요. '
      '항구에 정박하거나 숙소에서 쉬면 정상 성능으로 돌아와요.';
}
