/// 판매가 결정 & 차별화 전략(기업 경영형 판매). 순수 Dart.
///
/// 항구에서 창고 물건을 팔 때 단순히 시장가에 던지는 대신:
///   내 총원가(단가) vs 현재 시장가 → 내 판매가(정가) 선택 → (시장가보다 비싸면) 차별화 전략 선택
/// 비싸게 내놓을수록 마진은 커지지만 판매율이 떨어져요. 안 팔린 상자는 창고에 그대로 남고
/// (원가도 그대로), 차별화 비용(포장비 등)은 내놓은 모든 상자에 들어요.
///
/// 판매율 = 기본 판매율(가격대) + 차별화 보너스 − 연속 시도 감점, 0~1로 자르고
/// 팔리는 수량은 수요 잔량을 누적해 floor(기존 잔량 + 내놓은 수량 × 판매율)로 정해요.
/// 예전 round 방식은 3상자를 내놓고 1상자 파는 작은 수량 반복이 유리했어요(Patch 1B).
/// 무작위가 없어서 같은 조건이면 결과가 같아요.
library;

import 'dart:math' as math;


/// 판매가(정가) 선택.
enum SailPriceTier {
  /// 박리다매: 시장가 −10%, 전부 팔리고 신뢰도 보너스.
  dump(-10, '박리다매'),

  /// 시장가(표준): 전부 팔려요.
  market(0, '시장가'),

  /// 프리미엄 +15%.
  premium15(15, '프리미엄 +15%'),

  /// 프리미엄 +30%.
  premium30(30, '프리미엄 +30%');

  const SailPriceTier(this.pct, this.label);
  final int pct;
  final String label;

  bool get isPremium => pct > 0;
}

/// 시장가보다 비싸게 팔 때의 차별화 전략.
enum SailDiffStrategy {
  /// 추가 비용 0. 비쌀수록 판매율이 급감해요.
  none('차별화 없음', '추가 비용 없음. 비쌀수록 잘 안 팔려요.'),

  /// 상자당 포장비를 내고 프리미엄 판매율을 크게 올려요.
  packaging('고급 포장·진열', '상자당 포장비가 들지만 프리미엄 판매율이 크게 올라요.'),

  /// 항구 신뢰도가 50+ / 70+ 이면 비용 없이 높은 가격을 받아들여요.
  quality('품질 보증(신뢰도)', '비용은 없고, 이 항구 신뢰도가 50 이상(70 이상이면 더 크게)일 때 잘 통해요.'),

  /// 수요품이거나 계절 수요가 급등한 품목일 때만 효과가 커요.
  scarcity('희소성·계절 어필', '이 항구 수요품이거나 계절 수요가 오른 품목일 때만 효과가 커요.');

  const SailDiffStrategy(this.label, this.help);
  final String label;
  final String help;
}

/// 포장비(상자당) = 시장가의 5%, 최소 2두캇.
int sailPackagingFee(int marketUnit) => math.max(2, (marketUnit * 0.05).round());

/// 같은 물건을 비싸게 내놓는 연속 시도 때 감점(시도 1회당 20%p, 게임 3일 안에서만).
const double kSailHeatPenalty = 0.20;
const double kSailHeatWindowDays = 3.0;

/// 기본 판매율(차별화 전).
double sailBaseRate(SailPriceTier t) => switch (t) {
      SailPriceTier.dump => 1.0,
      SailPriceTier.market => 1.0,
      SailPriceTier.premium15 => 0.50,
      SailPriceTier.premium30 => 0.20,
    };

/// 신뢰도가 높을수록 높은 가격을 받아들이는 보너스(품질 보증).
double sailQualityBonus(SailPriceTier t, int trust) {
  if (!t.isPremium) return 0;
  final tier70 = t == SailPriceTier.premium15 ? 0.35 : 0.25;
  final tier50 = t == SailPriceTier.premium15 ? 0.20 : 0.12;
  if (trust >= 70) return tier70;
  if (trust >= 50) return tier50;
  return 0;
}

/// 희소성·계절 어필 보너스. 수요품(consumer)·계절 수요 급등 둘 다면 최대, 하나면 중간, 아니면 미미.
double sailScarcityBonus(SailPriceTier t, {required bool isDemand, required bool seasonSurge}) {
  if (!t.isPremium) return 0;
  final p15 = t == SailPriceTier.premium15;
  if (isDemand && seasonSurge) return p15 ? 0.40 : 0.30;
  if (isDemand || seasonSurge) return p15 ? 0.30 : 0.20;
  return 0.05;
}

/// 포장 보너스.
double sailPackagingBonus(SailPriceTier t) => switch (t) {
      SailPriceTier.premium15 => 0.30,
      SailPriceTier.premium30 => 0.45,
      _ => 0.0,
    };

/// 판매율 계산 요소(화면의 "자세히"에 그대로 보여 줘요).
class SailRateParts {
  const SailRateParts({required this.base, required this.diffBonus, required this.heatPenalty, required this.rate, this.brandBonus = 0});
  final double base;

  /// 브랜드 이미지 등급 보정(프리미엄만, ±).
  final double brandBonus;
  final double diffBonus;
  final double heatPenalty;
  final double rate;
}

SailRateParts sailSaleRate({
  required SailPriceTier tier,
  required SailDiffStrategy diff,
  required int trust,
  required bool isDemand,
  required bool seasonSurge,
  int heatCount = 0,
  double brandBonus = 0,
}) {
  final base = sailBaseRate(tier);
  if (!tier.isPremium) return SailRateParts(base: base, diffBonus: 0, heatPenalty: 0, rate: 1.0);
  final bonus = switch (diff) {
    SailDiffStrategy.none => 0.0,
    SailDiffStrategy.packaging => sailPackagingBonus(tier),
    SailDiffStrategy.quality => sailQualityBonus(tier, trust),
    SailDiffStrategy.scarcity => sailScarcityBonus(tier, isDemand: isDemand, seasonSurge: seasonSurge),
  };
  final heat = kSailHeatPenalty * heatCount;
  final rate = (base + bonus + brandBonus - heat).clamp(0.0, 1.0).toDouble();
  return SailRateParts(base: base, diffBonus: bonus, heatPenalty: heat, rate: rate, brandBonus: brandBonus);
}

/// 내놓은 수량 중 팔리는 수량(잔량 없는 기준). 반올림이 아니라 내림이라
/// 작은 수량을 반복해 내놓아도 판매율이 부풀지 않아요.
int sailSoldQty(int offered, double rate) =>
    (offered * rate.clamp(0.0, 1.0) + 1e-9).floor().clamp(0, offered).toInt();

/// 프리미엄 판매 수요 잔량 계산 결과.
class SailPremiumDemandResult {
  const SailPremiumDemandResult({required this.sold, required this.residualAfter});

  /// 이번에 팔리는 상자 수.
  final int sold;

  /// 다음 판매로 넘어가는 소수 수요 잔량(0 이상 1 미만).
  final double residualAfter;
}

/// 항구·품목·가격대별 수요 잔량을 누적해 팔리는 수량을 정해요.
///
/// sold = floor(기존 잔량 + 내놓은 수량 × 판매율), 남은 소수는 잔량으로
/// 남아 다음 판매에 더해져요. 미리보기는 이 계산만 하고 잔량을 바꾸지
/// 않으며, 실제 판매가 성공했을 때만 [SailPremiumDemandResult.residualAfter]를
/// 저장해요.
SailPremiumDemandResult sailPremiumSoldQty(int offered, double rate, double residualBefore) {
  final residual = residualBefore.isNaN ? 0.0 : residualBefore.clamp(0.0, 0.999999).toDouble();
  if (offered <= 0) return SailPremiumDemandResult(sold: 0, residualAfter: residual);
  final raw = residual + offered * rate.clamp(0.0, 1.0);
  final sold = (raw + 1e-9).floor().clamp(0, offered).toInt();
  final after = (raw - sold).clamp(0.0, 0.999999).toDouble();
  return SailPremiumDemandResult(sold: sold, residualAfter: after < 1e-9 ? 0 : after);
}

/// 신뢰도 변화(거래 보너스 제외한 가격 전략 몫):
/// 박리다매 팔렸으면 +1, 프리미엄인데 절반 이상 안 팔리면 −1(+15%) / −3(+30%).
int sailTierTrustDelta(SailPriceTier tier, int offered, int sold) {
  if (offered <= 0) return 0;
  if (tier == SailPriceTier.dump) return sold > 0 ? 1 : 0;
  if (!tier.isPremium) return 0;
  final unsold = (offered - sold) / offered;
  if (unsold >= 0.5) return tier == SailPriceTier.premium15 ? -1 : -3;
  return 0;
}

/// 판매 미리보기·결과 한 장.
class SailSalePreview {
  const SailSalePreview({
    required this.ok,
    required this.error,
    required this.portId,
    required this.goodId,
    required this.offered,
    required this.tier,
    required this.diff,
    required this.marketUnit,
    required this.listUnit,
    required this.unitCost,
    required this.unitPurchase,
    required this.unitFreight,
    required this.parts,
    required this.sold,
    required this.revenue,
    required this.costOfSold,
    required this.diffCost,
    required this.haggleBonusPct,
    required this.trust,
    required this.isDemand,
    required this.seasonSurge,
    required this.heatCount,
    required this.packagingFee,
    required this.trustDelta,
    this.demandResidualBefore = 0,
    this.demandResidualAfter = 0,
  });

  final bool ok;
  final String error;
  final String portId;
  final String goodId;

  /// 내놓은 수량.
  final int offered;
  final SailPriceTier tier;
  final SailDiffStrategy diff;

  /// 지금 시장가(첫 상자 기준 파는 값).
  final int marketUnit;

  /// 내 판매가(첫 상자 기준 정가) = 시장가 × (1 + 가격대).
  final int listUnit;

  /// 내 총원가(단가) = 창고 평균 총원가.
  final int unitCost;

  /// 총원가 중 매입 쪽 / 마지막 운송·인력·보급비 배분 쪽(상자당).
  final int unitPurchase;
  final int unitFreight;
  final SailRateParts parts;
  final int sold;
  int get unsold => offered - sold;

  /// 판매액(흥정 보너스 포함).
  final int revenue;

  /// 팔린 상자의 원가.
  final int costOfSold;

  /// 차별화 비용(포장비 등, 내놓은 모든 상자).
  final int diffCost;
  final int haggleBonusPct;
  final int trust;
  final bool isDemand;
  final bool seasonSurge;
  final int heatCount;
  final int packagingFee;

  /// 가격 전략으로 인한 신뢰도 변화(거래 보너스 제외).
  final int trustDelta;

  /// 프리미엄 수요 잔량(판매 전/후). 시장가 이하에서는 0이에요.
  /// 미리보기는 잔량을 바꾸지 않고, 실제 판매 성공 때만 after를 저장해요.
  final double demandResidualBefore;
  final double demandResidualAfter;

  /// 단위 마진 = 내 판매가 − 내 총원가(상자당, 차별화 비용 전).
  int get unitMargin => listUnit - unitCost;

  /// 실제 순이익 = 판매액 − 팔린 상자 원가 − 차별화 비용.
  int get netProfit => revenue - costOfSold - diffCost;

  double get rate => parts.rate;
}
