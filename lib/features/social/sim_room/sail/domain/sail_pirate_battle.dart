/// 「대항해 모페 거상」 Patch 4B 해적 조우 전투 도메인(순수 Dart).
///
/// 에픽세븐식 고정 배치: 왼쪽 아군 4명(동료 6명 중 투입), 오른쪽 해적.
/// 이동·격자·사거리는 없고 행동 순서와 스킬 선택만으로 진행해요.
/// 체력 대신 사기를 쓰며, 사기가 0이면 후퇴해요. 선원은 모두 안전하고,
/// 결과는 화물 약탈/회수·사기 저하·후퇴·피로도·지연으로만 표현해요.
library;

import 'dart:math' as math;

import 'sail_contribution.dart';
import 'sail_core.dart';
import 'sail_fatigue.dart';
import 'sail_types.dart';

/// 동료 투입 순서 기본값(전열 남성·후열 여성 조합을 고르게 섞어요).
const List<String> kSailBattleCompanionIds = [
  'negotiator', // 이네스
  'navigator', // 아미나
  'secretary', // 바이올렛
  'accountant', // 마테오
  'sailor', // 토마스
  'guard', // 라시드
];

/// 전열 동료(해적 공격을 먼저 받아요). 나머지는 후열이에요.
const Set<String> kSailBattleFrontIds = {'accountant', 'sailor', 'guard'};

String sailBattleCompanionRole(String id) => switch (id) {
      'negotiator' => '협상가',
      'navigator' => '항해사',
      'secretary' => '정보 담당',
      'accountant' => '회계사',
      'sailor' => '선원',
      'guard' => '호위',
      _ => '선원',
    };

/// 캐릭터 전투 등급. 기존 학습 S등급 개수 경계(B 4개·A 8개)를 이어
/// S등급 12개(학습 보너스 상한)에서 S등급 스킬이 열려요. 이미 얻은
/// 등급은 내려가지 않아요(학습 기록은 줄지 않아요).
enum SailBattleGrade { c, b, a, s }

extension SailBattleGradeText on SailBattleGrade {
  String get label => switch (this) {
        SailBattleGrade.c => 'C',
        SailBattleGrade.b => 'B',
        SailBattleGrade.a => 'A',
        SailBattleGrade.s => 'S',
      };
}

SailBattleGrade sailBattleGradeForSCount(int sCount) {
  if (sCount >= 12) return SailBattleGrade.s;
  if (sCount >= 8) return SailBattleGrade.a;
  if (sCount >= 4) return SailBattleGrade.b;
  return SailBattleGrade.c;
}

/// 해적 강함. 현상금이 큰 해적일수록 스탯도 강해요.
enum SailPirateTier { weak, normal, strong, notorious }

extension SailPirateTierText on SailPirateTier {
  String get label => switch (this) {
        SailPirateTier.weak => '약함',
        SailPirateTier.normal => '보통',
        SailPirateTier.strong => '강함',
        SailPirateTier.notorious => '악명',
      };

  /// 패배했을 때 화물 손실 비율 기본값(레벨 상한 안에서 적용해요).
  double get defeatLossRate => switch (this) {
        SailPirateTier.weak => 0.12,
        SailPirateTier.normal => 0.20,
        SailPirateTier.strong => 0.32,
        SailPirateTier.notorious => 0.42,
      };

  /// 도주 기본 성공률. 아미나가 투입되면 올라가요.
  double get fleeBase => switch (this) {
        SailPirateTier.weak => 0.75,
        SailPirateTier.normal => 0.55,
        SailPirateTier.strong => 0.45,
        SailPirateTier.notorious => 0.30,
      };
}

enum SailEncounterPhase { detected, battle, resolved }

enum SailEncounterChoice { flee, fight, surrenderCargo, negotiateMoney, signal }

extension SailEncounterChoiceText on SailEncounterChoice {
  String get label => switch (this) {
        SailEncounterChoice.flee => '도주한다',
        SailEncounterChoice.fight => '싸운다',
        SailEncounterChoice.surrenderCargo => '화물 일부를 양도한다',
        SailEncounterChoice.negotiateMoney => '돈을 제시해 협상한다',
        SailEncounterChoice.signal => '정부군 신호를 보내고 버틴다',
      };
}

enum SailBattleOutcome {
  escaped,
  pirateRetreat,
  governmentArrived,
  surrendered,
  negotiated,
  defeated,
}

extension SailBattleOutcomeText on SailBattleOutcome {
  String get label => switch (this) {
        SailBattleOutcome.escaped => '도주 성공',
        SailBattleOutcome.pirateRetreat => '해적 후퇴',
        SailBattleOutcome.governmentArrived => '정부군 도착',
        SailBattleOutcome.surrendered => '화물 양도',
        SailBattleOutcome.negotiated => '협상 성공',
        SailBattleOutcome.defeated => '화물 일부를 빼앗김',
      };
}

/// 자동전투 태도. 수동(manual)이면 오프라인이어도 조우가 멈춰 기다려요.
enum SailAutoBattleMode { manual, safe, balanced, aggressive, negotiateFirst }

extension SailAutoBattleModeText on SailAutoBattleMode {
  String get label => switch (this) {
        SailAutoBattleMode.manual => '직접 지휘',
        SailAutoBattleMode.safe => '안전 우선',
        SailAutoBattleMode.balanced => '균형',
        SailAutoBattleMode.aggressive => '공격적',
        SailAutoBattleMode.negotiateFirst => '협상 우선',
      };

  String get description => switch (this) {
        SailAutoBattleMode.manual => '조우가 생기면 멈춰서 직접 고를 때까지 기다려요.',
        SailAutoBattleMode.safe => '도주·양도·회복을 먼저 봐요.',
        SailAutoBattleMode.balanced => '기대손실이 낮은 쪽을 골라요.',
        SailAutoBattleMode.aggressive => '현상금과 빠른 후퇴 유도를 노려요.',
        SailAutoBattleMode.negotiateFirst => '큰 해적과는 먼저 돈 협상을 시도해요.',
      };
}

/// 양도 기본 비율 15%. 이네스 협상 성공 시 10%, 강한 성공 시 5%예요.
const double kSailSurrenderBaseRate = 0.15;
const double kSailSurrenderNegotiatedRate = 0.10;
const double kSailSurrenderStrongRate = 0.05;

/// 승리 현상금 기본 화물 가치 5%, 악명 해적단 첫 승리만 최대 8%예요.
const double kSailBountyBaseRate = 0.05;
const double kSailBountyNotoriousFirstRate = 0.08;

/// 시즌 현상금 총액 상한(두캇). 반복 사냥으로 돈을 벌지 못하게 해요.
const int kSailSeasonBountyCap = 3000;

/// 같은 해적단 반복 승리 현상금 감소: 100% → 60% → 30% → 0%.
double sailBountyRepeatFactor(int priorWins) => switch (priorWins) {
      <= 0 => 1.0,
      1 => 0.6,
      2 => 0.3,
      _ => 0.0,
    };

/// 현상금 계산. 빈 배(화물 가치 0)에는 현상금이 없어요.
int sailBountyFor({
  required int cargoValue,
  required SailPirateTier tier,
  required int priorWins,
  required int seasonBountySoFar,
  bool governmentArrived = false,
}) {
  if (cargoValue <= 0) return 0;
  final rate = tier == SailPirateTier.notorious && priorWins == 0
      ? kSailBountyNotoriousFirstRate
      : kSailBountyBaseRate;
  var bounty = (cargoValue * rate * sailBountyRepeatFactor(priorWins)).floor();
  if (governmentArrived) bounty = bounty ~/ 2;
  final room = math.max(0, kSailSeasonBountyCap - seasonBountySoFar);
  return math.min(bounty, room);
}

// ───────────────────────── 스킬 ─────────────────────────

/// 스킬 구분: 기본공격 / 기본스킬(C) / B / A / S 등급 스킬.
enum SailSkillTier { basicAttack, basicSkill, gradeB, gradeA, gradeS }

extension SailSkillTierText on SailSkillTier {
  String get label => switch (this) {
        SailSkillTier.basicAttack => '기본공격',
        SailSkillTier.basicSkill => '기본스킬',
        SailSkillTier.gradeB => 'B등급',
        SailSkillTier.gradeA => 'A등급',
        SailSkillTier.gradeS => 'S등급',
      };
}

class SailBattleSkill {
  const SailBattleSkill({
    required this.id,
    required this.companionId,
    required this.name,
    required this.tier,
    required this.cooldown,
    required this.description,
    this.oncePerBattle = false,
  });

  final String id;
  final String companionId;
  final String name;
  final SailSkillTier tier;

  /// 쿨타임(그 캐릭터의 행동 횟수 기준). 0이면 매 행동 쓸 수 있어요.
  final int cooldown;
  final String description;
  final bool oncePerBattle;
}

/// 동료별 스킬표(등급별 스킬 설계 문서 기준).
/// 혼합등급 보고서 지적 반영: 이네스 회복 상향, 라시드 광역
/// 「사막 돌풍」 쿨타임 5행동, 등급 스킬이 기본공격보다 약해지는
/// 역전 구간이 없도록 등급 스킬 수치를 기본공격 이상으로 잡았어요.
const List<SailBattleSkill> kSailBattleSkills = [
  // 이네스 — 협상가·사기 회복·약화
  SailBattleSkill(id: 'ines_atk', companionId: 'negotiator', name: '인장 탄환', tier: SailSkillTier.basicAttack, cooldown: 0, description: '해적 한 명의 사기를 낮춰요.'),
  SailBattleSkill(id: 'ines_c', companionId: 'negotiator', name: '격려의 말', tier: SailSkillTier.basicSkill, cooldown: 2, description: '아군 한 명의 사기를 크게 회복해요.'),
  SailBattleSkill(id: 'ines_b', companionId: 'negotiator', name: '빛나는 협상 인장', tier: SailSkillTier.gradeB, cooldown: 3, description: '해적 한 명의 사기를 낮추고 공격을 약화해요.'),
  SailBattleSkill(id: 'ines_a', companionId: 'negotiator', name: '항구의 약속', tier: SailSkillTier.gradeA, cooldown: 5, description: '아군 전체 사기 회복, 해적 전체 사기 저하.'),
  SailBattleSkill(id: 'ines_s', companionId: 'negotiator', name: '황금 항로 선언', tier: SailSkillTier.gradeS, cooldown: 0, oncePerBattle: true, description: '아군 전체를 크게 회복하고 해적 공격을 약화해요. 큰 해적 협상 요구액도 낮춰요.'),
  // 아미나 — 항해사·바람 버프·회복
  SailBattleSkill(id: 'amina_atk', companionId: 'navigator', name: '바람 화살', tier: SailSkillTier.basicAttack, cooldown: 0, description: '해적 한 명의 사기를 낮추고 행동 순서를 늦춰요.'),
  SailBattleSkill(id: 'amina_c', companionId: 'navigator', name: '순풍 노래', tier: SailSkillTier.basicSkill, cooldown: 2, description: '아군 전체 속도 상승, 피로도 소량 회복.'),
  SailBattleSkill(id: 'amina_b', companionId: 'navigator', name: '회피 항로', tier: SailSkillTier.gradeB, cooldown: 3, description: '아군 전체 회피 상승, 해적 추격 약화.'),
  SailBattleSkill(id: 'amina_a', companionId: 'navigator', name: '순풍 항로', tier: SailSkillTier.gradeA, cooldown: 5, description: '아군 전체 속도·회피 버프, 해적 추격 무효화.'),
  SailBattleSkill(id: 'amina_s', companionId: 'navigator', name: '별바람 항해술', tier: SailSkillTier.gradeS, cooldown: 0, oncePerBattle: true, description: '아군 전체 행동 순서를 앞당기고 피로도를 회복해요. 도주 성공률도 올려요.'),
  // 바이올렛 — 정보 담당·명중 버프·약점 표시
  SailBattleSkill(id: 'violet_atk', companionId: 'secretary', name: '별빛 표시', tier: SailSkillTier.basicAttack, cooldown: 0, description: '해적 한 명의 사기를 낮추고 약점을 표시해요.'),
  SailBattleSkill(id: 'violet_c', companionId: 'secretary', name: '정확한 한마디', tier: SailSkillTier.basicSkill, cooldown: 2, description: '아군 한 명의 사기 회복과 명중·회피 버프.'),
  SailBattleSkill(id: 'violet_b', companionId: 'secretary', name: '숨은 의도 읽기', tier: SailSkillTier.gradeB, cooldown: 3, description: '해적 다음 행동을 예고하고 아군 행동 순서를 앞당겨요.'),
  SailBattleSkill(id: 'violet_a', companionId: 'secretary', name: '은하 지도', tier: SailSkillTier.gradeA, cooldown: 5, description: '해적 전체 약점 표시와 아군 명중 버프.'),
  SailBattleSkill(id: 'violet_s', companionId: 'secretary', name: '진실의 망원경', tier: SailSkillTier.gradeS, cooldown: 0, oncePerBattle: true, description: '강한 해적의 약점을 확정 표시하고 아군 공격을 강화해요. 협상 성공 가능성도 정확히 보여 줘요.'),
  // 마테오 — 회계사·화물 방어 공격
  SailBattleSkill(id: 'mateo_atk', companionId: 'accountant', name: '계산 방패', tier: SailSkillTier.basicAttack, cooldown: 0, description: '해적 한 명의 사기를 낮추고 자기 방어를 올려요.'),
  SailBattleSkill(id: 'mateo_c', companionId: 'accountant', name: '화물 우선순위', tier: SailSkillTier.basicSkill, cooldown: 2, description: '아군 전체 방어 상승, 화물 손실 위험 감소.'),
  SailBattleSkill(id: 'mateo_b', companionId: 'accountant', name: '손익분기 일격', tier: SailSkillTier.gradeB, cooldown: 3, description: '해적 한 명의 사기를 크게 낮춰요. 약점 표시면 더 강해요.'),
  SailBattleSkill(id: 'mateo_a', companionId: 'accountant', name: '황금 장부 결계', tier: SailSkillTier.gradeA, cooldown: 5, description: '아군 전체 방어막, 화물 손실 위험 크게 감소.'),
  SailBattleSkill(id: 'mateo_s', companionId: 'accountant', name: '무손실 장부', tier: SailSkillTier.gradeS, cooldown: 0, oncePerBattle: true, description: '아군 방어막을 만들고 패배·양도 때 고가 화물을 먼저 지켜요.'),
  // 토마스 — 선원·전열 방어·수리
  SailBattleSkill(id: 'thomas_atk', companionId: 'sailor', name: '대지 망치', tier: SailSkillTier.basicAttack, cooldown: 0, description: '해적 한 명의 사기를 낮추고 자기 방어 버프.'),
  SailBattleSkill(id: 'thomas_c', companionId: 'sailor', name: '화물 고정', tier: SailSkillTier.basicSkill, cooldown: 2, description: '전열 방어 상승, 화물 손실 위험 감소.'),
  SailBattleSkill(id: 'thomas_b', companionId: 'sailor', name: '돛 수리', tier: SailSkillTier.gradeB, cooldown: 3, description: '아군 전체 피로도 소량 회복, 속도 저하 해제.'),
  SailBattleSkill(id: 'thomas_a', companionId: 'sailor', name: '돛을 지켜라', tier: SailSkillTier.gradeA, cooldown: 5, description: '아군 전체 방어막, 해적 전체 행동 순서 지연.'),
  SailBattleSkill(id: 'thomas_s', companionId: 'sailor', name: '대지의 닻', tier: SailSkillTier.gradeS, cooldown: 0, oncePerBattle: true, description: '아군 전체 방어막과 지연 면역. 패배 손실 상한과 지연을 줄여요.'),
  // 라시드 — 호위·강한 공격·방어선
  SailBattleSkill(id: 'rashid_atk', companionId: 'guard', name: '모래 검격', tier: SailSkillTier.basicAttack, cooldown: 0, description: '해적 한 명의 사기를 크게 낮춰요.'),
  SailBattleSkill(id: 'rashid_c', companionId: 'guard', name: '방어선 지휘', tier: SailSkillTier.basicSkill, cooldown: 2, description: '전열 방어 상승, 해적 공격을 자기에게 유도해요.'),
  SailBattleSkill(id: 'rashid_b', companionId: 'guard', name: '사막 돌풍', tier: SailSkillTier.gradeB, cooldown: 5, description: '해적 전체 사기를 낮추고 속도를 늦춰요.'),
  SailBattleSkill(id: 'rashid_a', companionId: 'guard', name: '현상금 청구', tier: SailSkillTier.gradeA, cooldown: 5, description: '강한 해적에게 큰 사기 감소, 승리 시 현상금 청구 확정.'),
  SailBattleSkill(id: 'rashid_s', companionId: 'guard', name: '사막의 수호자', tier: SailSkillTier.gradeS, cooldown: 0, oncePerBattle: true, description: '아군 전체 방어 버프와 해적 전체 사기 저하. 정부군 도착을 앞당겨요.'),
  // 일반 선원(고용하지 않은 자리)
  SailBattleSkill(id: 'crew_atk', companionId: 'crew', name: '힘찬 노 젓기', tier: SailSkillTier.basicAttack, cooldown: 0, description: '해적 한 명의 사기를 낮춰요.'),
  SailBattleSkill(id: 'crew_c', companionId: 'crew', name: '갑판 지키기', tier: SailSkillTier.basicSkill, cooldown: 2, description: '자기 방어와 전열 사기를 조금 올려요.'),
];

SailBattleSkill? sailBattleSkillById(String id) {
  for (final s in kSailBattleSkills) {
    if (s.id == id) return s;
  }
  return null;
}

// Legacy or unrecognized companion roles can still act as ordinary crew.
String _battleSkillCompanionId(String? companionId) =>
    kSailBattleSkills.any((s) => s.companionId == companionId)
        ? companionId!
        : 'crew';

/// 동료의 기본공격 · 기본스킬 · 현재 등급의 최고 등급 스킬.
/// C등급이면 세 번째 버튼은 B등급 스킬 잠금 미리보기예요.
/// 일반 선원은 등급 스킬이 없으므로 기본 버튼 두 개만 표시해요.
List<SailBattleSkill> sailBattleSkillButtons(String companionId, SailBattleGrade grade) {
  final role = _battleSkillCompanionId(companionId);
  final mine = [for (final s in kSailBattleSkills) if (s.companionId == role) s];
  SailBattleSkill? pick(SailSkillTier t) =>
      mine.where((s) => s.tier == t).firstOrNull;
  final top = switch (grade) {
    SailBattleGrade.c => SailSkillTier.gradeB,
    SailBattleGrade.b => SailSkillTier.gradeB,
    SailBattleGrade.a => SailSkillTier.gradeA,
    SailBattleGrade.s => SailSkillTier.gradeS,
  };
  final gradeSkill = pick(top);
  return [
    pick(SailSkillTier.basicAttack)!,
    pick(SailSkillTier.basicSkill)!,
    if (gradeSkill != null) gradeSkill,
  ];
}

/// 등급에서 이 스킬이 열렸는지.
bool sailBattleSkillUnlocked(SailBattleSkill skill, SailBattleGrade grade, {required bool hired}) {
  if (!hired) return skill.tier == SailSkillTier.basicAttack || skill.tier == SailSkillTier.basicSkill;
  return switch (skill.tier) {
    SailSkillTier.basicAttack || SailSkillTier.basicSkill => true,
    SailSkillTier.gradeB => grade.index >= SailBattleGrade.b.index,
    SailSkillTier.gradeA => grade.index >= SailBattleGrade.a.index,
    SailSkillTier.gradeS => grade == SailBattleGrade.s,
  };
}

// ───────────────────────── 유닛 ─────────────────────────

/// 투입 동료 한 명의 입력값(엔진이 학습 기록·피로도에서 만들어요).
class SailBattlePartyMember {
  const SailBattlePartyMember({
    required this.companionId,
    required this.hired,
    required this.grade,
    required this.stat,
    required this.fatigue,
  });

  final String companionId;
  final bool hired;
  final SailBattleGrade grade;

  /// 기본 능력치(고용 전이면 0). 전투 스탯은 여기서 파생해요.
  final int stat;
  final double fatigue;
}

class SailBattleUnit {
  SailBattleUnit({
    required this.id,
    required this.name,
    required this.isAlly,
    this.companionId,
    this.grade = SailBattleGrade.c,
    this.hired = false,
    this.frontRow = false,
    this.isCaptain = false,
    required this.maxMorale,
    required this.morale,
    required this.attack,
    required this.defense,
    required this.speed,
    this.fatigue = 0,
    this.stat = 0,
  });

  final String id;
  final String name;
  final bool isAlly;
  final String? companionId;
  final SailBattleGrade grade;
  final bool hired;
  final bool frontRow;
  final bool isCaptain;
  final double maxMorale;
  double morale;
  final double attack;
  final double defense;
  final double speed;
  double fatigue;
  final int stat;

  double shield = 0;
  final Map<String, int> cooldowns = {};
  final Set<String> usedOnce = {};

  // 버프·디버프 만료 시점(전투 전체 행동 수 기준).
  int attackUpUntil = -1;
  int defenseUpUntil = -1;
  int speedUpUntil = -1;
  int evadeUntil = -1;
  int weakenUntil = -1;
  int markedUntil = -1;
  int slowUntil = -1;
  bool taunt = false;

  bool get alive => morale > 0;
  double get moraleRatio => maxMorale <= 0 ? 0 : (morale / maxMorale).clamp(0, 1).toDouble();
  double get fatigueMul => sailFatigueMultiplier(fatigue);

  int cooldownOf(String skillId) => cooldowns[skillId] ?? 0;

  bool canUse(SailBattleSkill skill) =>
      alive &&
      sailBattleSkillUnlocked(skill, grade, hired: hired) &&
      cooldownOf(skill.id) <= 0 &&
      !(skill.oncePerBattle && usedOnce.contains(skill.id));

  List<SailBattleSkill> get skillButtons =>
      sailBattleSkillButtons(companionId ?? 'crew', grade);

  Map<String, dynamic> toJson() => {
        'id': id,
        'n': name,
        'ally': isAlly,
        if (companionId != null) 'cid': companionId,
        'g': grade.name,
        'hired': hired,
        'front': frontRow,
        'cap': isCaptain,
        'max': maxMorale,
        'mor': morale,
        'atk': attack,
        'def': defense,
        'spd': speed,
        'fat': fatigue,
        'stat': stat,
        if (shield > 0) 'sh': shield,
        if (cooldowns.isNotEmpty) 'cd': cooldowns,
        if (usedOnce.isNotEmpty) 'once': usedOnce.toList(),
        'au': attackUpUntil,
        'du': defenseUpUntil,
        'su': speedUpUntil,
        'eu': evadeUntil,
        'wu': weakenUntil,
        'mu': markedUntil,
        'slu': slowUntil,
        if (taunt) 'taunt': true,
      };

  factory SailBattleUnit.fromJson(Map<String, dynamic> j) {
    final u = SailBattleUnit(
      id: j['id'] as String,
      name: j['n'] as String,
      isAlly: j['ally'] == true,
      companionId: j['cid'] as String?,
      grade: SailBattleGrade.values.firstWhere(
          (g) => g.name == j['g'], orElse: () => SailBattleGrade.c),
      hired: j['hired'] == true,
      frontRow: j['front'] == true,
      isCaptain: j['cap'] == true,
      maxMorale: (j['max'] as num).toDouble(),
      morale: (j['mor'] as num).toDouble(),
      attack: (j['atk'] as num).toDouble(),
      defense: (j['def'] as num).toDouble(),
      speed: (j['spd'] as num).toDouble(),
      fatigue: ((j['fat'] as num?)?.toDouble() ?? 0).clamp(0, 100).toDouble(),
      stat: (j['stat'] as num?)?.toInt() ?? 0,
    );
    u.shield = (j['sh'] as num?)?.toDouble() ?? 0;
    final cd = j['cd'] as Map?;
    if (cd != null) {
      cd.forEach((k, v) => u.cooldowns[k as String] = (v as num).toInt());
    }
    u.usedOnce.addAll(((j['once'] as List?) ?? const []).whereType<String>());
    u.attackUpUntil = (j['au'] as num?)?.toInt() ?? -1;
    u.defenseUpUntil = (j['du'] as num?)?.toInt() ?? -1;
    u.speedUpUntil = (j['su'] as num?)?.toInt() ?? -1;
    u.evadeUntil = (j['eu'] as num?)?.toInt() ?? -1;
    u.weakenUntil = (j['wu'] as num?)?.toInt() ?? -1;
    u.markedUntil = (j['mu'] as num?)?.toInt() ?? -1;
    u.slowUntil = (j['slu'] as num?)?.toInt() ?? -1;
    u.taunt = j['taunt'] == true;
    return u;
  }
}

// ───────────────────────── 조우 ─────────────────────────

class SailPirateEncounter {
  SailPirateEncounter({
    required this.id,
    required this.voyageId,
    required this.tier,
    required this.groupId,
    required this.pirateName,
    required this.level,
    required this.routeKind,
    required this.cargoValue,
    required this.cargoCrates,
    required this.detectedAtMs,
    required this.detectedDayOffset,
    required this.detectedProgress,
    required this.seed,
    required this.allies,
    required this.pirates,
    required this.fleeChance,
    required this.negotiateOffer,
    required this.negotiateChance,
    required this.bountyPreview,
    required this.governmentEtaActions,
    this.firstEncounter = false,
    this.shieldItem = false,
    this.priorWins = 0,
    this.seasonBountySoFar = 0,
  });

  final String id;
  final String voyageId;
  final SailPirateTier tier;

  /// 같은 해적단 반복 승리 현상금 감소를 세는 키.
  final String groupId;
  final String pirateName;
  final int level;
  final SailRouteKind routeKind;
  final int cargoValue;
  final int cargoCrates;
  final int detectedAtMs;
  final double detectedDayOffset;
  final double detectedProgress;
  final int seed;
  final bool firstEncounter;
  final bool shieldItem;
  final int priorWins;
  final int seasonBountySoFar;

  List<SailBattleUnit> allies;
  final List<SailBattleUnit> pirates;

  SailEncounterPhase phase = SailEncounterPhase.detected;
  SailBattleOutcome? outcome;

  /// 화면에 실제로 드러나 멈춘 조우인지. 드러나기 전에 도착 시각까지
  /// 시간이 흘렀으면 자동전투 태도로 해결하고 정산을 막지 않아요.
  bool activated = false;

  double fleeChance;
  int negotiateOffer;
  double negotiateChance;
  int bountyPreview;
  int governmentEtaActions;
  bool signalSent = false;
  bool negotiationFailed = false;

  /// 화물 손실 위험(해적 화물 노리기 스킬로 오르고 방어로 내려가요).
  double cargoRisk = 0;

  int round = 0;
  int actionCount = 0;
  int rngCounter = 0;
  List<String> turnQueue = [];
  final List<String> log = [];

  // 결과(정산 분리 표시용).
  double cargoLossRate = 0;
  int moneyPaid = 0;
  int bounty = 0;
  double delayDays = 0;
  double fatigueGain = 0;
  int trustGain = 0;
  String resultText = '';

  /// 엔진이 결과를 항해 일정·화물에 반영했는지(중복 반영 방지).
  bool applied = false;

  /// 조우가 멈춘 실제 시간(ms). 항해 진행률 계산에서 빼요.
  int appliedPauseMs = 0;

  bool get isBandit => routeKind == SailRouteKind.land;
  String get who => isBandit ? '산적' : '해적';
  bool get resolved => phase == SailEncounterPhase.resolved;
  bool get isBigPirate =>
      tier == SailPirateTier.strong || tier == SailPirateTier.notorious;

  /// 탐지 화면 선택지. 약한 해적은 도주·전투로 배우고, 보통부터
  /// 양도, 큰 해적부터 돈 협상과 정부군 신호가 열려요.
  List<SailEncounterChoice> get choices => [
        SailEncounterChoice.flee,
        SailEncounterChoice.fight,
        if (tier != SailPirateTier.weak) SailEncounterChoice.surrenderCargo,
        if (isBigPirate) SailEncounterChoice.negotiateMoney,
        if (isBigPirate) SailEncounterChoice.signal,
      ];

  List<SailBattleUnit> get aliveAllies => [for (final u in allies) if (u.alive) u];
  List<SailBattleUnit> get alivePirates => [for (final u in pirates) if (u.alive) u];

  SailBattleUnit? unitById(String id) {
    for (final u in [...allies, ...pirates]) {
      if (u.id == id) return u;
    }
    return null;
  }

  /// 지금 행동할 유닛(아군이면 플레이어/자동전투가 스킬을 골라요).
  SailBattleUnit? get currentUnit {
    while (turnQueue.isNotEmpty) {
      final u = unitById(turnQueue.first);
      if (u != null && u.alive) return u;
      turnQueue.removeAt(0);
    }
    return null;
  }

  /// 다음 행동 순서 표시용 이름 목록.
  List<String> get turnOrderNames => [
        for (final id in turnQueue)
          if (unitById(id)?.alive ?? false) unitById(id)!.name,
      ];

  double _rand() => sailRand(seed, [rngCounter++, 4401]);

  void _log(String text) {
    log.add(text);
    if (log.length > 40) log.removeRange(0, log.length - 40);
  }

  /// 투입 파티 교체(탐지 단계에서만). 확률·협상액도 다시 계산해요.
  void refreshParty(List<SailBattlePartyMember> party) {
    if (phase != SailEncounterPhase.detected) return;
    allies = [for (var i = 0; i < party.length; i++) _allyUnit(party[i], i)];
    final odds = _oddsFor(party, tier, cargoValue);
    fleeChance = odds.flee;
    negotiateOffer = odds.offer;
    negotiateChance = odds.negotiate;
  }

  // ── 탐지 선택 ──

  /// 선택 적용. 전투로 이어지면 phase가 battle이 되고, 끝나면
  /// outcome이 정해져요. 잘못된 선택이면 false예요.
  bool applyChoice(SailEncounterChoice choice) {
    if (phase != SailEncounterPhase.detected) return false;
    if (!choices.contains(choice)) return false;
    switch (choice) {
      case SailEncounterChoice.fight:
        _startBattle();
        _log('$who선과 마주 섰어요. 화물과 항해를 지키는 것이 목표예요. 선원은 모두 안전해요.');
        return true;
      case SailEncounterChoice.signal:
        signalSent = true;
        _startBattle();
        _log('정부군 신호를 보냈어요. 순찰선이 도착할 때까지 버텨요. 선원은 모두 안전해요.');
        return true;
      case SailEncounterChoice.flee:
        if (_rand() < fleeChance) {
          _resolve(SailBattleOutcome.escaped,
              '바람을 타고 안전하게 벗어났어요. 화물 손실은 없고 조금 늦어졌어요. 선원은 모두 안전해요.',
              delay: 0.5);
        } else {
          _log('도주에 실패했어요. $who이 먼저 기세를 잡고 전투가 시작돼요. 선원은 모두 안전해요.');
          _startBattle(pirateFirst: true);
        }
        return true;
      case SailEncounterChoice.surrenderCargo:
        final rate = _surrenderRate();
        _resolve(SailBattleOutcome.surrendered,
            '화물 일부(${(rate * 100).round()}%)를 건네고 안전하게 지나갔어요. 선원은 모두 안전해요.',
            lossRate: rate, delay: 0.25);
        return true;
      case SailEncounterChoice.negotiateMoney:
        if (_rand() < negotiateChance) {
          moneyPaid = negotiateOffer;
          _resolve(SailBattleOutcome.negotiated,
              '$negotiateOffer두캇을 건네고 안전하게 지나갔어요. 선원은 모두 안전해요.',
              delay: 0.25);
        } else {
          negotiationFailed = true;
          _log('$who이 제안을 거절했어요. 기세가 올라 전투가 시작돼요. 선원은 모두 안전해요.');
          _startBattle(moraleBuff: true);
        }
        return true;
    }
  }

  /// 이네스 협상 판정으로 양도 비율을 정해요(15% → 10% → 5%).
  double _surrenderRate() {
    final ines = allies.where((u) => u.companionId == 'negotiator' && u.hired).firstOrNull;
    if (ines == null) return kSailSurrenderBaseRate;
    final base = 0.35 + ines.stat * 0.03 + ines.grade.index * 0.06;
    final chance = (base + sailFatigueSuccessAdjustment(ines.fatigue)).clamp(0.05, 0.9).toDouble();
    final roll = _rand();
    if (roll < chance * 0.35) return kSailSurrenderStrongRate;
    if (roll < chance) return kSailSurrenderNegotiatedRate;
    return kSailSurrenderBaseRate;
  }

  // ── 전투 진행 ──

  void _startBattle({bool pirateFirst = false, bool moraleBuff = false}) {
    phase = SailEncounterPhase.battle;
    if (moraleBuff) {
      // 협상 실패: 해적 사기 버프(설계안). 이네스 S등급이 있으면 일부 지워요.
      final inesS = allies.any((u) =>
          u.companionId == 'negotiator' && u.grade == SailBattleGrade.s && u.hired);
      final mul = inesS ? 1.05 : 1.15;
      for (final p in pirates) {
        p.morale = math.min(p.maxMorale * mul, p.morale * mul);
      }
      _log(inesS
          ? '이네스의 황금 항로 선언이 $who의 기세를 일부 눌렀어요.'
          : '$who의 사기가 올랐어요.');
    }
    _nextRound(pirateFirst: pirateFirst);
    _advancePirates();
  }

  void _nextRound({bool pirateFirst = false}) {
    round++;
    final units = [...aliveAllies, ...alivePirates];
    double speedOf(SailBattleUnit u) =>
        u.speed +
        (u.speedUpUntil >= actionCount ? 3 : 0) -
        (u.slowUntil >= actionCount ? 3 : 0);
    units.sort((a, b) {
      if (pirateFirst && a.isAlly != b.isAlly) return a.isAlly ? 1 : -1;
      final bySpeed = speedOf(b).compareTo(speedOf(a));
      if (bySpeed != 0) return bySpeed;
      return a.id.compareTo(b.id);
    });
    turnQueue = [for (final u in units) u.id];
    // 쿨타임은 그 캐릭터의 행동 횟수 기준으로 줄어요.
    for (final u in units) {
      for (final k in u.cooldowns.keys.toList()) {
        if (u.cooldowns[k]! > 0) u.cooldowns[k] = u.cooldowns[k]! - 1;
      }
    }
  }

  /// 아군 행동 적용. 해적 턴은 자동으로 이어서 진행해요.
  bool applyAllySkill(String skillId, {String? targetId}) {
    if (phase != SailEncounterPhase.battle || resolved) return false;
    final actor = currentUnit;
    if (actor == null || !actor.isAlly) return false;
    final skill = sailBattleSkillById(skillId);
    if (skill == null ||
        skill.companionId != _battleSkillCompanionId(actor.companionId)) {
      return false;
    }
    if (!actor.canUse(skill)) return false;
    turnQueue.removeAt(0);
    _useSkill(actor, skill, targetId: targetId);
    if (skill.cooldown > 0) actor.cooldowns[skill.id] = skill.cooldown;
    if (skill.oncePerBattle) actor.usedOnce.add(skill.id);
    _afterAction();
    if (!resolved) _advancePirates();
    return true;
  }

  /// 전투 중 도주(탐지 때보다 성공률이 낮아요).
  bool fleeDuringBattle() {
    if (phase != SailEncounterPhase.battle || resolved) return false;
    final chance = (fleeChance - 0.15).clamp(0.05, 0.9).toDouble();
    if (_rand() < chance) {
      _resolve(SailBattleOutcome.escaped,
          '전투 중에 바람을 타고 벗어났어요. 화물 손실은 없어요. 선원은 모두 안전해요.',
          delay: 0.5);
    } else {
      _log('도주에 실패했어요. $who이 계속 따라붙어요. 선원은 모두 안전해요.');
      final actor = currentUnit;
      if (actor != null && actor.isAlly) turnQueue.removeAt(0);
      _afterAction();
      if (!resolved) _advancePirates();
    }
    return true;
  }

  /// 전투 중 양도(전투 전보다 손실이 조금 커요).
  bool surrenderDuringBattle() {
    if (phase != SailEncounterPhase.battle || resolved) return false;
    final rate = _surrenderRate() + 0.05;
    _resolve(SailBattleOutcome.surrendered,
        '화물 일부(${(rate * 100).round()}%)를 건네고 안전하게 지나갔어요. 선원은 모두 안전해요.',
        lossRate: rate, delay: 0.25);
    return true;
  }

  /// 전투 중 정부군 신호(큰 해적·Lv4 순찰이 있을 때).
  bool signalDuringBattle() {
    if (phase != SailEncounterPhase.battle || resolved || signalSent) return false;
    if (!isBigPirate && level < 4) return false;
    signalSent = true;
    _log('정부군 신호를 보냈어요. 순찰선이 도착할 때까지 버텨요.');
    return true;
  }

  void _advancePirates() {
    var guard = 0;
    while (!resolved && guard++ < 80) {
      final actor = currentUnit;
      if (actor == null) {
        _nextRound();
        continue;
      }
      if (actor.isAlly) return;
      turnQueue.removeAt(0);
      _pirateAct(actor);
      _afterAction();
    }
  }

  void _afterAction() {
    actionCount++;
    if (resolved) return;
    if (alivePirates.isEmpty) {
      bounty = sailBountyFor(
        cargoValue: cargoValue,
        tier: tier,
        priorWins: priorWins,
        seasonBountySoFar: seasonBountySoFar,
      );
      trustGain = 1;
      _resolve(SailBattleOutcome.pirateRetreat,
          '$who선이 물러났어요. 화물을 지켰고 정부에 현상금 $bounty두캇을 청구할 수 있어요. 선원은 모두 안전해요.',
          delay: 0.5);
      return;
    }
    if (aliveAllies.isEmpty) {
      final rate = _defeatLossRate();
      _resolve(SailBattleOutcome.defeated,
          '아군 사기가 떨어져 뒤로 물러났어요. 화물 일부(${(rate * 100).round()}%)를 빼앗겼어요. 선원은 모두 안전해요.',
          lossRate: rate, delay: 1.0);
      return;
    }
    if (signalSent && governmentEtaActions > 0) {
      governmentEtaActions--;
      if (governmentEtaActions <= 0) {
        bounty = sailBountyFor(
          cargoValue: cargoValue,
          tier: tier,
          priorWins: priorWins,
          seasonBountySoFar: seasonBountySoFar,
          governmentArrived: true,
        );
        trustGain = 1;
        _resolve(SailBattleOutcome.governmentArrived,
            '순찰선이 도착해 $who선이 물러났어요. 현상금 일부 $bounty두캇을 청구할 수 있어요. 선원은 모두 안전해요.',
            delay: 0.5);
        return;
      }
    }
    if (actionCount >= 48) {
      _resolve(SailBattleOutcome.pirateRetreat,
          '$who이 지쳐 물러났어요. 화물을 지켰어요. 선원은 모두 안전해요.',
          delay: 0.5);
    }
  }

  double _defeatLossRate() {
    var rate = tier.defeatLossRate + cargoRisk * 0.10;
    if (shieldItem) rate *= 0.5;
    // 마테오·토마스 S등급은 패배 손실을 먼저 막아요.
    for (final id in ['accountant', 'sailor']) {
      if (allies.any((u) => u.companionId == id && u.grade == SailBattleGrade.s && u.hired)) {
        rate -= 0.04;
      }
    }
    final cap = firstEncounter
        ? 0.05
        : switch (level) {
            <= 2 => 0.15,
            3 => 0.30,
            _ => 0.45,
          };
    return rate.clamp(0.0, cap).toDouble();
  }

  void _resolve(SailBattleOutcome outcome, String text,
      {double lossRate = 0, double delay = 0.5}) {
    this.outcome = outcome;
    phase = SailEncounterPhase.resolved;
    cargoLossRate = lossRate;
    delayDays = delay;
    // 아미나 S등급은 패배 지연을 줄여요.
    if (outcome == SailBattleOutcome.defeated &&
        allies.any((u) => u.companionId == 'navigator' && u.grade == SailBattleGrade.s && u.hired)) {
      delayDays = math.max(0.25, delayDays - 0.25);
    }
    fatigueGain = 4 + actionCount * 0.35;
    resultText = text;
    _log(text);
  }

  // ── 스킬 효과 ──

  SailBattleUnit? _enemyTarget(SailBattleUnit actor, String? targetId) {
    final alive = alivePirates;
    if (alive.isEmpty) return null;
    if (targetId != null) {
      final t = unitById(targetId);
      if (t != null && !t.isAlly && t.alive) return t;
    }
    alive.sort((a, b) => a.morale.compareTo(b.morale));
    return alive.first;
  }

  SailBattleUnit? _allyTarget(String? targetId) {
    final alive = aliveAllies;
    if (alive.isEmpty) return null;
    if (targetId != null) {
      final t = unitById(targetId);
      if (t != null && t.isAlly && t.alive) return t;
    }
    alive.sort((a, b) => a.moraleRatio.compareTo(b.moraleRatio));
    return alive.first;
  }

  /// 사기 감소 적용. 방어막이 먼저 흡수해요.
  double _damage(SailBattleUnit actor, SailBattleUnit target, double power) {
    // 4명 투입 기준 화력 배율(혼합등급 보고서 승률 구간에 맞춘 초기값).
    var amount = power *
        (actor.isAlly ? 1.7 : 2.8) *
        (actor.attack / 14) *
        actor.fatigueMul;
    if (actor.attackUpUntil >= actionCount) amount *= 1.2;
    if (actor.weakenUntil >= actionCount) amount *= 0.8;
    if (target.markedUntil >= actionCount) amount *= 1.25;
    final defense = target.defense + (target.defenseUpUntil >= actionCount ? 4 : 0);
    amount = math.max(2, amount - defense * 0.55);
    amount *= 0.9 + _rand() * 0.2;
    if (target.evadeUntil >= actionCount && _rand() < 0.22) {
      _log('${target.name}이(가) 바람결을 타고 ${actor.name}의 기세를 흘려보냈어요.');
      return 0;
    }
    var left = amount;
    if (target.shield > 0) {
      final absorbed = math.min(target.shield, left);
      target.shield -= absorbed;
      left -= absorbed;
    }
    target.morale = math.max(0, target.morale - left);
    if (!target.alive) {
      _log('${target.name}의 사기가 떨어져 뒤로 물러났어요. 선원은 모두 안전해요.');
    }
    return amount;
  }

  double _heal(SailBattleUnit actor, SailBattleUnit target, double power) {
    // 이네스 회복 상향(혼합등급 보고서): 회복 역할 가치를 키웠어요.
    final roleMul = actor.companionId == 'negotiator' ? 1.25 : 1.0;
    final amount = power * roleMul * (0.8 + actor.stat * 0.03) * actor.fatigueMul;
    final before = target.morale;
    target.morale = math.min(target.maxMorale, target.morale + amount);
    return target.morale - before;
  }

  void _useSkill(SailBattleUnit actor, SailBattleSkill skill, {String? targetId}) {
    final until = actionCount + 8; // 약 2라운드 지속
    switch (skill.id) {
      case 'ines_atk' || 'crew_atk':
        final t = _enemyTarget(actor, targetId);
        if (t != null) _log('${actor.name}의 ${skill.name}! ${t.name} 사기 -${_damage(actor, t, 15).round()}');
      case 'ines_c':
        final t = _allyTarget(targetId);
        if (t != null) _log('${actor.name}의 ${skill.name}! ${t.name} 사기 +${_heal(actor, t, 24).round()}');
      case 'ines_b':
        final t = _enemyTarget(actor, targetId);
        if (t != null) {
          t.weakenUntil = until;
          _log('${actor.name}의 ${skill.name}! ${t.name} 사기 -${_damage(actor, t, 17).round()}, 공격 약화');
        }
      case 'ines_a':
        for (final a in aliveAllies) {
          _heal(actor, a, 16);
        }
        for (final p in alivePirates) {
          _damage(actor, p, 7);
        }
        _log('${actor.name}의 ${skill.name}! 아군 전체 사기 회복, $who 전체 사기 저하');
      case 'ines_s':
        for (final a in aliveAllies) {
          _heal(actor, a, 22);
        }
        for (final p in alivePirates) {
          p.weakenUntil = until;
          _damage(actor, p, 8);
        }
        _log('${actor.name}의 ${skill.name}! 아군 전체 크게 회복, $who 공격 약화');
      case 'amina_atk':
        final t = _enemyTarget(actor, targetId);
        if (t != null) {
          t.slowUntil = until;
          _log('${actor.name}의 ${skill.name}! ${t.name} 사기 -${_damage(actor, t, 14).round()}, 행동 순서 지연');
        }
      case 'amina_c':
        for (final a in aliveAllies) {
          a.speedUpUntil = until;
          a.fatigue = math.max(0, a.fatigue - 2);
        }
        _log('${actor.name}의 ${skill.name}! 아군 전체 속도 상승, 피로도 소량 회복');
      case 'amina_b':
        for (final a in aliveAllies) {
          a.evadeUntil = until;
        }
        cargoRisk = math.max(0, cargoRisk - 0.15);
        _log('${actor.name}의 ${skill.name}! 아군 전체 회피 상승');
      case 'amina_a':
        for (final a in aliveAllies) {
          a.speedUpUntil = until;
          a.evadeUntil = until;
        }
        for (final p in alivePirates) {
          p.slowUntil = -1;
        }
        _log('${actor.name}의 ${skill.name}! 아군 속도·회피 버프, 추격 무효화');
      case 'amina_s':
        for (final a in aliveAllies) {
          a.speedUpUntil = until + 4;
          a.evadeUntil = until;
          a.fatigue = math.max(0, a.fatigue - 6);
          _heal(actor, a, 8);
        }
        _log('${actor.name}의 ${skill.name}! 행동 순서를 앞당기고 피로도를 회복했어요');
      case 'violet_atk':
        final t = _enemyTarget(actor, targetId);
        if (t != null) {
          t.markedUntil = until;
          _log('${actor.name}의 ${skill.name}! ${t.name} 사기 -${_damage(actor, t, 13).round()}, 약점 표시');
        }
      case 'violet_c':
        final t = _allyTarget(targetId);
        if (t != null) {
          t.attackUpUntil = until;
          t.evadeUntil = until;
          _log('${actor.name}의 ${skill.name}! ${t.name} 사기 +${_heal(actor, t, 16).round()}, 명중·회피 버프');
        }
      case 'violet_b':
        for (final a in aliveAllies) {
          a.speedUpUntil = until;
        }
        _log('${actor.name}의 ${skill.name}! $who의 다음 행동을 읽고 아군 순서를 앞당겼어요');
      case 'violet_a':
        for (final p in alivePirates) {
          p.markedUntil = until;
        }
        for (final a in aliveAllies) {
          a.attackUpUntil = until;
        }
        _log('${actor.name}의 ${skill.name}! $who 전체 약점 표시, 아군 명중 버프');
      case 'violet_s':
        final t = alivePirates.where((p) => p.isCaptain).firstOrNull ?? _enemyTarget(actor, targetId);
        if (t != null) {
          t.markedUntil = until + 8;
          _log('${actor.name}의 ${skill.name}! ${t.name} 사기 -${_damage(actor, t, 18).round()}, 약점 확정 표시');
        }
        for (final a in aliveAllies) {
          a.attackUpUntil = until;
        }
      case 'mateo_atk' || 'thomas_atk':
        final t = _enemyTarget(actor, targetId);
        actor.defenseUpUntil = until;
        if (t != null) _log('${actor.name}의 ${skill.name}! ${t.name} 사기 -${_damage(actor, t, 15).round()}, 자기 방어 상승');
      case 'mateo_c':
        for (final a in aliveAllies) {
          a.defenseUpUntil = until;
        }
        cargoRisk = math.max(0, cargoRisk - 0.25);
        _log('${actor.name}의 ${skill.name}! 아군 전체 방어 상승, 화물 위험 감소');
      case 'mateo_b':
        final t = _enemyTarget(actor, targetId);
        if (t != null) {
          final bonus = t.markedUntil >= actionCount ? 8.0 : 0.0;
          _log('${actor.name}의 ${skill.name}! ${t.name} 사기 -${_damage(actor, t, 21 + bonus).round()}');
        }
      case 'mateo_a':
        for (final a in aliveAllies) {
          a.shield += 14 * actor.fatigueMul;
        }
        cargoRisk = math.max(0, cargoRisk - 0.4);
        _log('${actor.name}의 ${skill.name}! 아군 전체 방어막, 화물 위험 크게 감소');
      case 'mateo_s':
        for (final a in aliveAllies) {
          a.shield += 18 * actor.fatigueMul;
          _heal(actor, a, 8);
        }
        cargoRisk = 0;
        _log('${actor.name}의 ${skill.name}! 고가 화물을 먼저 지키는 방어막을 만들었어요');
      case 'thomas_c':
        for (final a in aliveAllies.where((u) => u.frontRow)) {
          a.defenseUpUntil = until;
        }
        cargoRisk = math.max(0, cargoRisk - 0.25);
        _log('${actor.name}의 ${skill.name}! 전열 방어 상승, 화물 고정');
      case 'thomas_b':
        for (final a in aliveAllies) {
          a.fatigue = math.max(0, a.fatigue - 4);
          a.slowUntil = -1;
          _heal(actor, a, 6);
        }
        _log('${actor.name}의 ${skill.name}! 피로도를 조금 회복하고 속도 저하를 지웠어요');
      case 'thomas_a':
        for (final a in aliveAllies) {
          a.shield += 13 * actor.fatigueMul;
        }
        for (final p in alivePirates) {
          p.slowUntil = until;
        }
        _log('${actor.name}의 ${skill.name}! 아군 방어막, $who 전체 행동 지연');
      case 'thomas_s':
        for (final a in aliveAllies) {
          a.shield += 18 * actor.fatigueMul;
          a.defenseUpUntil = until;
        }
        _log('${actor.name}의 ${skill.name}! 배 전체가 흔들리지 않게 지켰어요');
      case 'rashid_atk':
        final t = _enemyTarget(actor, targetId);
        if (t != null) _log('${actor.name}의 ${skill.name}! ${t.name} 사기 -${_damage(actor, t, 19).round()}');
      case 'rashid_c':
        actor.taunt = true;
        for (final a in aliveAllies.where((u) => u.frontRow)) {
          a.defenseUpUntil = until;
        }
        _log('${actor.name}의 ${skill.name}! 전열 방어 상승, $who 공격을 자기에게 유도해요');
      case 'rashid_b':
        // 광역은 쿨타임 5행동으로 조정했어요(혼합등급 보고서).
        for (final p in alivePirates) {
          p.slowUntil = until;
          _damage(actor, p, 11);
        }
        _log('${actor.name}의 ${skill.name}! $who 전체 사기 저하와 속도 지연');
      case 'rashid_a':
        final t = alivePirates.where((p) => p.isCaptain).firstOrNull ?? _enemyTarget(actor, targetId);
        if (t != null) _log('${actor.name}의 ${skill.name}! ${t.name} 사기 -${_damage(actor, t, 30).round()}');
      case 'rashid_s':
        for (final a in aliveAllies) {
          a.defenseUpUntil = until;
          a.shield += 8 * actor.fatigueMul;
        }
        for (final p in alivePirates) {
          _damage(actor, p, 12);
        }
        if (signalSent && governmentEtaActions > 2) governmentEtaActions -= 2;
        _log('${actor.name}의 ${skill.name}! 아군 방어 버프, $who 전체 사기 저하');
      case 'crew_c':
        actor.defenseUpUntil = until;
        for (final a in aliveAllies.where((u) => u.frontRow)) {
          _heal(actor, a, 5);
        }
        _log('${actor.name}의 ${skill.name}! 갑판을 지키며 전열 사기를 올렸어요');
      default:
        final t = _enemyTarget(actor, targetId);
        if (t != null) _damage(actor, t, 12);
    }
  }

  void _pirateAct(SailBattleUnit actor) {
    final alliesAlive = aliveAllies;
    if (alliesAlive.isEmpty) return;
    final roll = _rand();
    // 보통 이상은 사기 흔들기·화물 노리기·추격을 섞어요.
    if (tier != SailPirateTier.weak && roll < 0.16) {
      for (final a in alliesAlive) {
        _damage(actor, a, actor.isCaptain ? 8 : 6);
      }
      _log('${actor.name}의 사기 흔들기! 아군 전체 사기가 조금 떨어졌어요. 선원은 모두 안전해요.');
      return;
    }
    if (tier != SailPirateTier.weak && roll < 0.30) {
      cargoRisk = math.min(1, cargoRisk + 0.3);
      _log('${actor.name}이(가) 화물을 노려요. 화물 손실 위험이 올랐어요. 마테오·토마스 방어로 대응해요.');
      return;
    }
    if (tier != SailPirateTier.weak && roll < 0.40) {
      final t = alliesAlive.first;
      t.slowUntil = actionCount + 8;
      _log('${actor.name}의 추격! ${t.name}의 행동 순서가 늦어져요.');
      return;
    }
    // 대상 선택: 라시드 유도 우선, 전열 70%·후열 30%(후열 비중 상향).
    SailBattleUnit target;
    final taunting = alliesAlive.where((u) => u.taunt).firstOrNull;
    if (taunting != null && _rand() < 0.65) {
      target = taunting;
    } else {
      final front = [for (final u in alliesAlive) if (u.frontRow) u];
      final back = [for (final u in alliesAlive) if (!u.frontRow) u];
      final pool = (back.isNotEmpty && (front.isEmpty || _rand() < 0.30)) ? back : front;
      final pick = pool.isEmpty ? alliesAlive : pool;
      target = pick[(_rand() * pick.length).floor().clamp(0, pick.length - 1)];
    }
    final power = actor.isCaptain ? 17.0 : 13.0;
    _log('${actor.name}의 위협! ${target.name} 사기 -${_damage(actor, target, power).round()}. 선원은 모두 안전해요.');
  }

  // ── 자동전투 ──

  /// 자동전투가 고를 스킬. 등급 스킬이 기본공격보다 약한 역전
  /// 구간에서는 기본공격을 골라 등급 상승이 손해가 되지 않게 해요.
  SailBattleSkill autoSkillFor(SailBattleUnit actor, SailAutoBattleMode mode) {
    final buttons = actor.skillButtons;
    final usable = [for (final s in buttons) if (actor.canUse(s)) s];
    if (usable.isEmpty) return buttons.first;
    final lowestAllyRatio =
        aliveAllies.fold(1.0, (m, u) => math.min(m, u.moraleRatio));
    final healThreshold = mode == SailAutoBattleMode.safe ? 0.72 : 0.55;
    SailBattleSkill? byTier(SailSkillTier t) =>
        usable.where((s) => s.tier == t).firstOrNull;

    // 회복이 급하면 공격 등급 스킬보다 기본 회복을 먼저 써요.
    final basicEarly = byTier(SailSkillTier.basicSkill);
    if (basicEarly != null &&
        (basicEarly.id == 'ines_c' || basicEarly.id == 'violet_c') &&
        lowestAllyRatio < healThreshold &&
        usable.last.id != 'ines_a' &&
        usable.last.id != 'ines_s') {
      return basicEarly;
    }
    // 회복·방어 가치가 큰 상황이면 등급 스킬을 먼저 써요.
    final top = usable.last;
    if (top.tier.index >= SailSkillTier.gradeB.index) {
      final isHealTop = top.id == 'ines_a' || top.id == 'ines_s' || top.id == 'amina_s';
      final isShieldTop = top.id == 'mateo_a' || top.id == 'mateo_s' ||
          top.id == 'thomas_a' || top.id == 'thomas_s' || top.id == 'rashid_s';
      if (isHealTop && lowestAllyRatio < healThreshold) return top;
      if (isShieldTop && (cargoRisk > 0.35 || lowestAllyRatio < 0.5)) return top;
      if (top.id == 'rashid_b' && alivePirates.length >= 2) return top;
      if (top.id == 'violet_a' && alivePirates.length >= 2) return top;
      if (top.id == 'mateo_b' || top.id == 'rashid_a' || top.id == 'ines_b' || top.id == 'violet_s') {
        return top; // 단일 대상 등급 스킬은 기본공격 이상으로 설계했어요.
      }
      if (mode == SailAutoBattleMode.aggressive &&
          (top.id == 'amina_a' || top.id == 'violet_b')) {
        return top;
      }
    }
    final basic = byTier(SailSkillTier.basicSkill);
    if (basic != null) {
      final isHeal = basic.id == 'ines_c' || basic.id == 'violet_c';
      final isDefense = basic.id == 'mateo_c' || basic.id == 'thomas_c' ||
          basic.id == 'rashid_c' || basic.id == 'crew_c';
      if (isHeal && lowestAllyRatio < healThreshold) return basic;
      if (isDefense && (cargoRisk > 0.3 || lowestAllyRatio < 0.6)) return basic;
      if (basic.id == 'amina_c' && round <= 1) return basic;
    }
    return buttons.first; // 기본공격
  }

  /// 자동전투 한 행동(아군 차례일 때만). 끝나면 true예요.
  bool autoStep(SailAutoBattleMode mode) {
    if (resolved) return true;
    if (phase == SailEncounterPhase.detected) {
      applyChoice(autoChoice(mode));
      return resolved;
    }
    final actor = currentUnit;
    if (actor == null) {
      _advancePirates();
      return resolved;
    }
    if (!actor.isAlly) {
      _advancePirates();
      return resolved;
    }
    // 안전 태도는 사기가 많이 떨어지면 양도를 먼저 봐요.
    if (mode == SailAutoBattleMode.safe &&
        aliveAllies.fold(1.0, (m, u) => math.min(m, u.moraleRatio)) < 0.3 &&
        tier != SailPirateTier.weak) {
      surrenderDuringBattle();
      return true;
    }
    final skill = autoSkillFor(actor, mode);
    applyAllySkill(skill.id);
    return resolved;
  }

  /// 자동전투 태도별 탐지 선택.
  SailEncounterChoice autoChoice(SailAutoBattleMode mode) {
    switch (mode) {
      case SailAutoBattleMode.manual:
      case SailAutoBattleMode.balanced:
        // 약한·보통 해적은 싸우는 쪽이 유리하고, 악명은 협상을 봐요.
        if (tier == SailPirateTier.notorious) return SailEncounterChoice.negotiateMoney;
        if (tier == SailPirateTier.strong && fleeChance < 0.4) {
          return SailEncounterChoice.negotiateMoney;
        }
        return SailEncounterChoice.fight;
      case SailAutoBattleMode.safe:
        if (tier == SailPirateTier.weak) {
          return fleeChance >= 0.65 ? SailEncounterChoice.flee : SailEncounterChoice.fight;
        }
        if (isBigPirate) return SailEncounterChoice.negotiateMoney;
        return SailEncounterChoice.surrenderCargo;
      case SailAutoBattleMode.aggressive:
        return SailEncounterChoice.fight;
      case SailAutoBattleMode.negotiateFirst:
        if (isBigPirate) return SailEncounterChoice.negotiateMoney;
        if (tier == SailPirateTier.normal) return SailEncounterChoice.surrenderCargo;
        return SailEncounterChoice.fight;
    }
  }

  /// 자동전투로 끝까지 진행해요(오프라인 해결·봇용).
  void runAuto(SailAutoBattleMode mode) {
    var guard = 0;
    while (!resolved && guard++ < 200) {
      autoStep(mode == SailAutoBattleMode.manual ? SailAutoBattleMode.balanced : mode);
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'vid': voyageId,
        'tier': tier.name,
        'gid': groupId,
        'pname': pirateName,
        'lv': level,
        'rk': routeKind.name,
        'cv': cargoValue,
        'cc': cargoCrates,
        'dat': detectedAtMs,
        'dday': detectedDayOffset,
        'dprog': detectedProgress,
        'seed': seed,
        'first': firstEncounter,
        'shield': shieldItem,
        'wins': priorWins,
        'sbounty': seasonBountySoFar,
        'allies': [for (final u in allies) u.toJson()],
        'pirates': [for (final u in pirates) u.toJson()],
        'phase': phase.name,
        if (outcome != null) 'outcome': outcome!.name,
        'activated': activated,
        'flee': fleeChance,
        'offer': negotiateOffer,
        'nchance': negotiateChance,
        'bprev': bountyPreview,
        'eta': governmentEtaActions,
        'signal': signalSent,
        'nfail': negotiationFailed,
        'crisk': cargoRisk,
        'round': round,
        'actions': actionCount,
        'rng': rngCounter,
        'queue': turnQueue,
        'log': log,
        'lossRate': cargoLossRate,
        'paid': moneyPaid,
        'bounty': bounty,
        'delay': delayDays,
        'fatGain': fatigueGain,
        'trust': trustGain,
        'result': resultText,
        'applied': applied,
        'pauseMs': appliedPauseMs,
      };

  factory SailPirateEncounter.fromJson(Map<String, dynamic> j) {
    T byName<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.firstWhere((v) => v.name == name, orElse: () => fallback);
    final e = SailPirateEncounter(
      id: j['id'] as String,
      voyageId: j['vid'] as String,
      tier: byName(SailPirateTier.values, j['tier'], SailPirateTier.weak),
      groupId: j['gid'] as String? ?? '',
      pirateName: j['pname'] as String? ?? '해적단',
      level: (j['lv'] as num?)?.toInt() ?? 2,
      routeKind: byName(SailRouteKind.values, j['rk'], SailRouteKind.sea),
      cargoValue: (j['cv'] as num?)?.toInt() ?? 0,
      cargoCrates: (j['cc'] as num?)?.toInt() ?? 0,
      detectedAtMs: (j['dat'] as num?)?.toInt() ?? 0,
      detectedDayOffset: (j['dday'] as num?)?.toDouble() ?? 0,
      detectedProgress: (j['dprog'] as num?)?.toDouble() ?? 0,
      seed: (j['seed'] as num?)?.toInt() ?? 0,
      allies: [
        for (final u in ((j['allies'] as List?) ?? const []))
          SailBattleUnit.fromJson(Map<String, dynamic>.from(u as Map)),
      ],
      pirates: [
        for (final u in ((j['pirates'] as List?) ?? const []))
          SailBattleUnit.fromJson(Map<String, dynamic>.from(u as Map)),
      ],
      fleeChance: (j['flee'] as num?)?.toDouble() ?? 0.5,
      negotiateOffer: (j['offer'] as num?)?.toInt() ?? 0,
      negotiateChance: (j['nchance'] as num?)?.toDouble() ?? 0.5,
      bountyPreview: (j['bprev'] as num?)?.toInt() ?? 0,
      governmentEtaActions: (j['eta'] as num?)?.toInt() ?? 8,
      firstEncounter: j['first'] == true,
      shieldItem: j['shield'] == true,
      priorWins: (j['wins'] as num?)?.toInt() ?? 0,
      seasonBountySoFar: (j['sbounty'] as num?)?.toInt() ?? 0,
    );
    e.phase = byName(SailEncounterPhase.values, j['phase'], SailEncounterPhase.detected);
    e.outcome = j['outcome'] == null
        ? null
        : byName(SailBattleOutcome.values, j['outcome'], SailBattleOutcome.escaped);
    e.activated = j['activated'] == true;
    e.signalSent = j['signal'] == true;
    e.negotiationFailed = j['nfail'] == true;
    e.cargoRisk = ((j['crisk'] as num?)?.toDouble() ?? 0).clamp(0, 1).toDouble();
    e.round = (j['round'] as num?)?.toInt() ?? 0;
    e.actionCount = (j['actions'] as num?)?.toInt() ?? 0;
    e.rngCounter = (j['rng'] as num?)?.toInt() ?? 0;
    e.turnQueue = [for (final q in ((j['queue'] as List?) ?? const [])) q as String];
    e.log.addAll(((j['log'] as List?) ?? const []).whereType<String>());
    e.cargoLossRate = (j['lossRate'] as num?)?.toDouble() ?? 0;
    e.moneyPaid = (j['paid'] as num?)?.toInt() ?? 0;
    e.bounty = (j['bounty'] as num?)?.toInt() ?? 0;
    e.delayDays = (j['delay'] as num?)?.toDouble() ?? 0;
    e.fatigueGain = (j['fatGain'] as num?)?.toDouble() ?? 0;
    e.trustGain = (j['trust'] as num?)?.toInt() ?? 0;
    e.resultText = j['result'] as String? ?? '';
    e.applied = j['applied'] == true;
    e.appliedPauseMs = (j['pauseMs'] as num?)?.toInt() ?? 0;
    return e;
  }
}

SailBattleUnit _allyUnit(SailBattlePartyMember m, int index) {
  final hired = m.hired;
  final stat = hired ? m.stat : 0;
  final front = kSailBattleFrontIds.contains(m.companionId) || !hired;
  // 역할별 기본 스탯 + 학습 능력치 반영. 등급 자체의 수치 상승은
  // 작게 두고, 가치는 스킬 개방과 선택지에서 나오게 해요.
  final (atk, def, spd) = switch (m.companionId) {
    'guard' => (16.0, 7.0, 10.0),
    'sailor' => (13.0, 9.0, 8.0),
    'accountant' => (13.0, 8.0, 9.0),
    'navigator' => (12.0, 5.0, 14.0),
    'secretary' => (12.0, 5.0, 13.0),
    'negotiator' => (12.0, 6.0, 11.0),
    _ => (11.0, 6.0, 9.0),
  };
  final morale = hired ? 92.0 + stat * 1.6 : 84.0;
  return SailBattleUnit(
    id: 'ally-${m.companionId}-$index',
    name: hired ? sailCompanionName(m.companionId) : '일반 선원',
    isAlly: true,
    companionId: hired ? m.companionId : 'crew',
    grade: m.grade,
    hired: hired,
    frontRow: front,
    maxMorale: morale,
    morale: morale,
    attack: atk + stat * 0.35,
    defense: def + stat * 0.18,
    speed: spd + m.grade.index * 0.4 - m.fatigue * 0.02,
    fatigue: m.fatigue,
    stat: stat,
  );
}

({double flee, int offer, double negotiate}) _oddsFor(
  List<SailBattlePartyMember> party,
  SailPirateTier tier,
  int cargoValue,
) {
  SailBattlePartyMember? find(String id) =>
      party.where((p) => p.companionId == id && p.hired).firstOrNull;
  final amina = find('navigator');
  final ines = find('negotiator');
  final violet = find('secretary');
  var flee = tier.fleeBase;
  if (amina != null) {
    flee += 0.04 + amina.stat * 0.008 + amina.grade.index * 0.03;
    flee += sailFatigueSuccessAdjustment(amina.fatigue);
    if (amina.grade == SailBattleGrade.s) flee += 0.08;
  }
  // 큰 해적 돈 협상: 양도 15%보다 싸게, 전투 패배 손실보다 비싸게.
  var offerRate = tier == SailPirateTier.notorious ? 0.10 : 0.09;
  if (ines != null) {
    offerRate -= ines.grade.index * 0.008;
    if (ines.grade == SailBattleGrade.s) offerRate -= 0.01;
  }
  final offer = cargoValue <= 0 ? 0 : math.max(1, (cargoValue * offerRate).round());
  var negotiate = tier == SailPirateTier.notorious ? 0.55 : 0.60;
  if (ines != null) {
    negotiate += ines.stat * 0.01 + ines.grade.index * 0.03;
    negotiate += sailFatigueSuccessAdjustment(ines.fatigue);
  }
  if (violet != null) negotiate += violet.grade.index * 0.02;
  return (
    flee: flee.clamp(0.05, 0.92).toDouble(),
    offer: offer,
    negotiate: negotiate.clamp(0.1, 0.9).toDouble(),
  );
}

/// 레벨·항로 위험으로 해적 강함을 정해요. Lv2 약한 해적부터,
/// Lv3 보통, Lv4 강한 해적과 악명 해적단이에요.
SailPirateTier sailPirateTierFor({
  required int level,
  required double routeRisk,
  required double patrolMul,
  required double roll,
}) {
  if (level <= 2) return SailPirateTier.weak;
  if (level == 3) return roll < 0.2 ? SailPirateTier.weak : SailPirateTier.normal;
  final notoriousChance = (0.16 + routeRisk * 0.5 + (patrolMul - 1) * 0.08).clamp(0.08, 0.42).toDouble();
  if (roll < notoriousChance) return SailPirateTier.notorious;
  if (roll < notoriousChance + 0.55) return SailPirateTier.strong;
  return SailPirateTier.normal;
}

const List<String> _notoriousNames = ['붉은 돛 해적단', '검은 갈매기 해적단', '폭풍 해적단', '황금 해골 해적단'];
const List<String> _notoriousBanditNames = ['붉은 모래 산적단', '검은 바람 산적단', '황금 고개 산적단'];

/// 조우 생성. 해적 스탯은 4명 투입 기준(혼합등급 보고서의 사기
/// 65%·공격 68% 조정 방향)으로 잡았어요. 현상금이 클수록 강해요.
SailPirateEncounter sailCreateEncounter({
  required String voyageId,
  required int level,
  required SailRouteKind routeKind,
  required double routeRisk,
  required double patrolMul,
  required int cargoValue,
  required int cargoCrates,
  required int detectedAtMs,
  required double detectedDayOffset,
  required double detectedProgress,
  required int seed,
  required List<SailBattlePartyMember> party,
  required int guards,
  required int shipDefense,
  bool shieldItem = false,
  bool firstEncounter = false,
  Map<String, int> winsByGroup = const {},
  int seasonBountySoFar = 0,
  String regionKey = '',
}) {
  final roll = sailRand(seed, [sailHash(voyageId), 4402]);
  final tier = sailPirateTierFor(
      level: level, routeRisk: routeRisk, patrolMul: patrolMul, roll: roll);
  final bandit = routeKind == SailRouteKind.land;
  final nameRoll = sailRand(seed, [sailHash(voyageId), 4403]);
  final pirateName = switch (tier) {
    SailPirateTier.weak => bandit ? '작은 산적 무리' : '작은 해적선',
    SailPirateTier.normal => bandit ? '산적단' : '해적단',
    SailPirateTier.strong => bandit ? '강한 산적단' : '강한 해적단',
    SailPirateTier.notorious => bandit
        ? _notoriousBanditNames[(nameRoll * _notoriousBanditNames.length).floor().clamp(0, _notoriousBanditNames.length - 1)]
        : _notoriousNames[(nameRoll * _notoriousNames.length).floor().clamp(0, _notoriousNames.length - 1)],
  };
  final groupId = '${bandit ? 'bandit' : 'pirate'}-$regionKey-${tier.name}';
  final priorWins = winsByGroup[groupId] ?? 0;
  // 해적 수: Lv2 약한 해적 2명, Lv3 보통 3명, Lv4 강한 3~4명,
  // 악명 해적단장 1명 + 부하 3명.
  final count = switch (tier) {
    SailPirateTier.weak => 2,
    SailPirateTier.normal => 3,
    SailPirateTier.strong => roll < 0.5 ? 3 : 4,
    SailPirateTier.notorious => 4,
  };
  final (morale, atk, def, spd) = switch (tier) {
    SailPirateTier.weak => (46.0, 10.0, 2.0, 8.0),
    SailPirateTier.normal => (56.0, 12.0, 4.0, 10.0),
    SailPirateTier.strong => (80.0, 15.0, 6.0, 12.0),
    SailPirateTier.notorious => (74.0, 15.0, 6.0, 12.0),
  };
  // 호위병·선체 방어는 해적 기세를 조금 낮춰요(기존 방어 판정 대체).
  final guardCut = (guards * 0.03 + shipDefense * 0.02).clamp(0, 0.18).toDouble();
  final pirates = <SailBattleUnit>[
    for (var i = 0; i < count; i++)
      SailBattleUnit(
        id: 'pirate-$i',
        name: tier == SailPirateTier.notorious && i == 0
            ? '$pirateName 단장'
            : '$pirateName ${bandit ? '산적' : '해적'} ${i + 1}',
        isAlly: false,
        frontRow: i == 0,
        isCaptain: tier == SailPirateTier.notorious && i == 0,
        maxMorale: (tier == SailPirateTier.notorious && i == 0 ? 116.0 : morale) * (1 - guardCut),
        morale: (tier == SailPirateTier.notorious && i == 0 ? 116.0 : morale) * (1 - guardCut),
        attack: (tier == SailPirateTier.notorious && i == 0 ? 17.0 : atk) * (1 - guardCut),
        defense: tier == SailPirateTier.notorious && i == 0 ? 8 : def,
        speed: tier == SailPirateTier.notorious && i == 0 ? 13 : spd,
      ),
  ];
  // 정부군 도착까지 행동 수: 순찰이 강하면(출몰 배율 낮으면) 빨라요.
  final eta = (20 * patrolMul).round().clamp(10, 32).toInt();
  final odds = _oddsFor(party, tier, cargoValue);
  final e = SailPirateEncounter(
    id: 'enc-$voyageId',
    voyageId: voyageId,
    tier: tier,
    groupId: groupId,
    pirateName: pirateName,
    level: level,
    routeKind: routeKind,
    cargoValue: cargoValue,
    cargoCrates: cargoCrates,
    detectedAtMs: detectedAtMs,
    detectedDayOffset: detectedDayOffset,
    detectedProgress: detectedProgress,
    seed: seed ^ sailHash(voyageId),
    allies: [for (var i = 0; i < party.length; i++) _allyUnit(party[i], i)],
    pirates: pirates,
    fleeChance: odds.flee,
    negotiateOffer: odds.offer,
    negotiateChance: odds.negotiate,
    bountyPreview: sailBountyFor(
      cargoValue: cargoValue,
      tier: tier,
      priorWins: priorWins,
      seasonBountySoFar: seasonBountySoFar,
    ),
    governmentEtaActions: eta,
    firstEncounter: firstEncounter,
    shieldItem: shieldItem,
    priorWins: priorWins,
    seasonBountySoFar: seasonBountySoFar,
  );
  e._log('${bandit ? '산적' : '해적'}선을 탐지했어요. $pirateName · 강함 ${tier.label} · 현상금 ${e.bountyPreview}두캇. 선원은 모두 안전해요.');
  return e;
}
