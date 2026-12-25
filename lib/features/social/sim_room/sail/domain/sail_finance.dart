/// 「대항해 모페 거상」 Patch 3 금융 규칙: 보험과 파산 처리 단계(순수 함수).
///
/// 보험은 Lv3부터 출항 때 가입해요. 보험료는 화물 가치(원가 기준)의
/// 5.5%, 보상은 검증된 손실의 65%예요. 보상 대상은 해적·산적 습격과
/// 폭풍으로 잃은 화물뿐이고, 협상 양도·관세·세금·가격 하락은 보상하지
/// 않아요(양도 자체는 Patch 4B 전투에서 다뤄요).
library;

import 'sail_types.dart';

/// 보험료율: 화물 가치의 5.5%.
const double kSailInsurancePremiumRate = 0.055;

/// 보상률: 검증된 손실의 65%.
const double kSailInsurancePayoutRate = 0.65;

/// 창고 강제 매각 때 받는 보수적 청산 비율(원가의 70%).
const double kSailForcedSaleRate = 0.70;

/// Lv4 파산 재시작 때 받는 재기 자금(두캇). 동료·학습 기록·열린 레벨은
/// 그대로 유지하고, 빚과 재고만 정리해요.
const int kSailBankruptcyRestartGold = 500;

/// 화물 가치 [cargoValue](원가 기준)에 대한 보험료. 최소 1두캇이에요.
int sailInsurancePremium(int cargoValue) =>
    cargoValue <= 0 ? 0 : (cargoValue * kSailInsurancePremiumRate).ceil().clamp(1, 1 << 30).toInt();

/// 검증된 손실 [verifiedLoss]에 대한 보험 보상(내림).
int sailInsurancePayout(int verifiedLoss) =>
    verifiedLoss <= 0 ? 0 : (verifiedLoss * kSailInsurancePayoutRate).floor();

/// 보험이 보상하는 사건인지. 해적·산적 습격과 폭풍만 보상해요.
/// 모래폭풍·눈보라(육로 날씨), 관세 검문, 보급 부족, 양도·세금·
/// 가격 하락은 보상하지 않아요.
bool sailInsuranceCovers(SailVoyageEventType type) =>
    type == SailVoyageEventType.pirateAttack ||
    type == SailVoyageEventType.banditAttack ||
    type == SailVoyageEventType.storm;

/// 창고 강제 매각으로 받는 금액(원가의 70%, 내림).
int sailForcedSaleProceeds(int lotCost) =>
    lotCost <= 0 ? 0 : (lotCost * kSailForcedSaleRate).floor();

/// 파산 처리 단계. 레벨이 높을수록 강하게 적용해요.
enum SailBankruptcyStage {
  /// 아직 처리할 빚 위기가 아니에요.
  none,

  /// 1단계: 음수 금화를 긴급 대출로 전환해요(모든 레벨).
  emergencyLoan,

  /// 2단계: 창고 재고를 강제 매각해 빚을 갚아요(Lv3부터).
  forcedWarehouseSale,

  /// 3단계: 여분 선박을 압류·매각해 빚을 갚아요(Lv3부터).
  shipSeizure,

  /// 4단계: 파산 재시작(Lv4만). 동료·학습 기록·열린 레벨은 유지해요.
  bankruptcyRestart,
}

extension SailBankruptcyStageText on SailBankruptcyStage {
  String get label => switch (this) {
        SailBankruptcyStage.none => '정상',
        SailBankruptcyStage.emergencyLoan => '긴급 대출',
        SailBankruptcyStage.forcedWarehouseSale => '창고 강제 매각',
        SailBankruptcyStage.shipSeizure => '선박 압류',
        SailBankruptcyStage.bankruptcyRestart => '파산 재시작',
      };
}

/// 지금 상태가 빚 위기인지: 순자산이 음수이거나 빚이 대출 한도를 넘었어요.
bool sailIsInsolvent({required int netAssets, required int debt, required int debtLimit}) =>
    netAssets < 0 || debt > debtLimit;
