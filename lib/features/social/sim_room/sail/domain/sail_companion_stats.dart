/// 숙소 동료 직군 능력치(P1, 2026-12-17 확정 방향).
///
/// - 각 직군 동료는 **C등급**으로 두캇을 내고 고용해요(한 번 고용하면 다음 시즌에도 함께해요).
/// - 연결된 모페스쿨 과목에서 받은 **S등급 1개마다 기본 능력치 +1**(상한 [kSailCompanionStudyCap]).
/// - 공부는 더 좋은 혜택을 얻는 길일 뿐, 고용하지 않았거나 S등급이 0개여도 매매·출항은 그대로 할 수 있어요.
library;

/// C등급 고용비(두캇).
const int kSailCompanionHireCost = 200;

/// C등급 기본 능력치.
const int kSailCompanionBaseStat = 3;

/// 학습 S등급 보너스 상한(+12 → 최대 능력치 15).
const int kSailCompanionStudyCap = 12;

/// 직군별 능력치 1점당 효과와 연결 과목.
class SailCompanionPerk {
  const SailCompanionPerk(this.id, this.statName, this.subject, this.perPoint);
  final String id;
  final String statName;

  /// S등급을 세는 모페스쿨 과목.
  final String subject;

  /// 능력치 1점당 효과 설명.
  final String perPoint;
}

const List<SailCompanionPerk> kSailCompanionPerks = [
  SailCompanionPerk('negotiator', '교섭력', '영어 어휘', '매입가 −0.5%'),
  SailCompanionPerk('accountant', '정산력', '수학', '판매 대금 +0.5%'),
  SailCompanionPerk('navigator', '항로 판단', '과학', '항해 시간 −1%'),
  SailCompanionPerk('sailor', '적재 관리', '수학', '폭풍 화물 피해 −4%'),
  SailCompanionPerk('guard', '위험 판단', '수학', '해적·도적 습격 확률 −1%p'),
  SailCompanionPerk('secretary', '정보판단력', '영문법', '소문 값 −1두캇'),
];

SailCompanionPerk? sailCompanionPerk(String id) {
  for (final p in kSailCompanionPerks) {
    if (p.id == id) return p;
  }
  return null;
}

/// 학습 S등급 보너스(+N): 0~[kSailCompanionStudyCap].
int sailCompanionStudyBonus(int sCount) => sCount.clamp(0, kSailCompanionStudyCap).toInt();

/// 현재 능력치 = 기본 능력치 + 학습 S 보너스.
int sailCompanionStat(int sCount) => kSailCompanionBaseStat + sailCompanionStudyBonus(sCount);

/// 동료 등급(외형·초상화): C로 고용 → S등급 4개 이상 B → 8개 이상 A.
String sailCompanionGrade(int sCount) {
  final bonus = sailCompanionStudyBonus(sCount);
  if (bonus >= 8) return 'A';
  if (bonus >= 4) return 'B';
  return 'C';
}

/// 고용 중인 동료의 능력치(고용하지 않았으면 0 → 효과 없음).
class SailCrewPerks {
  const SailCrewPerks(this.stats);
  static const none = SailCrewPerks({});

  /// 직군 id → 현재 능력치(고용한 직군만).
  final Map<String, int> stats;

  int stat(String id) => stats[id] ?? 0;

  /// 협상가: 매입가 할인 천분율(1점당 0.5%).
  int get buyDiscountPermille => stat('negotiator') * 5;

  /// 회계사: 판매 대금 보너스 천분율(1점당 0.5%).
  int get sellBonusPermille => stat('accountant') * 5;

  /// 항해사: 항해 시간 배율(1점당 −1%).
  double get daysMul => 1 - stat('navigator') * 0.01;

  /// 선원: 폭풍 화물 피해 배율(1점당 −4%).
  double get stormMul => 1 - stat('sailor') * 0.04;

  /// 호위: 습격 확률 감소(1점당 1%p).
  double get raidCut => stat('guard') * 0.01;

  /// 비서: 소문 값 할인(1점당 1두캇).
  int get rumorCut => stat('secretary');

  /// 화면용: 지금 적용 중인 효과 한 줄.
  static String effectOf(String id, int stat) => switch (id) {
        'negotiator' => '매입가 −${_pct(stat * 5)}%',
        'accountant' => '판매 대금 +${_pct(stat * 5)}%',
        'navigator' => '항해 시간 −$stat%',
        'sailor' => '폭풍 화물 피해 −${stat * 4}%',
        'guard' => '해적·도적 습격 확률 −$stat%p',
        'secretary' => '소문 값 −$stat두캇',
        _ => '',
      };

  static String _pct(int permille) => permille % 10 == 0 ? '${permille ~/ 10}' : (permille / 10).toStringAsFixed(1);
}
