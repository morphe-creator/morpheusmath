/// 「대항해 모페 거상」 Lv1~4 규칙 플래그(Patch 1A 정의, Patch 2 적용).
///
/// Patch 2부터 이 플래그를 실제 플레이에 적용해요. 잠긴 변수는 화면에서
/// 숨기는 것만이 아니라 계산에서도 중립(배율 1, 확률 변화 0, 기능 차단)이에요.
/// 이미 열린 레벨은 손실 때문에 다시 잠그지 않고, Patch 2 이전 저장에서
/// 이미 쓰던 기능은 엔진 마이그레이션이 레벨을 올려 유지해요.
library;

/// 규칙 버전. Patch 5부터 역할 콘텐츠 기반(잠금 게이트·거점 모델)이 함께 써요.
const int kSailLevelRulesVersion = 6;

/// 레벨마다 단계적으로 여는 게임 변수.
enum SailVariable {
  /// 계절 시세.
  season,

  /// 시장 뉴스.
  news,

  /// 많이 사면 오르고 많이 팔면 떨어지는 거래 압력.
  tradePressure,

  /// 소문 정보의 낡음(신선도).
  rumorFreshness,

  /// 날씨 위험·예보.
  weatherRisk,

  /// 바람 방향(순풍·역풍)과 몬순.
  windDirection,

  /// 선원·동료 피로도.
  fatigue,

  /// 흥정.
  haggle,

  /// 프리미엄 판매와 차별화 전략.
  premiumSale,

  /// 항구 신뢰도.
  trust,

  /// 브랜드 이미지.
  brand,

  /// 지역 분쟁과 기업 결정.
  regionalConflict,

  /// 대출과 이자.
  loan,

  /// 보험.
  insurance,

  /// 복수 선박 운용.
  multipleShips,

  /// 카라반(육로)·통행세·관세.
  caravan,

  /// 해적 조우(탐지·도주·협상·전투 선택).
  pirateEncounter,

  /// 정부 세금·세율 사건.
  governmentTax,

  /// 정부 순찰.
  governmentPatrol,

  /// 민란(세금·물건값·신뢰도·순찰·해적 출몰에 영향).
  rebellion,

  /// 마을 상인·행인 말풍선 같은 정보 신호.
  townInfoSignal,
}

/// 레벨이 높을수록 강해지는 파산 정책. 어느 레벨에서도 동료, 학습 기록,
/// 이미 열린 레벨은 유지해요.
class SailBankruptcyPolicy {
  const SailBankruptcyPolicy({
    required this.emergencyLoan,
    required this.forcedWarehouseSale,
    required this.shipSeizure,
    required this.bankruptcyRestart,
  });

  /// 음수 금화를 긴급 대출로 전환해요(모든 레벨).
  final bool emergencyLoan;

  /// 창고 강제 매각으로 빚을 갚을 수 있어요.
  final bool forcedWarehouseSale;

  /// 선박 압류·매각까지 갈 수 있어요.
  final bool shipSeizure;

  /// 파산 재시작까지 갈 수 있어요.
  final bool bankruptcyRestart;

  /// 파산해도 동료는 유지해요.
  bool get keepsCompanions => true;

  /// 파산해도 학습 기록은 유지해요.
  bool get keepsLearningRecords => true;

  /// 파산해도 이미 열린 레벨은 다시 잠그지 않아요.
  bool get keepsUnlockedLevel => true;
}

/// 한 레벨의 규칙: 클리어 기준과 그 레벨에서 새로 여는 변수.
class SailLevelRule {
  const SailLevelRule({
    required this.level,
    required this.targetLevelProfit,
    required this.requiredSettledVoyages,
    required this.newVariables,
    required this.bankruptcyPolicy,
  });

  /// 1~4.
  final int level;

  /// 이 레벨을 클리어하는 데 필요한 레벨 수익(두캇).
  /// 레벨 수익 = 현재 순자산 − 레벨 시작 순자산 − 외부 투입금.
  final int targetLevelProfit;

  /// 이 레벨에서 정산까지 마쳐야 하는 항해 수.
  final int requiredSettledVoyages;

  /// 이 레벨에서 새로 여는 변수(이전 레벨 변수는 계속 열려 있어요).
  final Set<SailVariable> newVariables;

  final SailBankruptcyPolicy bankruptcyPolicy;
}

/// Lv1~4 규칙표. 수익 기준은 Lv1→2 500, Lv2→3 2,500, Lv3→4 7,500,
/// Lv4 클리어 15,000두캇이에요(봇 시뮬레이션으로 조정할 초기값).
const List<SailLevelRule> kSailLevelRules = [
  SailLevelRule(
    level: 1,
    targetLevelProfit: 500,
    requiredSettledVoyages: 3,
    // Lv1은 가격 차이, 매입·판매, 기본 항로, 적재량, 최소 선원, 보급,
    // 비용 합계, 동료 기여 같은 핵심 무역 판단만 열어요. 나머지 변수는
    // Patch 2부터 계산에서도 중립화해요.
    newVariables: {},
    bankruptcyPolicy: SailBankruptcyPolicy(
      emergencyLoan: true,
      forcedWarehouseSale: false,
      shipSeizure: false,
      bankruptcyRestart: false,
    ),
  ),
  SailLevelRule(
    level: 2,
    targetLevelProfit: 2500,
    requiredSettledVoyages: 6,
    newVariables: {
      SailVariable.rumorFreshness,
      SailVariable.season,
      SailVariable.news,
      SailVariable.tradePressure,
      SailVariable.weatherRisk,
      SailVariable.windDirection,
      SailVariable.fatigue,
      SailVariable.haggle,
    },
    bankruptcyPolicy: SailBankruptcyPolicy(
      emergencyLoan: true,
      forcedWarehouseSale: false,
      shipSeizure: false,
      bankruptcyRestart: false,
    ),
  ),
  SailLevelRule(
    level: 3,
    targetLevelProfit: 7500,
    requiredSettledVoyages: 8,
    newVariables: {
      SailVariable.trust,
      SailVariable.brand,
      SailVariable.premiumSale,
      SailVariable.regionalConflict,
      SailVariable.loan,
      SailVariable.insurance,
      SailVariable.multipleShips,
      SailVariable.caravan,
    },
    bankruptcyPolicy: SailBankruptcyPolicy(
      emergencyLoan: true,
      forcedWarehouseSale: true,
      shipSeizure: true,
      bankruptcyRestart: false,
    ),
  ),
  SailLevelRule(
    level: 4,
    targetLevelProfit: 15000,
    requiredSettledVoyages: 8,
    newVariables: {
      SailVariable.pirateEncounter,
      SailVariable.governmentPatrol,
      SailVariable.governmentTax,
      SailVariable.rebellion,
      SailVariable.townInfoSignal,
    },
    bankruptcyPolicy: SailBankruptcyPolicy(
      emergencyLoan: true,
      forcedWarehouseSale: true,
      shipSeizure: true,
      bankruptcyRestart: true,
    ),
  ),
];

/// [level]을 1~4로 자른 규칙.
SailLevelRule sailLevelRule(int level) =>
    kSailLevelRules[level.clamp(1, 4).toInt() - 1];

/// [level]까지 누적해서 열린 변수 전체.
Set<SailVariable> sailVariablesForLevel(int level) => {
      for (final rule in kSailLevelRules)
        if (rule.level <= level) ...rule.newVariables,
    };

/// [variable]이 처음 열리는 레벨.
int sailVariableUnlockedAt(SailVariable variable) {
  for (final rule in kSailLevelRules) {
    if (rule.newVariables.contains(variable)) return rule.level;
  }
  // 규칙표에 없는 변수는 Lv1 핵심 판단으로 봐요.
  return 1;
}

/// [level]에서 [variable]이 열려 있는지. Patch 2부터 엔진이 이 값으로
/// 잠긴 변수를 계산에서 중립화해요.
bool sailIsVariableUnlocked(int level, SailVariable variable) =>
    level >= sailVariableUnlockedAt(variable);

/// 변수 이름(화면 잠금 안내용).
String sailVariableLabel(SailVariable variable) => switch (variable) {
      SailVariable.season => '계절 시세',
      SailVariable.news => '시장 뉴스',
      SailVariable.tradePressure => '거래 압력',
      SailVariable.rumorFreshness => '소문 신선도',
      SailVariable.weatherRisk => '날씨 위험·예보',
      SailVariable.windDirection => '바람 방향·몬순',
      SailVariable.fatigue => '피로도',
      SailVariable.haggle => '흥정',
      SailVariable.premiumSale => '프리미엄 판매',
      SailVariable.trust => '항구 신뢰도',
      SailVariable.brand => '브랜드 이미지',
      SailVariable.regionalConflict => '지역 분쟁',
      SailVariable.loan => '대출',
      SailVariable.insurance => '보험',
      SailVariable.multipleShips => '복수 선박',
      SailVariable.caravan => '카라반(육로)',
      SailVariable.pirateEncounter => '해적 조우',
      SailVariable.governmentTax => '정부 세금',
      SailVariable.governmentPatrol => '정부 순찰',
      SailVariable.rebellion => '민란',
      SailVariable.townInfoSignal => '마을 정보 신호',
    };

/// 잠긴 변수를 쓰려고 할 때 보여 주는 안내.
String sailLockedVariableMessage(SailVariable variable) =>
    '${sailVariableLabel(variable)}은(는) 항해 Lv ${sailVariableUnlockedAt(variable)}부터 열려요.';

/// 습격(해적·산적) 위험 배율. 해적 조우 전투(Patch 4B)는 Lv2부터 열리지만,
/// 약한 해적은 Lv2부터 등장해 도주·협상 판단을 낮은 위험에서 배워요.
/// Lv1은 습격 없음, Lv2는 약하게, Lv3은 보통에 가깝게, Lv4는 그대로예요.
double sailRaidRiskScale(int level) => switch (level.clamp(1, 4).toInt()) {
      1 => 0.0,
      2 => 0.35,
      3 => 0.7,
      _ => 1.0,
    };

/// 습격으로 잃는 화물 비율 상한. 낮은 레벨일수록 한 번의 손실이 작아요.
double sailRaidLossCap(int level) => switch (level.clamp(1, 4).toInt()) {
      1 => 0.0,
      2 => 0.15,
      3 => 0.30,
      _ => 1.0,
    };
