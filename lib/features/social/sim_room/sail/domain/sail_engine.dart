/// 「대항해 모페 거상」 엔진: 모든 규칙과 상태 변화가 여기 있어요(순수 Dart).
///
/// 시각(nowMs)은 늘 바깥에서 넣어 줘요. 화면은 `SailEngine.virtualNow`로
/// 지금 시각을 구해 넣고, 돌려받은 결과·이벤트로 애니메이션을 틀면 돼요.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'sail_core.dart';
import 'sail_corp.dart';
import 'sail_models.dart';
import 'sail_pricing.dart';
import 'sail_types.dart';
import 'sail_voyage_sim.dart';
import 'sail_world.dart';
import 'sail_town.dart';
import 'sail_lodging.dart';
import 'sail_companion_stats.dart';
import 'sail_contribution.dart';
import 'sail_fatigue.dart';
import 'sail_level_rules.dart';
import 'sail_voyage_progress.dart';
import 'sail_wind.dart';
import 'sail_finance.dart';
import 'sail_government.dart';
import 'sail_level_record.dart';
import 'sail_pirate_battle.dart';
import 'sail_role_content.dart';

export 'sail_contribution.dart';
export 'sail_level_rules.dart';
export 'sail_wind.dart';
export 'sail_finance.dart';
export 'sail_government.dart';
export 'sail_level_record.dart';
export 'sail_pirate_battle.dart';
export 'sail_role_content.dart';

// ───────────────────────── 결과 타입 ─────────────────────────

class SailQuote {
  const SailQuote({
    required this.goodId,
    required this.buy,
    required this.sell,
    required this.role,
    required this.parts,
    required this.seasonHint,
    required this.known,
    this.infoAgeDays,
    this.infoQuality = 0,
    this.sellLow,
    this.sellHigh,
    this.infoNote = '',
  });

  final String goodId;

  /// 1상자 사는 값/파는 값. 모르면 null.
  final int? buy;
  final int? sell;
  final SailGoodRole role;
  final SailPriceParts? parts;
  final String seasonHint;

  /// 상관이 있어 실시간으로 아는지.
  final bool known;

  /// 소문 정보라면 며칠 전 정보인지.
  /// Lv1에서는 소문 신선도 변수가 잠겨 있어 null(중립)이에요.
  final double? infoAgeDays;

  /// 바이올렛 정보 품질(0~1). 국어·영어 읽기·정보 해석으로 소문을 읽어요.
  final double infoQuality;

  /// 바이올렛 B등급부터 보여 주는 예상 판매가 범위.
  final int? sellLow;
  final int? sellHigh;

  /// 정보 신선도·품질 한 줄.
  final String infoNote;
}

class SailTradeResult {
  const SailTradeResult({
    required this.ok,
    required this.message,
    this.total = 0,
    this.qty = 0,
    this.discountPct = 0,
    this.realizedProfit,
    this.trustGain = 0,
    this.rivalsHurt = const [],
    this.contributions = const [],
  });

  final bool ok;
  final String message;
  final int total;
  final int qty;
  final int discountPct;

  /// 팔 때: 판매액 − 원가.
  final int? realizedProfit;
  final num trustGain;

  /// 신뢰도가 1 떨어진 경쟁 항구 이름.
  final List<String> rivalsHurt;

  /// 동료 기여(이네스 매입 절약, 마테오 판매 보너스, 바이올렛 정보 품질).
  final List<SailContribution> contributions;
}

class SailForecastCell {
  const SailForecastCell(this.region, this.dayOffset, this.weather);
  final SailRegion region;
  final int dayOffset;
  final SailWeather weather;
}

class SailRouteOption {
  const SailRouteOption({
    required this.route,
    required this.baseDays,
    required this.plannedDays,
    required this.raidChance,
    required this.defendChance,
    required this.lossRate,
    required this.customsChance,
    required this.forecast,
    required this.accuracy,
    required this.usable,
    required this.reason,
    this.conflictNote = '',
    this.detour = false,
    this.windLabel = '',
    this.windNote = '',
    this.forecastReliability = 0,
    this.weatherOn = true,
    this.governmentNote = '',
    this.patrolStrength = 1.0,
    this.pirateActivityMul = 1.0,
  });

  final SailRoute route;
  final double baseDays;
  final int plannedDays;
  final double raidChance;
  final double defendChance;
  final double lossRate;
  final double customsChance;
  final List<SailForecastCell> forecast;
  final double accuracy;
  final bool usable;
  final String reason;

  /// 분쟁 인근 항로 안내(없으면 빈 문자열).
  final String conflictNote;

  /// 중립·우회 운항으로 돌아가는 중인지.
  final bool detour;

  /// 바람 판정(Lv2부터). Lv1에서는 빈 문자열(중립)이에요.
  final String windLabel;
  final String windNote;

  /// 아미나 바람·예보 신뢰도(0~1).
  final double forecastReliability;

  /// 날씨 위험 변수가 열렸는지(위험 점수 계산용).
  final bool weatherOn;

  /// 정부 세율·민란·순찰 안내(Lv4부터, 없으면 빈 문자열).
  final String governmentNote;

  /// 이 항로의 정부 순찰 강도(1 = 평소).
  final double patrolStrength;

  /// 해적·산적 출몰 배율(1 = 평소). Patch 4B 조우 전투 전제예요.
  final double pirateActivityMul;

  /// 현실 시간으로 걸리는 시간(분, 날씨 제외).
  int get realMinutes => (baseDays * kSailMsPerGameDay / 60000).round();

  /// 한눈에 보는 위험 점수 = 습격 확률(호위병 반영) + 폭풍 노출 가산 + 검문 가산.
  double get riskScore =>
      raidChance +
      (weatherOn ? math.max(0.0, route.stormExposure - 1.0) * 0.1 : 0) +
      customsChance * 0.25;

  /// 위험 등급(낮음 < 10% ≤ 보통 < 20% ≤ 높음).
  SailRiskLevel get riskLevel => sailRiskLevelOf(riskScore);
}

enum SailRiskLevel { low, mid, high }

extension SailRiskLevelText on SailRiskLevel {
  String get label => switch (this) { SailRiskLevel.low => '낮음', SailRiskLevel.mid => '보통', SailRiskLevel.high => '높음' };
}

SailRiskLevel sailRiskLevelOf(double score) =>
    score < 0.10 ? SailRiskLevel.low : (score < 0.20 ? SailRiskLevel.mid : SailRiskLevel.high);

class SailEstimate {
  const SailEstimate({
    required this.ledger,
    required this.errors,
    required this.prepaid,
    required this.plannedDays,
    required this.baseDays,
    required this.revenueKnown,
    this.freeDeparturesRemaining = 0,
    this.contributions = const [],
    this.netLow,
    this.netHigh,
    this.windNote = '',
    this.tutorialMinutes,
    this.insurancePremium = 0,
    this.governmentNote = '',
  });
  final SailLedger ledger;
  final List<String> errors;
  final int prepaid;
  final int plannedDays;
  final double baseDays;
  final bool revenueKnown;
  final int freeDeparturesRemaining;

  /// 출항 때 동료 기여 스냅샷.
  final List<SailContribution> contributions;

  /// 정보 품질·가격 변동성을 반영한 예상 순이익 범위.
  final int? netLow;
  final int? netHigh;

  final String windNote;

  /// 첫 왕복 튜토리얼이면 현실 소요(분), 아니면 null.
  final int? tutorialMinutes;

  /// 가입했다면 출항 때 낼 보험료(화물 가치 5.5%).
  final int insurancePremium;

  /// 정부 세율·민란·순찰 안내(Lv4부터, 없으면 빈 문자열).
  final String governmentNote;

  bool get ok => errors.isEmpty;
}

class SailQuizChoice {
  const SailQuizChoice(this.value, this.correct, this.why);
  final int value;
  final bool correct;
  final String why;
}

class SailLaunchResult {
  const SailLaunchResult({this.voyage, this.error, this.quizCorrect});
  final SailVoyage? voyage;
  final String? error;
  final bool? quizCorrect;
  bool get ok => voyage != null;
}

class SailRevealed {
  const SailRevealed(this.voyage, this.event);
  final SailVoyage voyage;
  final SailVoyageEvent event;
}

class SailTickResult {
  const SailTickResult({
    required this.revealed,
    required this.settled,
    required this.seasonEnded,
    required this.clockRewound,
    this.conflictsStarted = const [],
    this.levelMessages = const [],
    this.governmentStarted = const [],
  });
  final List<SailRevealed> revealed;
  final List<SailSettlement> settled;
  final bool seasonEnded;
  final bool clockRewound;

  /// 이번 동기화 사이에 새로 터진 지역 분쟁.
  final List<SailConflict> conflictsStarted;

  /// 레벨 개방·피로도 회복 같은 안내(화면 토스트용).
  final List<String> levelMessages;

  /// 이번 동기화 사이에 새로 시작된 정부 사건(세율·민란·순찰).
  final List<SailGovernmentEvent> governmentStarted;

  bool get isEmpty => revealed.isEmpty && settled.isEmpty && !seasonEnded;
}

class SailReport {
  const SailReport({
    required this.totalAssets,
    required this.startAssets,
    required this.gold,
    required this.shipValue,
    required this.goodsValue,
    required this.profit,
    required this.trades,
    required this.voyages,
    required this.bestVoyage,
    required this.trust,
    required this.grade,
    required this.feedback,
    required this.quizRight,
    required this.quizTried,
    required this.lostCrates,
    required this.emergencyCount,
    required this.debt,
  });

  final int debt;
  final int totalAssets;
  final int startAssets;
  final int gold;
  final int shipValue;
  final int goodsValue;
  final int profit;
  final int trades;
  final int voyages;
  final SailSettlement? bestVoyage;
  final Map<String, int> trust;
  final String grade;
  final List<String> feedback;
  final int quizRight;
  final int quizTried;
  final int lostCrates;
  final int emergencyCount;
}

// ───────────────────────── 엔진 ─────────────────────────

const List<String> kSailShipNames = ['호롱호', '모페호', '반딧불호', '등불호', '별빛호', '샛별호'];

/// 시작 자산 = 시작 금화 + 소형 무역선 되팔 값.
final int kSailStartAssets = kSailStartGold + (sailShipType('sloop').price * kSailShipResale).round();

/// 등급 기준(순이익, 두캇). MANIFEST의 밸런스 시뮬레이션으로 정했어요.
/// 7일 시즌 등급 컷(P1 조정: 하루 1~2번 꾸준히 들어와도 A등급에 도전하고, 자주 들어오면 S에 닿아요).
const List<(String, int)> kSailGradeCut = [('S', 20000), ('A', 6000), ('B', 3000), ('C', 1000)];

// Patch 1B: 푹 쉰 선원 현금 보너스는 폐지했어요. 오래 쉬어도 돈을 받지
// 않고, 휴식은 피로도를 회복해 정상 성능으로 돌아오는 역할만 해요
// (sail_fatigue.dart). 옛 저장의 `rb`는 읽어 도착 때 제거만 해요.

String sailGradeOf(int profit) {
  for (final c in kSailGradeCut) {
    if (profit >= c.$2) return c.$1;
  }
  return 'D';
}

/// 부호 붙인 금액(+1,200 / −300).
String sailSigned(int v) => v > 0 ? '+${sailFmt(v)}' : sailFmt(v);

String sailFmt(int v) {
  final neg = v < 0;
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '${neg ? '-' : ''}$b';
}

/// 항해·무역 전문가가 본 목적지 하나(가장 안전한 항로 기준).
class SailVoyageAdviceOption {
  const SailVoyageAdviceOption({
    required this.dest,
    required this.option,
    required this.net,
    required this.riskAdjustedNet,
    required this.stormRegions,
    required this.ok,
  });
  final String dest;
  final SailRouteOption option;

  /// 예상 순이익(시세를 모르면 null).
  final int? net;

  /// 예상 습격 손실을 뺀 순이익.
  final int? riskAdjustedNet;
  final List<String> stormRegions;

  /// 지금 계획으로 바로 떠날 수 있는지.
  final bool ok;
}

class SailVoyageAdvice {
  const SailVoyageAdvice({required this.best, required this.options, required this.warnings});
  final SailVoyageAdviceOption? best;
  final List<SailVoyageAdviceOption> options;
  final List<String> warnings;
}

class SailEngine {
  SailEngine(this.state) {
    _migrateLegacyProgress();
  }

  SailState state;

  bool _seasonClosedAt(int nowMs) => state.ended || nowMs >= state.seasonEndMs;
  static const _seasonClosedResult =
      SailTradeResult(ok: false, message: '시즌이 끝났어요. 리포트를 확인해요.');

  /// Patch 2 이전 저장 마이그레이션. 이미 플레이하던 사용자에게서 쓰던
  /// 기능을 갑자기 빼앗지 않도록, 플레이 흔적이 있으면 Lv3까지 열어
  /// 프리미엄·대출·카라반·복수 선박·분쟁·브랜드·신뢰도를 유지해요.
  /// 레벨 수익 기준점은 지금 순자산으로 잡아 과거 수익을 추측하지 않아요.
  void _migrateLegacyProgress() {
    var progress = state.voyageProgress;
    if (progress.rulesVersion >= kSailLevelRulesVersion) return;
    // Patch 2~3 저장(rulesVersion 2~3)은 레벨을 그대로 두고 버전만 올려요.
    // Lv3 승격 보호는 Patch 2 이전 저장에만 적용해요.
    if (progress.rulesVersion >= 2) {
      state.voyageProgress =
          progress.copyWith(rulesVersion: kSailLevelRulesVersion);
      return;
    }
    final played = state.trades > 0 ||
        state.voyages.isNotEmpty ||
        state.hiredCompanions.isNotEmpty ||
        state.debt > 0 ||
        state.ships.length > 1 ||
        state.premiumDemandResidual.isNotEmpty ||
        state.saleHeat.isNotEmpty ||
        state.conflictChoices.isNotEmpty ||
        state.brand != kSailBrandStart ||
        state.haggleTries > 0;
    if (played && progress.level < 3) {
      progress = progress.copyWith(unlockedLevel: 3);
    }
    progress = progress
        .ensureBaseline(netAssets)
        .copyWith(rulesVersion: kSailLevelRulesVersion);
    state.voyageProgress = progress;
    if (state.fatigueClockMs <= 0) state.fatigueClockMs = state.lastSeenMs;
  }

  /// 현재 항해 레벨(1~4). 이미 열린 레벨은 손실로 다시 잠기지 않아요.
  int get level => state.voyageProgress.level;

  bool variableUnlocked(SailVariable variable) =>
      sailIsVariableUnlocked(level, variable);

  String lockedMessage(SailVariable variable) =>
      sailLockedVariableMessage(variable);

  /// 실제로 쓴 변수를 현재 레벨 기록에 남겨요(서버 기록 준비).
  void _markUsed(SailVariable variable) {
    if (!variableUnlocked(variable)) return;
    state.voyageProgress = state.voyageProgress.markVariableUsed(variable);
  }

  /// 이 계획의 보험료(가입 안 했거나 화물이 없으면 0).
  int insurancePremiumFor(SailPlan plan) => plan.insured
      ? sailInsurancePremium(_cargoCost(plan.origin, plan.cargo))
      : 0;

  /// 파산 정책 안내(레벨이 높을수록 강해요).
  String get bankruptcyPolicyText => switch (level) {
        1 || 2 => '빚 위기 때는 긴급 대출로 보호해요. 창고·선박은 건드리지 않아요.',
        3 => '빚 위기 때는 긴급 대출 → 창고 강제 매각 → 여분 선박 압류 순서로 갚아요.',
        _ => '빚 위기 때는 긴급 대출 → 창고 강제 매각 → 선박 압류 → 파산 재시작까지 갈 수 있어요. 동료·학습 기록·열린 레벨은 유지돼요.',
      };

  // ── Patch 5 역할 콘텐츠 기반 ──

  /// 역할 콘텐츠 입장 게이트. Lv4 로컬 클리어만으로는 열리지 않고,
  /// 서버 검증을 통과한 Lv4 기록이 있어야 해요.
  SailRoleGate get roleGate => sailRoleGate(
        level4Cleared: state.voyageProgress.level4Cleared,
        serverStatus: state.voyageProgress.serverStatus,
        hasVerifiedLv4Record: state.levelRecords.any((r) =>
            r.clearedLevel >= 4 &&
            r.status == SailLevelRecordStatus.verified),
      );

  /// 공개 매칭은 게이트가 열려 있어도 서버 안전 준비 전에는 닫혀 있어요.
  bool get rolePublicMatchingAllowed =>
      sailRolePublicMatchingAllowed(roleGate);

  String get roleContentText =>
      '역할 콘텐츠 · ${roleGate.label} · 공개 매칭은 안전 준비 전까지 닫혀 있어요';

  /// 거점 시작. 게이트가 열려 있고 시작 비용을 낼 수 있을 때만 돼요.
  SailTradeResult startRoleBase(SailRole role, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final gate = roleGate;
    if (!gate.isOpen) {
      return SailTradeResult(ok: false, message: gate.label);
    }
    if (state.roleBase.started) {
      return const SailTradeResult(ok: false, message: '이미 거점을 운영 중이에요.');
    }
    if (state.gold < kSailRoleBaseStartCost) {
      return SailTradeResult(
          ok: false,
          message:
              '거점 시작 비용 ${sailFmt(kSailRoleBaseStartCost)}두캇이 모자라요.');
    }
    state.gold -= kSailRoleBaseStartCost;
    state.roleBase = sailRoleBaseInitial(role);
    _feed(nowMs,
        '${role.label} 역할로 거점을 시작했어요. 농사·식량·목재를 돌보며 배 제작을 준비해요.',
        1);
    return SailTradeResult(
        ok: true,
        message: '거점을 시작했어요. 먼저 식량과 선원 사기를 살펴봐요.',
        total: kSailRoleBaseStartCost);
  }

  SailTradeResult _applyRoleAction(SailRoleActionResult r, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    if (r.ok) {
      state.roleBase = r.state;
      _feed(nowMs, r.message, r.state.crisis == SailRoleBaseCrisis.none ? 0 : 2);
    }
    return SailTradeResult(ok: r.ok, message: r.message);
  }

  /// 거점 하루 운영. 게이트가 닫혀 있으면 시작 전 상태라 실패해요.
  SailTradeResult tickRoleBaseDay(int nowMs) =>
      _applyRoleAction(sailRoleBaseTickDay(state.roleBase), nowMs);

  SailTradeResult recruitRoleCrew(int nowMs) =>
      _applyRoleAction(sailRoleRecruitCrew(state.roleBase), nowMs);

  SailTradeResult expandRoleFarm(int nowMs) =>
      _applyRoleAction(sailRoleExpandFarm(state.roleBase), nowMs);

  SailTradeResult investRoleTimberInShip(int nowMs) => _applyRoleAction(
      sailRoleInvestTimberInShip(state.roleBase), nowMs);

  SailTradeResult assignRoleWorkers(
          {required int farmWorkers,
          required int timberWorkers,
          required int nowMs}) =>
      _applyRoleAction(
          sailRoleAssignWorkers(state.roleBase,
              farmWorkers: farmWorkers, timberWorkers: timberWorkers),
          nowMs);

  /// 공식 기록 상태 한 줄(로컬 개방과 서버 확정 분리).
  String get serverRecordText {
    if (state.levelRecords.isEmpty) return '공식 레벨 기록 없음 · 로컬 진행 중';
    final last = state.levelRecords.last;
    return 'Lv${last.clearedLevel} 클리어 기록 · ${last.status.label}';
  }

  bool get _seasonOn => variableUnlocked(SailVariable.season);
  bool get _newsOn => variableUnlocked(SailVariable.news);
  bool get _pressureOn => variableUnlocked(SailVariable.tradePressure);
  bool get _weatherOn => variableUnlocked(SailVariable.weatherRisk);
  bool get _windOn => variableUnlocked(SailVariable.windDirection);
  bool get _fatigueOn => variableUnlocked(SailVariable.fatigue);
  bool get _trustOn => variableUnlocked(SailVariable.trust);
  bool get _brandOn => variableUnlocked(SailVariable.brand);
  bool get _conflictOn => variableUnlocked(SailVariable.regionalConflict);
  bool get _govTaxOn => variableUnlocked(SailVariable.governmentTax);
  bool get _govPatrolOn => variableUnlocked(SailVariable.governmentPatrol);
  bool get _rebellionOn => variableUnlocked(SailVariable.rebellion);
  bool get _townSignalOn => variableUnlocked(SailVariable.townInfoSignal);

  /// 정부 사건이 계산에 들어가는지. Lv4 변수 개방 + 세계 사건
  /// 스위치(conflictsOn)가 모두 켜져야 해요. 잠긴 레벨에서는
  /// 세율·순찰·민란·말풍선이 모두 중립이에요.
  bool get _governmentOn =>
      _govTaxOn && _govPatrolOn && state.conflictsOn;

  /// 레벨 수익(현재 순자산 − 레벨 시작 순자산 − 외부 투입금).
  int? get levelProfit => state.voyageProgress.levelProfit(netAssets);

  /// 다음 레벨까지 남은 조건 한 줄.
  String get levelProgressText {
    final progress = state.voyageProgress;
    if (progress.level4Cleared) return '항해 Lv 4 클리어 · 공식 기록 확인 대기';
    final rule = sailLevelRule(level);
    final profit = levelProfit ?? 0;
    final next = level >= 4 ? 'Lv4 클리어' : 'Lv ${level + 1}';
    return '항해 Lv $level · $next까지 레벨 수익 ${sailFmt(profit)}/${sailFmt(rule.targetLevelProfit)}두캇 · '
        '정산 항해 ${progress.settledVoyagesInLevel}/${rule.requiredSettledVoyages}회';
  }

  /// 동료 직군 id → 연결 과목의 학습 S등급 개수(저장하지 않아요. 컨트롤러가 학습 기록에서 읽어 넣어요).
  Map<String, int> studyS = const {};

  // ── 숙소 동료(C등급 고용 + 학습 S등급 보너스) ──

  bool companionHired(String id) => state.hiredCompanions.contains(id);

  /// 현재 능력치(고용 전이면 0).
  int companionStat(String id) => companionHired(id) ? sailCompanionStat(studyS[id] ?? 0) : 0;

  /// 개인 피로도를 반영한 유효 능력치(고용 전이면 0). 피로도 0이면
  /// [companionStat]과 같아요.
  double companionEffectiveStat(String id) => _fatigueOn
      ? sailCompanionEffectiveStat(companionStat(id), state.companionFatigue[id] ?? 0)
      : companionStat(id).toDouble();

  /// 고용한 동료들의 능력치 → 실제 게임 계산 보정.
  SailCrewPerks get crewPerks => SailCrewPerks({
        for (final id in state.hiredCompanions)
          if (sailCompanionPerk(id) != null) id: sailCompanionStat(studyS[id] ?? 0),
      });

  /// 동료를 C등급으로 고용해요(두캇). 이미 고용했거나 두캇이 모자라면 실패해요.
  SailTradeResult hireCompanion(String id, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final perk = sailCompanionPerk(id);
    if (perk == null) return const SailTradeResult(ok: false, message: '고용할 수 없는 동료예요.');
    if (companionHired(id)) return const SailTradeResult(ok: false, message: '이미 함께하는 동료예요.');
    if (state.gold < kSailCompanionHireCost) {
      return SailTradeResult(ok: false, message: '두캇이 모자라요. ${sailFmt(kSailCompanionHireCost)}두캇이 필요해요.');
    }
    state.gold -= kSailCompanionHireCost;
    state.hiredCompanions.add(id);
    final name = sailCompanions.where((c) => c.id == id).firstOrNull?.name ?? perk.statName;
    _feed(nowMs, '$name을(를) C등급 동료로 고용했어요(-${sailFmt(kSailCompanionHireCost)}두캇). ${perk.statName} ${companionStat(id)}', 1);
    return SailTradeResult(ok: true, message: '$name과(와) 함께하게 됐어요!', total: kSailCompanionHireCost);
  }

  /// 동료 개인 피로도를 반영한 유효 효과. 피로도가 모두 0이면
  /// [crewPerks]와 같은 값이에요.
  SailEffectiveCrewPerks get effectiveCrewPerks =>
      SailEffectiveCrewPerks.fromBase(crewPerks,
          fatigueById: _fatigueOn ? state.companionFatigue : const {});

  // ── Patch 4B 해적 조우 전투 ──

  /// 투입 파티 4명. 선택한 고용 동료를 먼저 넣고, 모자라면 고용
  /// 동료 중 능력치가 높은 순, 그래도 모자라면 일반 선원이 맡아요.
  List<SailBattlePartyMember> battlePartyMembers() {
    final selected = <String>[
      for (final id in state.battlePartyIds)
        if (companionHired(id) && kSailBattleCompanionIds.contains(id)) id,
    ];
    final hiredSorted = state.hiredCompanions
        .where((id) => kSailBattleCompanionIds.contains(id) && !selected.contains(id))
        .toList()
      ..sort((a, b) => companionStat(b).compareTo(companionStat(a)));
    final ids = [...selected, ...hiredSorted].take(4).toList();
    SailBattlePartyMember member(String id) => SailBattlePartyMember(
          companionId: id,
          hired: true,
          grade: sailBattleGradeForSCount(studyS[id] ?? 0),
          stat: companionStat(id),
          fatigue: _fatigueOn ? (state.companionFatigue[id] ?? 0) : 0,
        );
    return [
      for (final id in ids) member(id),
      for (var i = ids.length; i < 4; i++)
        const SailBattlePartyMember(
          companionId: 'crew',
          hired: false,
          grade: SailBattleGrade.c,
          stat: 0,
          fatigue: 0,
        ),
    ];
  }

  void setAutoBattleMode(SailAutoBattleMode mode) {
    state.autoBattleMode = mode;
  }

  /// 투입 동료 선택(최대 4명, 고용한 동료만). 탐지 단계 조우에도
  /// 바로 반영해요.
  void setBattleParty(List<String> ids) {
    state.battlePartyIds = [
      for (final id in ids)
        if (companionHired(id) && kSailBattleCompanionIds.contains(id)) id,
    ].take(4).toList();
    for (final v in activeVoyages) {
      v.encounter?.refreshParty(battlePartyMembers());
    }
  }

  /// 지금 화면에 보여 줄 조우 항해(탐지 시각이 지났고 미해결).
  SailVoyage? pendingEncounterVoyage(int nowMs) {
    for (final v in activeVoyages) {
      final e = v.encounter;
      if (e != null && !e.resolved && nowMs >= e.detectedAtMs) return v;
    }
    return null;
  }

  SailVoyage? _voyageById(String voyageId) {
    for (final v in state.voyages) {
      if (v.id == voyageId) return v;
    }
    return null;
  }

  SailTradeResult chooseEncounter(
      String voyageId, SailEncounterChoice choice, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final v = _voyageById(voyageId);
    final e = v?.encounter;
    if (v == null || e == null || e.resolved) {
      return const SailTradeResult(ok: false, message: '진행 중인 조우가 없어요.');
    }
    e.activated = true;
    if (!e.applyChoice(choice)) {
      return const SailTradeResult(ok: false, message: '지금은 고를 수 없는 선택이에요.');
    }
    if (e.resolved) _finalizeEncounter(v, nowMs);
    return SailTradeResult(
        ok: true, message: e.resolved ? e.resultText : e.log.lastOrNull ?? '전투가 시작돼요.');
  }

  SailTradeResult battleSkill(String voyageId, String skillId, int nowMs,
      {String? targetId}) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final v = _voyageById(voyageId);
    final e = v?.encounter;
    if (v == null || e == null || e.resolved) {
      return const SailTradeResult(ok: false, message: '진행 중인 전투가 없어요.');
    }
    e.activated = true;
    if (!e.applyAllySkill(skillId, targetId: targetId)) {
      return const SailTradeResult(ok: false, message: '지금은 쓸 수 없는 스킬이에요.');
    }
    if (e.resolved) _finalizeEncounter(v, nowMs);
    return SailTradeResult(
        ok: true, message: e.resolved ? e.resultText : e.log.lastOrNull ?? '');
  }

  SailTradeResult battleFlee(String voyageId, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final v = _voyageById(voyageId);
    final e = v?.encounter;
    if (v == null || e == null || !e.fleeDuringBattle()) {
      return const SailTradeResult(ok: false, message: '지금은 도주할 수 없어요.');
    }
    if (e.resolved) _finalizeEncounter(v, nowMs);
    return SailTradeResult(ok: true, message: e.log.lastOrNull ?? '');
  }

  SailTradeResult battleSurrender(String voyageId, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final v = _voyageById(voyageId);
    final e = v?.encounter;
    if (v == null || e == null || !e.surrenderDuringBattle()) {
      return const SailTradeResult(ok: false, message: '지금은 양도할 수 없어요.');
    }
    _finalizeEncounter(v, nowMs);
    return SailTradeResult(ok: true, message: e.resultText);
  }

  SailTradeResult battleSignal(String voyageId, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final v = _voyageById(voyageId);
    final e = v?.encounter;
    if (v == null || e == null || !e.signalDuringBattle()) {
      return const SailTradeResult(ok: false, message: '지금은 신호를 보낼 수 없어요.');
    }
    return SailTradeResult(ok: true, message: e.log.lastOrNull ?? '');
  }

  /// 자동전투로 조우를 끝까지 해결해요(태도 설정·봇·오프라인용).
  SailTradeResult runAutoBattle(String voyageId, int nowMs,
      {SailAutoBattleMode? mode}) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final v = _voyageById(voyageId);
    final e = v?.encounter;
    if (v == null || e == null || e.resolved) {
      return const SailTradeResult(ok: false, message: '진행 중인 조우가 없어요.');
    }
    e.runAuto(mode ?? state.autoBattleMode);
    if (e.resolved) _finalizeEncounter(v, nowMs);
    return SailTradeResult(ok: true, message: e.resultText);
  }

  /// 탐지 시각이 지난 조우를 모두 자동전투로 해결해요(밸런스 봇용).
  int resolvePendingEncountersAuto(int nowMs) {
    if (_seasonClosedAt(nowMs)) return 0;
    var count = 0;
    for (final v in activeVoyages) {
      final e = v.encounter;
      if (e != null && !e.resolved && nowMs >= e.detectedAtMs) {
        e.runAuto(state.autoBattleMode);
        if (e.resolved) {
          _finalizeEncounter(v, nowMs);
          count++;
        }
      }
    }
    return count;
  }

  /// 조우 결과를 항해 일정·화물·피로도·현상금 이력에 반영해요.
  /// 전투 손실과 무역 손익은 정산서에서 분리해 보여 줘요.
  void _finalizeEncounter(SailVoyage v, int nowMs) {
    final e = v.encounter;
    if (e == null || !e.resolved || e.applied) return;
    e.applied = true;
    // 실제 조우 결과가 확정되는 시점의 상한과 반복 승리 횟수로 재계산.
    if (e.bounty > 0) {
      final old = e.bounty;
      e.bounty = sailBountyFor(
        cargoValue: e.cargoValue,
        tier: e.tier,
        priorWins: state.pirateWinsByGroup[e.groupId] ?? 0,
        seasonBountySoFar: state.seasonBountyTotal,
        governmentArrived: e.outcome == SailBattleOutcome.governmentArrived,
      );
      if (old != e.bounty) {
        final updated = e.bounty;
        e.resultText = e.resultText.replaceAll('$old두캇', '$updated두캇');
        for (var i = 0; i < e.log.length; i++) {
          e.log[i] = e.log[i].replaceAll('현상금 $old두캇', '현상금 $updated두캇')
              .replaceAll('현상금 일부 $old두캇', '현상금 일부 $updated두캇');
        }
      }
    }
    final pauseMs = e.activated ? math.max(0, nowMs - e.detectedAtMs) : 0;
    e.appliedPauseMs = pauseMs;
    final delayMs = (e.delayDays * kSailMsPerGameDay * v.timeScale).round();
    final shiftMs = pauseMs + delayMs;
    // 탐지 뒤 사건·키프레임·도착을 멈춘 시간과 지연만큼 밀어요.
    v.events = [
      for (final ev in v.events)
        if (ev.atMs > e.detectedAtMs)
          SailVoyageEvent(
            id: ev.id,
            type: ev.type,
            dayOffset: ev.dayOffset + e.delayDays,
            atMs: ev.atMs + shiftMs,
            weather: ev.weather,
            lost: ev.lost,
            amount: ev.amount,
            delayDays: ev.delayDays,
            text: ev.text,
          )
        else
          ev,
    ];
    v.keyframes = [
      for (final k in v.keyframes)
        SailKeyframe(
            k.day > e.detectedDayOffset ? k.day + e.delayDays : k.day,
            k.progress),
    ];
    v.actualDays += e.delayDays;
    v.arriveMs += shiftMs;
    // 화물 손실: 다른 사건(폭풍 등)으로 이미 잃은 몫을 빼고 계산해요.
    final taken = _battleCargoTaken(v, e);
    v.events.add(SailVoyageEvent(
      id: 'battle-result-${v.id}',
      type: v.isCaravan
          ? SailVoyageEventType.banditAttack
          : SailVoyageEventType.pirateAttack,
      dayOffset: e.detectedDayOffset,
      atMs: e.detectedAtMs + pauseMs,
      lost: taken,
      amount: e.moneyPaid,
      delayDays: e.delayDays,
      text: e.resultText,
    ));
    v.events.sort((a, b) => a.atMs.compareTo(b.atMs));
    // 투입 동료 피로도 증가(전투 피로도). 정산 때 항해 피로도와
    // 따로 쌓여요.
    if (_fatigueOn) {
      for (final u in e.allies) {
        final id = u.companionId;
        if (id == null || id == 'crew' || !u.hired) continue;
        final next = sailFatigueClamp(
            (state.companionFatigue[id] ?? 0) + e.fatigueGain);
        if (next > 0) state.companionFatigue[id] = next;
      }
    }
    if (e.trustGain > 0) _increasePortTrust(v.dest, e.trustGain * 100);
    if (e.outcome == SailBattleOutcome.pirateRetreat ||
        e.outcome == SailBattleOutcome.governmentArrived) {
      state.pirateWinsByGroup[e.groupId] =
          (state.pirateWinsByGroup[e.groupId] ?? 0) + 1;
      state.seasonBountyTotal += e.bounty;
    }
    state.pirateEncountersResolved++;
    _markUsed(SailVariable.pirateEncounter);
    _feed(nowMs, e.resultText, e.outcome == SailBattleOutcome.defeated ? 3 : 1);
  }

  Map<String, int> _battleCargoTaken(SailVoyage v, SailPirateEncounter e) {
    if (e.cargoLossRate <= 0) return const {};
    final available = Map<String, int>.from(v.cargo);
    for (final ev in v.events) {
      ev.lost.forEach((k, n) => available[k] = (available[k] ?? 0) - n);
    }
    available.removeWhere((k, n) => n <= 0);
    final total = available.values.fold(0, (a, b) => a + b);
    if (total <= 0) return const {};
    var n = (total * e.cargoLossRate).round();
    if (n <= 0 && e.cargoLossRate >= 0.05) n = 1;
    n = math.min(n, total);
    // 마테오 S등급이면 양도·패배 때 가장 싼 화물부터 건네 실제
    // 손실 가치를 낮춰요.
    final mateoS = e.allies.any((u) =>
        u.companionId == 'accountant' &&
        u.grade == SailBattleGrade.s &&
        u.hired);
    final keys = available.keys.toList()
      ..sort((a, b) {
        if (mateoS) {
          double unit(String k) =>
              (v.cargoCost[k] ?? 0) / math.max(1, v.cargo[k] ?? 1);
          return unit(a).compareTo(unit(b));
        }
        return available[b]!.compareTo(available[a]!);
      });
    final taken = <String, int>{};
    var left = n;
    for (final k in keys) {
      if (left <= 0) break;
      final take = math.min(left, available[k]!);
      taken[k] = take;
      left -= take;
    }
    return taken;
  }

  int _crewBuy(int amount) {
    final p = effectiveCrewPerks.buyDiscountPermille;
    return p == 0 ? amount : (amount * (1000 - p) / 1000).round();
  }

  int _crewSell(int amount) {
    final p = effectiveCrewPerks.sellBonusPermille;
    return p == 0 ? amount : (amount * (1000 + p) / 1000).round();
  }

  /// 지금 소문 값(비서 동료가 있으면 깎아 줘요).
  int get rumorFeeNow => math.max(5, rumorFee - effectiveCrewPerks.rumorCutWhole);

  // ── 첫 항해 안내(온보딩) ──

  static const int onboardDone = 4;

  bool get onboardingActive => state.onboardStep >= 0 && state.onboardStep < onboardDone;

  /// 새 게임에서만 켜요(예전 저장본은 -1이라 안내가 뜨지 않아요).
  void startOnboarding() => state.onboardStep = 0;

  void skipOnboarding() {
    if (onboardingActive) state.onboardStep = onboardDone;
  }

  /// [step] 단계를 마쳤어요. [jump]이면 앞 단계를 건너뛰어도 넘어가요(예: 소문 없이 바로 출항).
  void onboardComplete(int step, {bool jump = false}) {
    if (!onboardingActive) return;
    if (state.onboardStep == step || (jump && state.onboardStep < step)) state.onboardStep = step + 1;
  }

  // ── 생성 ──

  /// [conflicts]: 지역 분쟁 이벤트(새 게임 화면은 켜요). [brand]: 브랜드 이미지(다음 시즌으로 이어져요).
  static SailState newState({
    required int seed,
    required int nowMs,
    int seasonNo = 1,
    bool conflicts = false,
    int brand = kSailBrandStart,
    int debt = 0,
    int unlockedLevel = 1,
  }) =>
      SailState(
        seed: seed,
        seasonNo: seasonNo,
        seasonStartMs: nowMs,
        lastSeenMs: nowMs,
        gold: kSailStartGold,
        ships: [SailShip(id: 's1', typeId: 'sloop', name: kSailShipNames.first, portId: 'lisbon')],
        warehouses: {},
        market: {},
        trust: {for (final p in kSailPorts) p.id: p.startTrust},
        partners: {},
        posts: {'lisbon'},
        rumors: {},
        voyages: [],
        haggle: SailHaggleState.none,
        haggleLocks: {},
        feed: [SailFeedItem(nowMs, '리스본 항구에서 작은 무역선 \'호롱호\'와 함께 첫 시즌을 시작해요!', 1)],
        nextId: 2,
        conflictsOn: conflicts,
        brand: brand,
        debt: debt,
        // 이월 빚을 시작 순자산에서 빼 두면 같은 빚이 두 시즌 등급에
        // 중복 반영되지 않아요.
        seasonStartAssets: kSailStartAssets - debt,
        voyageProgress: SailVoyageProgress(
          unlockedLevel: unlockedLevel.clamp(1, 4).toInt(),
          levelStartNetAssets: kSailStartAssets - debt,
          rulesVersion: kSailLevelRulesVersion,
        ),
      );

  /// 화면에서 쓸 "지금"(개발자 가속 포함, 되감기 방지).
  int virtualNow(int realNowMs) => SailClock.guard(realNowMs + state.warpMs, state.lastSeenMs);

  double dayAt(int nowMs) => SailClock.gameDay(state.seasonStartMs, nowMs);

  int lodgingConversations(String companionId, int nowMs) =>
      state.lodgingUsage['${dayAt(nowMs).floor()}:$companionId'] ?? 0;

  bool lodgingStoryRead(String companionId, int story) =>
      state.lodgingRead.contains('$companionId:$story');

  int lodgingAffinity(SailCompanion companion) => [
    for (var i = 0; i < companion.stories.length; i++)
      if (lodgingStoryRead(companion.id, i)) i,
  ].length;

  bool lodgingHelpActive(int nowMs) =>
      !state.ended && state.lodgingHelpDay == dayAt(nowMs).floor();

  /// Null means invalid or no more conversations today; otherwise, first read.
  bool? readLodgingStory(String port, String companionId, int story, int nowMs) {
    final companion = sailCompanions.where((c) => c.id == companionId).firstOrNull;
    if (port != 'lisbon' || state.ended || companion == null ||
        story < 0 || story >= companion.stories.length) return null;
    final day = dayAt(nowMs).floor();
    final key = '$day:$companionId';
    final used = state.lodgingUsage[key] ?? 0;
    if (used >= 2) return null;
    state.lodgingUsage.removeWhere((k, _) => !k.startsWith('$day:'));
    state.lodgingUsage[key] = used + 1;
    final first = state.lodgingRead.add('$companionId:$story');
    if (companionId == 'secretary' || companionId == 'negotiator') {
      state.lodgingHelpDay = day;
    }
    return first;
  }

  SailCalendar calendarAt(int nowMs) => SailClock.calendar(dayAt(nowMs));

  SailSeason seasonAt(int nowMs) => SailClock.seasonOf(dayAt(nowMs));

  SailNews? newsAt(int nowMs) =>
      _newsOn ? sailNewsAt(state.seed, dayAt(nowMs)) : null;

  /// 바이올렛 A등급 정보 품질: 다음 뉴스 구간을 하루 먼저 읽어요.
  /// Lv2(뉴스 개방) 전이거나 A등급이 아니면 null이에요.
  SailNews? violetNextNewsPreview(int nowMs) {
    if (!_newsOn || crewPerks.violetTier != 'A') return null;
    final day = dayAt(nowMs);
    final nextEpochDay = ((day / kSailNewsEpochDays).floor() + 1) * kSailNewsEpochDays;
    if (nextEpochDay - day > 1) return null;
    return sailNewsAt(state.seed, nextEpochDay.toDouble());
  }

  /// 바이올렛 A등급: 다가오는 분쟁을 먼저 알려 줘요(Lv3 분쟁 개방 뒤).
  SailConflict? violetConflictPreview(int nowMs) {
    if (!_conflictOn || !state.conflictsOn || crewPerks.violetTier != 'A') return null;
    final day = dayAt(nowMs);
    for (final c in sailConflictsForSeason(state.seed, state.seasonNo)) {
      if (c.startDay > day && c.startDay - day <= 3) return c;
    }
    return null;
  }

  // ── 지역 분쟁 · 브랜드 이미지 ──

  /// 이번 시즌 분쟁 일정(시드·시즌 번호로 결정).
  List<SailConflict> get seasonConflicts =>
      _conflictOn ? sailConflictsForSeason(state.seed, state.seasonNo) : const [];

  /// 그날 진행 중인 분쟁(분쟁 이벤트가 꺼져 있으면 null).
  SailConflict? conflictAtDay(double day) =>
      _conflictOn && state.conflictsOn ? sailConflictAt(state.seed, state.seasonNo, day) : null;

  SailConflict? activeConflict(int nowMs) => conflictAtDay(dayAt(nowMs));

  /// 아직 기업 결정을 하지 않은 진행 중 분쟁.
  SailConflict? pendingConflict(int nowMs) {
    if (state.ended) return null;
    final c = activeConflict(nowMs);
    return c != null && !state.conflictChoices.containsKey(c.id) ? c : null;
  }

  // ── 정부 세금·순찰·민란·마을 말풍선(Patch 4A, Lv4) ──

  /// 이번 시즌 정부 사건 일정(잠긴 레벨에서는 빈 목록).
  List<SailGovernmentEvent> get seasonGovernmentEvents => _governmentOn
      ? sailGovernmentEventsForSeason(state.seed, state.seasonNo)
      : const [];

  /// 그날 진행 중인 정부 사건. 민란은 민란 변수가 열려야 해요.
  SailGovernmentEvent? governmentEventAtDay(double day) {
    if (!_governmentOn) return null;
    final e = sailGovernmentEventAt(state.seed, state.seasonNo, day);
    if (e == null) return null;
    if (e.kind == SailGovernmentEventKind.rebellion && !_rebellionOn) {
      return null;
    }
    return e;
  }

  SailGovernmentEvent? activeGovernmentEvent(int nowMs) =>
      governmentEventAtDay(dayAt(nowMs));

  /// 전조(말풍선) 또는 진행 중인 정부 사건.
  SailGovernmentEvent? governmentSignalAtDay(double day) {
    if (!_governmentOn || !_townSignalOn) return null;
    final e = sailGovernmentSignalAt(state.seed, state.seasonNo, day);
    if (e == null) return null;
    if (e.kind == SailGovernmentEventKind.rebellion && !_rebellionOn) {
      return null;
    }
    return e;
  }

  /// 마을 상인·행인 말풍선(짧은 반응). Lv4 마을 정보 신호가
  /// 잠겼거나 전조·사건이 없으면 빈 목록이에요. 확대 초상화
  /// 대화와 함께 띄우지 않는 것은 화면 쪽 규칙이에요.
  List<SailTownSignal> townSignals(String portId, int nowMs) {
    final day = dayAt(nowMs);
    final e = governmentSignalAtDay(day);
    if (e == null) return const [];
    return sailTownSignalsFor(e,
        currentPort: portId,
        day: day,
        infoQuality: effectiveCrewPerks.violetInfoQuality);
  }

  /// 정부 사건 한 줄 요약 + 동료 해석(바이올렛·이네스·마테오).
  /// 사건이 없으면 빈 문자열이에요.
  String governmentBrief(String portId, int nowMs) {
    final day = dayAt(nowMs);
    final e = governmentSignalAtDay(day);
    if (e == null) return '';
    final until = e.startDay - day;
    final head = until > 0
        ? '${e.title} 전조 · 약 ${until.ceil()}일 뒤 시작 예상'
        : '${e.title} 진행 중 · 약 ${(e.endDay - day).ceil()}일 남음';
    final parts = <String>[head];
    if (until <= 0) {
      final tax = e.taxFactorFor(portId);
      if (tax != 1.0) {
        parts.add(
            '${sailPort(portId).name} 세율 ×${tax.toStringAsFixed(2)}');
      }
      if (e.touchesPort(portId)) {
        parts.add('순찰 강도 ×${e.patrolStrength.toStringAsFixed(2)} · '
            '해적 출몰 ×${e.raidMul.toStringAsFixed(2)}');
      }
    }
    if (companionHired('secretary')) {
      parts.add(
          '바이올렛 정보 품질 ${(effectiveCrewPerks.violetInfoQuality * 100).round()}%로 말풍선 신뢰도를 읽어요');
    }
    if (companionHired('negotiator') &&
        e.kind == SailGovernmentEventKind.rebellion) {
      parts.add('이네스: 필수품 값이 뛰니 매입 시점을 살펴요');
    }
    if (companionHired('accountant')) {
      parts.add('호롱이: 세율·순찰까지 넣은 기대손실을 정산서에서 확인해요');
    }
    return parts.join(' · ');
  }

  SailBrandGrade get brandGrade => _brandOn
      ? sailBrandGrade(state.brand)
      : const SailBrandGrade(
          label: 'Lv3부터',
          premiumBonus: 0,
          taxMul: 1.0,
          haggleBonus: 0,
          saleMul: 1.0,
          effect: '브랜드 이미지는 항해 Lv 3부터 열려요.',
        );

  /// 브랜드 이미지 거래 혜택(파는 값 배율).
  double get _sellMul => brandGrade.saleMul;

  /// 가격 배율: 지역 분쟁 × 정부 사건(세금 전가·민란 품귀).
  double _cf(String port, String good, double day) =>
      (conflictAtDay(day)?.priceFactor(port, good) ?? 1.0) *
      (governmentEventAtDay(day)?.priceFactor(port, good) ?? 1.0);

  void _brand(int delta) {
    if (!_brandOn) return;
    state.brand = (state.brand + delta).clamp(0, 100).toInt();
  }

  /// 분쟁 때 기업 결정(인도적 지원 · 전쟁 특수 고가 판매 · 중립·우회 운항).
  SailTradeResult decideConflict(SailConflictChoice choice, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final c = pendingConflict(nowMs);
    if (c == null) return const SailTradeResult(ok: false, message: '지금 결정할 분쟁이 없어요.');
    final port = sailPort(c.portId).name;
    final before = state.brand;
    switch (choice) {
      case SailConflictChoice.aid:
        if (state.gold < kSailAidCost) {
          return SailTradeResult(ok: false, message: '두캇이 모자라요. 지원금 ${sailFmt(kSailAidCost)}두캇이 필요해요.');
        }
        state.gold -= kSailAidCost;
        _brand(kSailAidBrand);
        _increasePortTrust(c.portId, kSailAidTrust * 100);
      case SailConflictChoice.profiteer:
        state.gold += kSailProfiteerGain;
        _brand(kSailProfiteerBrand);
        for (final n in c.nearPorts) {
          _increasePortTrust(n, kSailProfiteerTrust * 100);
        }
      case SailConflictChoice.neutral:
        break;
    }
    state.conflictChoices[c.id] = choice;
    _markUsed(SailVariable.regionalConflict);
    _markUsed(SailVariable.brand);
    _markUsed(SailVariable.trust);
    final d = state.brand - before;
    final msg = switch (choice) {
      SailConflictChoice.aid =>
        '$port에 식량·물자를 지원했어요(-${sailFmt(kSailAidCost)}두캇). 브랜드 이미지 ${sailSigned(d)} · $port 신뢰도 +$kSailAidTrust',
      SailConflictChoice.profiteer =>
        '$port 분쟁 특수로 비싸게 납품했어요(+${sailFmt(kSailProfiteerGain)}두캇). 브랜드 이미지 ${sailSigned(d)} · 이웃 항구 신뢰도 $kSailProfiteerTrust',
      SailConflictChoice.neutral => '$port 분쟁에 중립을 지키고 이어진 항로는 돌아가요(항해 시간 +25%). 브랜드 이미지 그대로',
    };
    _feed(nowMs, msg, choice == SailConflictChoice.profiteer ? 2 : 1);
    return SailTradeResult(ok: true, message: msg, total: choice == SailConflictChoice.aid ? kSailAidCost : 0);
  }

  /// 이 항로·아이템·날짜의 출항 보정(분쟁 위험·우회, 순풍·보호막, 브랜드 입항세).
  SailVoyageMods voyageMods(SailRoute route, Set<SailItemKind> items, double day,
      {String? from, String? shipId}) {
    var daysMul = 1.0, raidAdd = 0.0;
    final notes = <String>[];
    // 바람 방향·몬순(Lv2부터). Lv1에서는 배율 1로 중립이에요.
    if (_windOn && route.kind == SailRouteKind.sea) {
      final wind = sailWindForRoute(route, from ?? route.a,
          season: SailClock.seasonOf(day), seed: state.seed, day: day);
      daysMul *= wind.daysMul;
      notes.add('바람: ${wind.note}');
    }
    // 선원 피로도는 항해를 조금 느리게 해요(정상 성능이 상한이에요).
    if (_fatigueOn && shipId != null) {
      final f = state.crewFatigue[shipId] ?? 0;
      if (f > 0) {
        final mul = 1 + 0.10 * (1 - sailFatigueMultiplier(f));
        daysMul *= mul;
        if (f >= 50) notes.add('선원 피로도 ${f.round()}: 항해 시간 +${((mul - 1) * 100).round()}%. 항구에서 쉬면 회복해요.');
      }
    }
    final c = conflictAtDay(day);
    SailConflict? hit;
    var detour = false;
    if (c != null && c.touches(route)) {
      hit = c;
      if (state.conflictChoices[c.id] == SailConflictChoice.neutral) {
        detour = true;
        daysMul *= kSailDetourDaysMul;
        notes.add('${sailPort(c.portId).name} 분쟁 해역 우회: 항해 시간 +${((kSailDetourDaysMul - 1) * 100).round()}%');
      } else {
        raidAdd += kSailConflictRaidAdd;
        notes.add('${sailPort(c.portId).name} 분쟁 인근 항로: 습격 위험 +${(kSailConflictRaidAdd * 100).round()}%p');
      }
    }
    if (items.contains(SailItemKind.tailwind)) {
      daysMul *= kSailTailwindDaysMul;
      notes.add('순풍 부스트: 항해 시간 −${((1 - kSailTailwindDaysMul) * 100).round()}%');
    }
    final perks = effectiveCrewPerks;
    if (perks.stat('navigator') > 0) {
      daysMul *= perks.daysMul;
      notes.add('항해사 동료: 항해 시간 −${_fmtStat(perks.stat('navigator'))}%');
    }
    if (perks.raidCut > 0 && sailRaidRiskScale(level) > 0) {
      raidAdd -= perks.raidCut;
      notes.add('호위 동료: 습격 확률 −${_fmtStat(perks.stat('guard'))}%p');
    }
    final shield = items.contains(SailItemKind.shield);
    if (shield) notes.add('항해 보호막: 폭풍·해적 피해 −${((1 - kSailShieldDamageMul) * 100).round()}%');
    // 정부 세율·순찰·민란(Patch 4A, Lv4). 목적지 세율과 항로
    // 순찰·해적 출몰·관세 검문을 함께 정해요.
    final dest = from == null
        ? route.b
        : (route.a == from ? route.b : route.a);
    final gov = governmentEventAtDay(day);
    var govTax = 1.0, govRaidMul = 1.0, govCustomsMul = 1.0;
    var patrol = 1.0;
    var govNote = '';
    if (gov != null) {
      govTax = gov.taxFactorFor(dest);
      govRaidMul = gov.raidMulForRoute(route);
      govCustomsMul = gov.customsMulForRoute(route);
      patrol = gov.patrolStrengthForRoute(route);
      if (govTax != 1.0 || govRaidMul != 1.0) {
        govNote = '${gov.title}: ${sailPort(dest).name} 세율 '
            '×${govTax.toStringAsFixed(2)} · 순찰 ×${patrol.toStringAsFixed(2)} · '
            '해적 출몰 ×${govRaidMul.toStringAsFixed(2)}';
        notes.add(govNote);
      }
    }
    return SailVoyageMods(
      daysMul: daysMul,
      raidAdd: raidAdd,
      damageMul: shield ? kSailShieldDamageMul : 1.0,
      taxMul: brandGrade.taxMul * govTax,
      notes: notes,
      conflict: hit,
      detour: detour,
      raidMul: govRaidMul,
      customsMul: govCustomsMul,
      patrolStrength: patrol,
      govTaxFactor: govTax,
      governmentNote: govNote,
    );
  }

  double _modDays(double base, SailVoyageMods m) => m.daysMul == 1.0 ? base : math.max(0.5, base * m.daysMul);

  // ── 호롱의 구슬 전문가 ──

  bool advisorActive(SailAdvisor a, int nowMs) => (state.advisorUntil[a.name] ?? -1) > dayAt(nowMs);

  /// 남은 고용 시간(현실 ms).
  int advisorRemainingMs(SailAdvisor a, int nowMs) {
    final until = state.advisorUntil[a.name];
    if (until == null) return 0;
    return math.max(0, ((until - dayAt(nowMs)) * kSailMsPerGameDay).round());
  }

  /// 고용 기록(구슬은 컨트롤러가 지갑 어댑터로 먼저 받아요).
  void hireAdvisor(SailAdvisor a, int nowMs) {
    if (_seasonClosedAt(nowMs)) return;
    final day = dayAt(nowMs);
    final cur = state.advisorUntil[a.name] ?? day;
    state.advisorUntil[a.name] = math.max(cur, day) + kSailAdvisorDays;
    _feed(nowMs, '호롱의 구슬 ${a.orbCost}개로 ${a.label}를 고용했어요(게임 ${kSailAdvisorDays.round()}일).', 1);
  }

  /// 회계사 분석: 판매가 4단계 × 차별화 4가지 중 예상 순이익이 가장 큰 조합.
  SailSalePreview? recommendSale(String portId, String goodId, int offered, int nowMs) {
    SailSalePreview? best;
    for (final t in SailPriceTier.values) {
      if (t.isPremium && !variableUnlocked(SailVariable.premiumSale)) continue;
      for (final d in t.isPremium ? SailDiffStrategy.values : const [SailDiffStrategy.none]) {
        final pv = previewSale(portId, goodId, offered, t, d, nowMs);
        if (!pv.ok) continue;
        if (best == null || pv.netProfit > best.netProfit) best = pv;
      }
    }
    return best;
  }

  /// 항해·무역 전문가 분석: 현재 화물·인원 기준 추천 목적지와 안전 최적 항로.
  SailVoyageAdvice adviseVoyage(SailPlan base, int nowMs) {
    final from = base.origin;
    final day = dayAt(nowMs);
    final warnings = <String>[];
    final c = activeConflict(nowMs);
    if (c != null) {
      final ch = state.conflictChoices[c.id];
      warnings.add('${c.title}: ${sailPort(c.portId).name}에 닿는 항로는 '
          '${ch == SailConflictChoice.neutral ? '우회해서 시간이 25% 더 걸려요' : '습격 위험이 +15%p예요'} '
          '(끝까지 ${math.max(0, c.endDay - day).ceil()}일).');
    }
    final news = newsAt(nowMs);
    if (news != null && (news.type == SailNewsType.pirates || news.type == SailNewsType.stormWarning)) {
      warnings.add(news.headline);
    }
    final govBrief = governmentBrief(from, nowMs);
    if (govBrief.isNotEmpty) warnings.add(govBrief);
    SailVoyageAdviceOption? best;
    final all = <SailVoyageAdviceOption>[];
    for (final dest in sailNeighbors(from)) {
      final opts = routeOptions(from, dest, base.crew, base.shipId ?? _anyShipAt(from), nowMs, items: base.items)
          .where((o) => o.usable)
          .toList();
      if (opts.isEmpty) continue;
      double expLoss(SailRouteOption o) => o.raidChance * (1 - o.defendChance) * o.lossRate;
      opts.sort((x, y) {
        final r = x.riskScore.compareTo(y.riskScore);
        return r != 0 ? r : x.baseDays.compareTo(y.baseDays);
      });
      final safe = opts.first;
      final plan = _planFor(base, dest, safe.route);
      final est = estimate(plan, nowMs);
      final known = est.revenueKnown && base.crates > 0;
      final net = known ? est.ledger.net : null;
      final adj = net == null ? null : (net - est.ledger.totalRevenue * expLoss(safe)).round();
      final storms = <String>{
        for (final f in safe.forecast)
          if (f.weather == SailWeather.storm || f.weather == SailWeather.snowstorm || f.weather == SailWeather.sandstorm)
            f.region.label,
      };
      final o = SailVoyageAdviceOption(
        dest: dest,
        option: safe,
        net: net,
        riskAdjustedNet: adj,
        stormRegions: storms.toList(),
        ok: est.ok,
      );
      all.add(o);
      if (best == null) {
        best = o;
      } else {
        final a = o.riskAdjustedNet, b = best.riskAdjustedNet;
        if (a != null && (b == null || a > b)) {
          best = o;
        } else if (a == null && b == null && o.option.riskScore < best.option.riskScore) {
          best = o;
        }
      }
    }
    if (best != null && best.stormRegions.isNotEmpty) {
      warnings.add('예보: ${best.stormRegions.join('·')}에 폭풍 기미가 있어요. 항해사·보급품 여유를 챙겨요.');
    }
    return SailVoyageAdvice(best: best, options: all, warnings: warnings);
  }

  String? _anyShipAt(String portId) {
    final s = shipsAt(portId);
    return s.isEmpty ? null : s.first.id;
  }

  SailPlan _planFor(SailPlan base, String dest, SailRoute route) {
    final land = route.kind == SailRouteKind.land;
    final shipId = land ? null : (base.shipId ?? _anyShipAt(base.origin));
    final ship = shipById(shipId);
    var crew = base.crew;
    if (land) {
      crew = SailCrew(sailors: 0, navigators: crew.navigators, guards: math.min(crew.guards, kSailCaravanMaxGuards));
    } else if (ship != null) {
      final t = sailShipType(ship.typeId);
      crew = SailCrew(
        sailors: crew.sailors.clamp(t.minCrew, t.maxCrew).toInt(),
        navigators: crew.navigators,
        guards: math.min(crew.guards, t.maxGuards),
      );
    }
    return SailPlan(
      origin: base.origin,
      dest: dest,
      routeId: route.id,
      shipId: shipId,
      cargo: base.cargo,
      crew: crew,
      marginDays: base.marginDays,
      autoSell: base.autoSell,
      items: base.items,
    );
  }

  int seasonRemainingMs(int nowMs) => math.max(0, state.seasonEndMs - nowMs);

  List<SailVoyage> get activeVoyages => [for (final v in state.voyages) if (v.settlement == null) v];

  List<SailVoyage> get settledVoyages => [for (final v in state.voyages) if (v.settlement != null) v];

  SailShip? shipById(String? id) {
    if (id == null) return null;
    for (final s in state.ships) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<SailShip> shipsAt(String portId) => [for (final s in state.ships) if (s.portId == portId) s];

  int trustOf(String portId) => trustScoreOf(portId).floor();

  num trustScoreOf(String portId) => _trustOn
      ? (state.trust[portId] ?? sailPort(portId).startTrust)
      : sailPort(portId).startTrust;

  int _increasePortTrust(String portId, int cents) => _trustOn
      ? _increaseTrust(state.trust, portId, cents, initial: sailPort(portId).startTrust)
      : 0;

  // Calculate in hundredths; whole-number saves retain their original value.
  static int _increaseTrust(Map<String, num> scores, String id, int cents, {int initial = 0}) {
    final before = ((scores[id] ?? initial) * 100).round();
    final after = (before + cents).clamp(0, 10000).toInt();
    scores[id] = after % 100 == 0 ? after ~/ 100 : after / 100;
    return after - before;
  }

  // Use product base value, not temporary price swings or checkout discounts.
  static int _purchaseTrustCents(String goodId, int boxes) =>
      boxes * (10 + ((sailGood(goodId).basePrice - 40) ~/ 10).clamp(0, 5).toInt());

  /// 평판 = 상관을 연 항구 신뢰도 평균.
  int get reputation {
    final ids = state.posts.isEmpty ? {'lisbon'} : state.posts;
    return (ids.map(trustOf).fold<int>(0, (a, b) => a + b) / ids.length).round();
  }

  /// 유효 능력치 표시(정수면 정수, 아니면 소수 첫째 자리).
  static String _fmtStat(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  int get _shipValue =>
      state.ships.fold<int>(0, (a, s) => a + (sailShipType(s.typeId).price * kSailShipResale).round());

  /// 창고와 운송 중 화물을 원가로 평가해요. 미래 손실은 제외해요.
  int goodsValueAt(int nowMs) {
    final limit = math.min(nowMs, state.seasonEndMs);
    var goods = 0;
    for (final p in state.warehouses.values) {
      for (final l in p.values) {
        goods += l.cost;
      }
    }
    for (final v in activeVoyages) {
      final cutoff = v.encounterPending
          ? math.min(limit, v.encounter!.detectedAtMs)
          : limit;
      for (final entry in v.cargo.entries) {
        if (entry.value <= 0) continue;
        final lost = v.events.where((e) => e.atMs <= cutoff)
            .fold<int>(0, (sum, e) => sum + (e.lost[entry.key] ?? 0));
        final kept = (entry.value - lost).clamp(0, entry.value);
        goods += ((v.cargoCost[entry.key] ?? 0) * kept / entry.value).round();
      }
    }
    return goods;
  }

  int netAssetsAt(int nowMs) =>
      state.gold + _shipValue + goodsValueAt(nowMs) - state.debt;

  int get netAssets => netAssetsAt(state.lastSeenMs);

  /// 정산 뒤 금화가 음수면 0으로 두고 부족분을 긴급 대출로 전환해요.
  /// 긴급 대출은 판매 수입이 아니므로 정산서와 거래 순이익에 넣지 않아요.
  /// 전환한 금액을 돌려줘요(음수가 아니면 0).
  int _coverNegativeGold(int nowMs) {
    if (state.gold >= 0) return 0;
    final shortfall = -state.gold;
    state.gold = 0;
    state.debt += shortfall;
    _feed(nowMs,
        '두캇이 모자라 부족분 ${sailFmt(shortfall)}두캇을 긴급 대출로 바꿨어요. 갚을 빚은 ${sailFmt(state.debt)}두캇이에요.',
        3);
    return shortfall;
  }

  /// 파산 처리 단계(Patch 3). 긴급 대출 뒤에도 순자산이 음수이거나 빚이
  /// 한도를 넘으면, Lv3부터 창고 강제 매각 → 여분 선박 압류 순서로 빚을
  /// 갚아요. Lv4에서 그래도 남으면 파산 재시작해요. 어느 단계에서도
  /// 동료·학습 기록·이미 열린 레벨은 유지해요. Lv1~2는 긴급 대출까지만
  /// 적용해 학습을 보호해요. 적용한 단계 안내를 돌려줘요.
  List<String> resolveInsolvency(int nowMs) {
    final messages = <String>[];
    if (state.ended) return messages;
    if (!sailIsInsolvent(
        netAssets: netAssetsAt(nowMs), debt: state.debt, debtLimit: debtLimit)) {
      return messages;
    }
    final policy = sailLevelRule(level).bankruptcyPolicy;
    if (!policy.forcedWarehouseSale) return messages;
    // 2단계: 창고 강제 매각(원가 70% 청산가로 빚 상환).
    final lots = <(String, String, SailLot)>[
      for (final port in state.warehouses.entries)
        for (final good in port.value.entries)
          if (good.value.qty > 0) (port.key, good.key, good.value),
    ]..sort((a, b) => b.$3.cost.compareTo(a.$3.cost));
    var soldProceeds = 0;
    var soldCrates = 0;
    for (final (port, good, lot) in lots) {
      if (state.debt <= debtLimit && netAssetsAt(nowMs) >= 0) break;
      final proceeds = sailForcedSaleProceeds(lot.cost);
      soldCrates += lot.qty;
      soldProceeds += proceeds;
      state.warehouses[port]?.remove(good);
      final pay = math.min(state.debt, proceeds);
      state.debt -= pay;
      state.gold += proceeds - pay;
    }
    if (soldCrates > 0) {
      final msg =
          '빚을 갚기 위해 창고 재고 $soldCrates상자를 강제 매각했어요(원가의 70%인 ${sailFmt(soldProceeds)}두캇). 남은 빚은 ${sailFmt(state.debt)}두캇이에요.';
      messages.add(msg);
      _feed(nowMs, msg, 3);
    }
    if (!policy.shipSeizure) return messages;
    // 3단계: 여분 선박 압류(마지막 배는 Lv4 재시작 단계에서만 다뤄요).
    while (state.ships.length > 1 &&
        (state.debt > debtLimit || netAssetsAt(nowMs) < 0)) {
      final docked = state.ships.where((sh) => sh.portId != null).toList();
      if (docked.isEmpty) break;
      final ship = docked.last;
      final value = (sailShipType(ship.typeId).price * kSailShipResale).round();
      state.ships.remove(ship);
      state.crewFatigue.remove(ship.id);
      final pay = math.min(state.debt, value);
      state.debt -= pay;
      state.gold += value - pay;
      final msg =
          "빚을 갚기 위해 여분 선박 '${ship.name}'이(가) 압류·매각됐어요(${sailFmt(value)}두캇). 남은 빚은 ${sailFmt(state.debt)}두캇이에요.";
      messages.add(msg);
      _feed(nowMs, msg, 3);
    }
    if (!policy.bankruptcyRestart) return messages;
    // 4단계(Lv4): 파산 재시작. 항해 중이면 도착 정산 뒤에 처리해요.
    if (activeVoyages.isNotEmpty) return messages;
    if (!sailIsInsolvent(
        netAssets: netAssetsAt(nowMs), debt: state.debt, debtLimit: debtLimit)) {
      return messages;
    }
    final writtenOff = state.debt;
    state.warehouses = {};
    state.ships = [
      SailShip(
          id: 's${state.nextId++}',
          typeId: 'sloop',
          name: kSailShipNames.first,
          portId: 'lisbon'),
    ];
    state.crewFatigue.clear();
    state.debt = 0;
    state.gold = kSailBankruptcyRestartGold;
    state.bankruptcyCount++;
    state.posts.add('lisbon');
    // 열린 레벨은 유지하고, 레벨 수익 기준점만 재시작 순자산으로 잡아요.
    state.voyageProgress = state.voyageProgress.copyWith(
      levelStartNetAssets: netAssetsAt(nowMs),
      settledVoyagesInLevel: 0,
      usedVariables: const {},
      externalInjections: 0,
    );
    final msg =
        '파산 재시작: 빚 ${sailFmt(writtenOff)}두캇과 재고를 정리하고 리스본에서 작은 무역선과 재기 자금 ${sailFmt(kSailBankruptcyRestartGold)}두캇으로 다시 시작해요. 동료·학습 기록·열린 레벨은 그대로예요.';
    messages.add(msg);
    _feed(nowMs, msg, 3);
    return messages;
  }

  void _feed(int at, String text, int sev) {
    state.feed.add(SailFeedItem(at, text, sev));
    if (state.feed.length > 60) state.feed.removeRange(0, state.feed.length - 60);
  }

  // ── 시세 ──

  SailQuote quote(String portId, String goodId, int nowMs) {
    final port = sailPort(portId);
    final role = port.roleOf(goodId);
    final day = dayAt(nowMs);
    final season = SailClock.seasonOf(day);
    final eff = sailSeasonEffect(goodId, season);
    final hint = !_seasonOn || eff.hint.isEmpty ? '' : '${season.label}: ${eff.hint}';
    final quality = effectiveCrewPerks.violetInfoQuality;
    if (state.posts.contains(portId)) {
      final p = state.cell(portId, goodId).pressureAt(day);
      final cf = _cf(portId, goodId, day);
      final sell = sailSellUnit(state.seed, portId, goodId, day, p,
          conflict: cf, sellMul: _sellMul,
          seasonOn: _seasonOn, newsOn: _newsOn, pressureOn: _pressureOn);
      return SailQuote(
        goodId: goodId,
        buy: sailBuyUnit(state.seed, portId, goodId, day, p,
            conflict: cf, seasonOn: _seasonOn, newsOn: _newsOn, pressureOn: _pressureOn),
        sell: sell,
        role: role,
        parts: sailPriceParts(state.seed, portId, goodId, day, p,
            conflict: cf, seasonOn: _seasonOn, newsOn: _newsOn, pressureOn: _pressureOn),
        seasonHint: hint,
        known: true,
        infoQuality: quality,
        sellLow: crewPerks.violetTier == 'C' ? null : (sell * (1 - 0.08 * (1 - quality))).floor(),
        sellHigh: crewPerks.violetTier == 'C' ? null : (sell * (1 + 0.08 * (1 - quality))).ceil(),
        infoNote: quality > 0 ? '바이올렛 정보 품질 ${(quality * 100).round()}% · 실시간 시세' : '',
      );
    }
    final r = state.rumors[portId];
    final age = r == null ? null : day - r.day;
    final freshnessOn = variableUnlocked(SailVariable.rumorFreshness);
    final sell = r?.sell[goodId];
    // 바이올렛 B등급부터 소문 신선도와 가격 범위를 읽어요. 피로도가 높으면
    // 정보 품질이 떨어져 범위가 넓어져요.
    final rangePct = 0.05 + 0.20 * (1 - quality) + (freshnessOn && age != null ? math.min(0.15, age * 0.01) : 0);
    return SailQuote(
      goodId: goodId,
      buy: r?.buy[goodId],
      sell: sell,
      role: role,
      parts: null,
      seasonHint: hint,
      known: false,
      infoAgeDays: freshnessOn ? age : null,
      infoQuality: quality,
      sellLow: sell == null || crewPerks.violetTier == 'C'
          ? null
          : math.max(1, (sell * (1 - rangePct)).floor()),
      sellHigh: sell == null || crewPerks.violetTier == 'C'
          ? null
          : (sell * (1 + rangePct)).ceil(),
      infoNote: r == null
          ? ''
          : !freshnessOn
              ? '소문 시세예요. 신선도 판독은 항해 Lv 2부터 열려요.'
              : quality > 0
                  ? '바이올렛: ${age!.toStringAsFixed(1)}일 전 정보 · 정보 품질 ${(quality * 100).round()}%'
                  : '${age!.toStringAsFixed(1)}일 전 소문 정보예요.',
    );
  }

  List<SailQuote> quotes(String portId, int nowMs) => [for (final g in kSailGoods) quote(portId, g.id, nowMs)];

  /// 다른 항구 시세 소문 사기(20두캇).
  static const int rumorFee = 20;

  // ── 판매가 결정 & 차별화 전략 ──

  String _heatKey(String portId, String goodId) => '$portId|$goodId';

  /// 프리미엄 수요 잔량 키: 항구|품목|가격대.
  String _premiumResidualKey(String portId, String goodId, SailPriceTier tier) =>
      '$portId|$goodId|${tier.pct}';

  int _heatCount(String portId, String goodId, double day) {
    final h = state.saleHeat[_heatKey(portId, goodId)];
    if (h == null || day - h[0] > kSailHeatWindowDays || day < h[0]) return 0;
    return h[1].round();
  }

  /// 판매 미리보기(상태를 바꾸지 않아요). [sellPriced]가 같은 계산을 그대로 써요.
  SailSalePreview previewSale(String portId, String goodId, int offered, SailPriceTier tier, SailDiffStrategy diff, int nowMs) {
    final day = dayAt(nowMs);
    final lot = state.lot(portId, goodId);
    final pressure = state.cell(portId, goodId).pressureAt(day);
    final cf = _cf(portId, goodId, day);
    final parts = sailPriceParts(state.seed, portId, goodId, day, pressure,
        conflict: cf, seasonOn: _seasonOn, newsOn: _newsOn, pressureOn: _pressureOn);
    final marketUnit = sailSellUnit(state.seed, portId, goodId, day, pressure,
        conflict: cf, sellMul: _sellMul,
        seasonOn: _seasonOn, newsOn: _newsOn, pressureOn: _pressureOn);
    final listUnit = math.max(1, (marketUnit * (100 + tier.pct) / 100).round());
    final isDemand = sailPort(portId).roleOf(goodId) == SailGoodRole.consumer;
    final surge = _seasonOn && parts.season >= 1.1;
    final trust = trustOf(portId);
    final heat = tier.isPremium ? _heatCount(portId, goodId, day) : 0;
    final effDiff = tier.isPremium ? diff : SailDiffStrategy.none;
    final rp = sailSaleRate(
      tier: tier,
      diff: effDiff,
      trust: _trustOn ? trust : 0,
      isDemand: isDemand,
      seasonSurge: surge,
      heatCount: heat,
      brandBonus: tier.isPremium && _brandOn ? brandGrade.premiumBonus : 0,
    );
    // 프리미엄은 수요 잔량을 누적해요. 미리보기는 잔량을 바꾸지 않아요.
    final residualBefore = tier.isPremium
        ? (state.premiumDemandResidual[_premiumResidualKey(portId, goodId, tier)] ?? 0)
        : 0.0;
    final demand = tier.isPremium
        ? sailPremiumSoldQty(offered, rp.rate, residualBefore)
        : null;
    final sold = demand?.sold ?? sailSoldQty(offered, rp.rate);
    final fee = sailPackagingFee(marketUnit);
    final diffCost = effDiff == SailDiffStrategy.packaging ? fee * offered : 0;
    var rev = 0;
    var p = pressure;
    final depth = sailGood(goodId).depth;
    for (var i = 0; i < sold; i++) {
      final m = sailSellUnit(state.seed, portId, goodId, day, p,
          conflict: cf, sellMul: _sellMul,
          seasonOn: _seasonOn, newsOn: _newsOn, pressureOn: _pressureOn);
      rev += math.max(1, (m * (100 + tier.pct) / 100).round());
      if (_pressureOn) p -= 1 / depth;
    }
    final haggle = sold > 0 ? pendingDiscount(portId, nowMs) : 0;
    final revenue = _crewSell((rev * (100 + haggle) / 100).round());
    final costOfSold = lot.qty > 0 && sold > 0 ? (lot.cost * sold / lot.qty).round() : 0;
    String err = '';
    if (tier.isPremium && !variableUnlocked(SailVariable.premiumSale)) {
      err = lockedMessage(SailVariable.premiumSale);
    } else if (_seasonClosedAt(nowMs)) {
      err = '시즌이 끝났어요. 리포트를 확인해요.';
    } else if (!state.posts.contains(portId)) {
      err = '아직 상관이 없는 항구예요.';
    } else if (offered <= 0) {
      err = '몇 상자를 내놓을지 정해요.';
    } else if (lot.qty < offered) {
      err = '창고에 그만큼 없어요.';
    } else if (diffCost > state.gold + revenue) {
      err = '두캇이 모자라 포장비 ${sailFmt(diffCost)}두캇을 낼 수 없어요.';
    }
    return SailSalePreview(
      ok: err.isEmpty,
      error: err,
      portId: portId,
      goodId: goodId,
      offered: offered,
      tier: tier,
      diff: effDiff,
      marketUnit: marketUnit,
      listUnit: listUnit,
      unitCost: lot.avgCost,
      unitPurchase: lot.avgCost - lot.avgFreight,
      unitFreight: lot.avgFreight,
      parts: rp,
      sold: sold,
      revenue: revenue,
      costOfSold: costOfSold,
      diffCost: diffCost,
      haggleBonusPct: haggle,
      trust: trust,
      isDemand: isDemand,
      seasonSurge: surge,
      heatCount: heat,
      packagingFee: fee,
      trustDelta: _trustOn ? sailTierTrustDelta(tier, offered, sold) : 0,
      demandResidualBefore: residualBefore,
      demandResidualAfter: demand?.residualAfter ?? 0,
    );
  }

  /// 내 판매가·차별화 전략으로 파는 판매. 안 팔린 상자는 창고에 그대로 남아요.
  ({SailSalePreview sale, int trustGain, int trustChange, List<String> rivalsHurt}) sellPriced(
      String portId, String goodId, int offered, SailPriceTier tier, SailDiffStrategy diff, int nowMs) {
    final pv = previewSale(portId, goodId, offered, tier, diff, nowMs);
    if (!pv.ok) return (sale: pv, trustGain: 0, trustChange: 0, rivalsHurt: const <String>[]);
    final day = dayAt(nowMs);
    final lot = state.lot(portId, goodId);
    final trustBefore = trustOf(portId);
    if (pv.sold > 0) {
      lot.take(pv.sold);
      _takeDiscount(portId, day);
      if (_pressureOn) {
        final depth = sailGood(goodId).depth;
        final pressure = state.cell(portId, goodId).pressureAt(day);
        state.market.putIfAbsent(portId, () => {})[goodId] =
            SailMarketCell(pressure - pv.sold / depth, day);
      }
    }
    state.gold += pv.revenue - pv.diffCost;
    if (tier.isPremium) _markUsed(SailVariable.premiumSale);
    if (tier.isPremium) {
      // 실제 판매가 성공했을 때만 수요 잔량을 저장해요(팔린 수량이 0이어도
      // 소수 수요는 다음 판매로 넘어가요).
      final key = _premiumResidualKey(portId, goodId, tier);
      if (pv.demandResidualAfter > 0) {
        state.premiumDemandResidual[key] = pv.demandResidualAfter;
      } else {
        state.premiumDemandResidual.remove(key);
      }
    }
    _coverNegativeGold(nowMs);
    _recordTradeNet(pv.netProfit, nowMs);
    var gain = 0;
    var hurt = const <String>[];
    if (pv.sold > 0) {
      final r = _onTrade(portId, goodId, pv.revenue, tierTrustDelta: pv.trustDelta);
      gain = r.$1 ~/ 100;
      hurt = r.$2;
    }
    if (pv.sold == 0 && pv.trustDelta != 0) {
      _increasePortTrust(portId, pv.trustDelta * 100);
    }
    if (tier.isPremium) {
      state.saleHeat[_heatKey(portId, goodId)] = [day, (pv.heatCount + 1).toDouble()];
    }
    final name = sailGood(goodId).name;
    _feed(
        nowMs,
        '${sailPort(portId).name}에서 $name ${pv.offered}상자를 ${tier.label}로 내놓아 ${pv.sold}상자를 팔았어요'
        '(순이익 ${sailFmt(pv.netProfit)}${pv.unsold > 0 ? ', 안 팔린 ${pv.unsold}상자는 창고에' : ''}).',
        pv.netProfit >= 0 ? 1 : 2);
    return (sale: pv, trustGain: gain, trustChange: trustOf(portId) - trustBefore, rivalsHurt: hurt);
  }


  SailTradeResult buyRumor(String targetPort, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    if (state.ended) return const SailTradeResult(ok: false, message: '시즌이 끝났어요.');
    if (state.posts.contains(targetPort)) {
      return const SailTradeResult(ok: false, message: '상관이 있는 항구라 이미 실시간 시세를 알아요.');
    }
    final fee = rumorFeeNow;
    if (state.gold < fee) return const SailTradeResult(ok: false, message: '두캇이 모자라요.');
    final day = dayAt(nowMs);
    state.gold -= fee;
    state.rumors[targetPort] = SailRumor(day, {
      for (final g in kSailGoods)
        g.id: sailBuyUnit(state.seed, targetPort, g.id, day, state.cell(targetPort, g.id).pressureAt(day),
            conflict: _cf(targetPort, g.id, day),
            seasonOn: _seasonOn, newsOn: _newsOn, pressureOn: _pressureOn),
    }, {
      for (final g in kSailGoods)
        g.id: sailSellUnit(state.seed, targetPort, g.id, day, state.cell(targetPort, g.id).pressureAt(day),
            conflict: _cf(targetPort, g.id, day), sellMul: _sellMul,
            seasonOn: _seasonOn, newsOn: _newsOn, pressureOn: _pressureOn),
    });
    _feed(nowMs, '선술집에서 ${sailPort(targetPort).name} 시세 소문을 샀어요(-$fee두캇).', 0);
    onboardComplete(1, jump: true);
    final saved = rumorFee - fee;
    return SailTradeResult(
      ok: true,
      message: '${sailPort(targetPort).name} 시세 소문을 들었어요.',
      total: fee,
      contributions: [
        if (companionHired('secretary'))
          SailContribution(
            companionId: 'secretary',
            label: '소문 값 절약 · 정보 품질 ${(effectiveCrewPerks.violetInfoQuality * 100).round()}%',
            amount: saved,
            detail: '국어·영어 읽기·정보 해석으로 신선도를 읽어요',
          ),
      ],
    );
  }

  // ── 신뢰도 ──

  (int, List<String>) _onTrade(String portId, String goodId, int value, {int? purchaseBoxes, int tierTrustDelta = 0}) {
    state.trades++;
    if (!_trustOn) {
      state.partners.putIfAbsent(portId, () => <String>{}).add(goodId);
      return (0, const <String>[]);
    }
    final role = sailPort(portId).roleOf(goodId);
    final gain = purchaseBoxes == null
        ? (1 + math.min(3, value ~/ 600).toInt()) * 100
        : _purchaseTrustCents(goodId, purchaseBoxes);
    final applied = _increasePortTrust(portId, gain + tierTrustDelta * 100);
    final hurt = <String>[];
    for (final e in state.partners.entries) {
      if (e.key == portId || !e.value.contains(goodId)) continue;
      if (sailPort(e.key).roleOf(goodId) != role) continue;
      _increasePortTrust(e.key, -100);
      hurt.add(sailPort(e.key).name);
    }
    state.partners.putIfAbsent(portId, () => <String>{}).add(goodId);
    return (purchaseBoxes == null ? gain : applied, hurt);
  }

  // ── 흥정 ──

  double haggleChance(String portId, int tier, {double bonus = 0}) {
    if (!variableUnlocked(SailVariable.haggle)) return 0;
    final t = trustScoreOf(portId);
    final c = switch (tier) {
      5 => 0.45 + t / 200,
      10 => t < 30 ? 0.05 : 0.2 + (t - 30) / 100,
      _ => t < 60 ? 0.03 : 0.15 + (t - 60) / 100,
    };
    final fatigueAdj = _fatigueOn
        ? sailFatigueSuccessAdjustment(state.companionFatigue['negotiator'] ?? 0)
        : 0.0;
    final extra = (_brandOn ? brandGrade.haggleBonus : 0) + bonus + fatigueAdj;
    return (c + extra).clamp(0.03, 0.95).toDouble();
  }

  /// 흥정 필요 신뢰도.
  static int haggleNeed(int tier) => switch (tier) { 5 => 0, 10 => 30, _ => 60 };

  /// [bonus]: 행운의 나침반 같은 아이템 보정(성공률 덧셈).
  SailHaggleState haggle(String portId, int tier, int nowMs, {double bonus = 0}) {
    if (_seasonClosedAt(nowMs)) {
      return SailHaggleState(portId: portId, tier: tier,
          status: SailHaggleStatus.locked, untilDay: dayAt(nowMs),
          chance: 0, message: _seasonClosedResult.message);
    }
    if (!variableUnlocked(SailVariable.haggle)) {
      return state.haggle = SailHaggleState(
        portId: portId,
        tier: tier,
        status: SailHaggleStatus.locked,
        untilDay: dayAt(nowMs),
        chance: 0,
        message: lockedMessage(SailVariable.haggle),
      );
    }
    final day = dayAt(nowMs);
    final lock = state.haggleLocks[portId];
    if (lock != null && lock > day) {
      return state.haggle = SailHaggleState(
        portId: portId,
        tier: tier,
        status: SailHaggleStatus.locked,
        untilDay: lock,
        chance: 0,
        message: '오늘은 더 흥정하지 않겠대요. 하루 뒤에 다시 와요.',
      );
    }
    final chance = haggleChance(portId, tier, bonus: bonus);
    final r = sailRand(state.seed, [sailHash(portId), day.floor(), state.haggleTries, tier]);
    state.haggleTries++;
    if (r < chance) {
      state.haggle = SailHaggleState(
        portId: portId,
        tier: tier,
        status: SailHaggleStatus.success,
        untilDay: day + 1,
        chance: chance,
        message: '좋아요, 이번 거래는 $tier% 깎아 줄게요!',
      );
      _feed(nowMs, '${sailPort(portId).name}에서 $tier% 흥정에 성공했어요.', 1);
    } else {
      _increasePortTrust(portId, -300);
      state.haggleLocks[portId] = day + 1;
      state.haggle = SailHaggleState(
        portId: portId,
        tier: tier,
        status: SailHaggleStatus.refused,
        untilDay: day + 1,
        chance: chance,
        message: _trustOn
            ? '그건 너무 무리예요! 신뢰도가 3 떨어지고 오늘은 흥정할 수 없어요.'
            : '그건 너무 무리예요! 오늘은 흥정할 수 없어요.',
      );
      _feed(nowMs, '${sailPort(portId).name}에서 $tier% 흥정이 거절됐어요${_trustOn ? '(신뢰도 -3)' : ''}.', 2);
    }
    return state.haggle;
  }

  int _takeDiscount(String portId, double day) {
    final h = state.haggle;
    if (h.portId == portId && h.status == SailHaggleStatus.success && h.untilDay >= day) {
      state.haggle = SailHaggleState.none;
      return h.tier;
    }
    return 0;
  }

  /// 지금 쓸 수 있는 흥정 할인율(없으면 0).
  int pendingDiscount(String portId, int nowMs) {
    final h = state.haggle;
    return h.portId == portId && h.status == SailHaggleStatus.success && h.untilDay >= dayAt(nowMs) ? h.tier : 0;
  }

  // ── 사고팔기 ──

  ({int total, int discounted, int tier}) previewTrade(String portId, String goodId, int qty, bool buying, int nowMs) {
    final day = dayAt(nowMs);
    final r = sailTradeTotal(
      seed: state.seed,
      portId: portId,
      goodId: goodId,
      gameDay: day,
      startPressure: state.cell(portId, goodId).pressureAt(day),
      qty: qty,
      buying: buying,
      conflict: _cf(portId, goodId, day),
      sellMul: _sellMul,
      seasonOn: _seasonOn,
      newsOn: _newsOn,
      pressureOn: _pressureOn,
    );
    final tier = variableUnlocked(SailVariable.haggle) ? pendingDiscount(portId, nowMs) : 0;
    final discounted =
        buying ? _crewBuy((r.total * (100 - tier) / 100).round()) : _crewSell((r.total * (100 + tier) / 100).round());
    return (total: r.total, discounted: discounted, tier: tier);
  }

  String? _tradeBlock(String portId) {
    if (state.ended) return '시즌이 끝났어요. 리포트를 확인해요.';
    if (!state.posts.contains(portId)) return '아직 상관이 없는 항구예요. 배나 카라반이 한 번 도착하면 거래할 수 있어요.';
    return null;
  }

  /// One-crate comparison, not an actual booking or a guarantee at arrival.
  SailEstimate? compareTownPrice(String port, String dest, String good, int nowMs) {
    final ships = shipsAt(port);
    final local = quote(port, good, nowMs);
    if (ships.isEmpty || local.buy == null || quote(dest, good, nowMs).sell == null) return null;
    final routes = sailRoutesBetween(port, dest).where((r) => r.kind == SailRouteKind.sea);
    if (routes.isEmpty) return null;
    final ship = ships.first;
    final sim = _clone();
    sim.state.warehouses.putIfAbsent(port, () => {})[good] = SailLot(1, local.buy!);
    return sim.estimate(SailPlan(origin: port, dest: dest, routeId: routes.first.id, shipId: ship.id,
      cargo: {good: 1}, crew: SailCrew(sailors: sailShipType(ship.typeId).minCrew)), nowMs);
  }

  SailTradeResult buyTownBook(String port, String id, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final book = sailTownBook(id);
    if (port != 'lisbon' || book == null) {
      return const SailTradeResult(ok: false, message: '이곳에서는 그 책을 구할 수 없어요.');
    }
    if (state.ended) return const SailTradeResult(ok: false, message: '시즌이 끝났어요.');
    if (state.townBooks.contains(id)) {
      return const SailTradeResult(ok: false, message: '이미 소지품에 있는 책이에요.');
    }
    if (state.gold < book.price) return const SailTradeResult(ok: false, message: '책값이 모자라요.');
    state.gold -= book.price;
    state.townBooks.add(id);
    _feed(nowMs, '《${book.title}》을 소지품에 넣었어요.', 0);
    return SailTradeResult(ok: true, total: book.price, message: '《${book.title}》을 소지품에 넣었어요.');
  }

  int _townLinePrice(int cost, int extraDiscount) =>
      math.max(1, (cost * (100 - extraDiscount) / 100).round());

  SailTownCartPrice previewTownCart(String port, String id, Map<String, int> items, int nowMs, {bool earnedDiscount = false}) {
    final shop = sailTownShop(port, id);
    final block = _seasonClosedAt(nowMs) ? _seasonClosedResult.message : _tradeBlock(port);
    if (shop == null || block != null || items.isEmpty ||
        items.entries.any((line) => !shop.goods.contains(line.key) || line.value <= 0 || line.value > 50)) {
      return (subtotal: 0, paid: 0, boxes: 0, error: block ?? '상품과 상자 수를 확인해 주세요.');
    }
    int subtotal = 0, paid = 0, boxes = 0;
    bool first = true;
    for (final line in items.entries) {
      final q = previewTrade(port, line.key, line.value, true, nowMs);
      final picked = first ? q.discounted : _crewBuy(q.total);
      subtotal += picked;
      paid += _townLinePrice(picked, earnedDiscount ? 10 : 0);
      boxes += line.value;
      first = false;
    }
    return (subtotal: subtotal, paid: paid, boxes: boxes,
        error: paid > state.gold ? '두캇이 모자라요. ${sailFmt(paid)}두캇이 필요해요.' : null);
  }

  bool lockTownAnswer(String port, String shopId, int order, int? answer) {
    final shop = sailTownShop(port, shopId);
    if (shop == null || _tradeBlock(port) != null ||
        (state.merchantOrders[shopId] ?? 0) != order ||
        state.merchantAnswers.containsKey(shopId)) return false;
    final question = sailTownQuestion(shop, order, state.seed);
    if (question == null ||
        (answer != null && (answer < 0 || answer >= question.options.length))) {
      return false;
    }
    state.merchantAnswers[shopId] = answer ?? -1;
    return true;
  }

  SailTradeResult checkoutTownCart(
    String port, String shopId, Map<String, int> items, int nowMs, {
    required int expectedOrder,
    required int expectedPaid,
    int? answer,
  }) {
    final shop = sailTownShop(port, shopId);
    final order = state.merchantOrders[shopId] ?? 0;
    if (shop == null || order != expectedOrder) {
      return const SailTradeResult(ok: false, message: '거래가 바뀌었어요. 장바구니에서 다시 확인해 주세요.');
    }
    final question = sailTownQuestion(shop, order, state.seed);
    final locked = state.merchantAnswers[shopId];
    final correct = question != null && (locked ?? answer) == question.correct;
    final preview = previewTownCart(port, shopId, items, nowMs, earnedDiscount: correct);
    if (preview.error != null) return SailTradeResult(ok: false, message: preview.error!);
    if (preview.paid != expectedPaid) {
      return const SailTradeResult(ok: false, message: '시세가 바뀌었어요. 새 금액을 확인해 주세요.');
    }
    // All lines succeed on the clone or nothing changes on the live save.
    final sim = _clone();
    for (final line in items.entries) {
      final result = sim.buy(port, line.key, line.value, nowMs, merchantDiscount: correct ? 10 : 0);
      if (!result.ok) return result;
    }
    if (state.gold - sim.state.gold != preview.paid) {
      return const SailTradeResult(ok: false, message: '결제 금액이 달라졌어요. 다시 확인해 주세요.');
    }
    final purchaseCents = items.entries.fold<int>(0,
        (sum, line) => sum + _purchaseTrustCents(line.key, line.value));
    final applied = _increaseTrust(sim.state.merchantTrust, shopId,
        purchaseCents + (correct ? 200 : 0));
    sim.state.merchantOrders[shopId] = order + 1;
    sim.state.merchantAnswers.remove(shopId);
    state = sim.state;
    return SailTradeResult(ok: true, total: preview.paid, qty: preview.boxes,
        trustGain: applied / 100, discountPct: correct ? 10 : 0,
        message: '${shop.merchant}에게서 ${preview.boxes}상자를 샀어요.');
  }


  SailTradeResult buy(String portId, String goodId, int qty, int nowMs, {int merchantDiscount = 0}) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final block = _tradeBlock(portId);
    if (block != null) return SailTradeResult(ok: false, message: block);
    if (qty <= 0) return const SailTradeResult(ok: false, message: '몇 상자를 살지 정해요.');
    final day = dayAt(nowMs);
    final pv = previewTrade(portId, goodId, qty, true, nowMs);
    final planned = merchantDiscount == 0 ? pv.discounted : _townLinePrice(pv.discounted, merchantDiscount);
    if (planned > state.gold) {
      return SailTradeResult(ok: false, message: '두캇이 모자라요. ${sailFmt(planned)}두캇이 필요해요.');
    }
    final r = sailTradeTotal(
      seed: state.seed,
      portId: portId,
      goodId: goodId,
      gameDay: day,
      startPressure: state.cell(portId, goodId).pressureAt(day),
      qty: qty,
      buying: true,
      conflict: _cf(portId, goodId, day),
      seasonOn: _seasonOn,
      newsOn: _newsOn,
      pressureOn: _pressureOn,
    );
    final tier = variableUnlocked(SailVariable.haggle) ? _takeDiscount(portId, day) : 0;
    final beforeCrew = (r.total * (100 - tier) / 100).round();
    final basePaid = _crewBuy(beforeCrew);
    final paid = merchantDiscount == 0 ? basePaid : _townLinePrice(basePaid, merchantDiscount);
    state.gold -= paid;
    if (_pressureOn) {
      state.market.putIfAbsent(portId, () => {})[goodId] = SailMarketCell(r.endPressure, day);
    }
    final wh = state.warehouses.putIfAbsent(portId, () => {});
    final lot = wh.putIfAbsent(goodId, () => SailLot(0, 0));
    lot.qty += qty;
    lot.cost += paid;
    final (gain, hurt) = _onTrade(portId, goodId, paid, purchaseBoxes: qty);
    onboardComplete(0);
    _feed(nowMs, '${sailPort(portId).name}에서 ${sailGood(goodId).name} $qty상자를 ${sailFmt(paid)}두캇에 샀어요.', 0);
    return SailTradeResult(
      ok: true,
      message: '${sailGood(goodId).name} $qty상자를 샀어요.',
      total: paid,
      qty: qty,
      discountPct: tier,
      trustGain: gain / 100,
      rivalsHurt: hurt,
      contributions: [
        if (companionHired('negotiator') && beforeCrew - basePaid != 0)
          SailContribution(
            companionId: 'negotiator',
            label: '매입가 절약',
            amount: beforeCrew - basePaid,
            detail: _fatigueOn && (state.companionFatigue['negotiator'] ?? 0) >= 50
                ? '피로도 때문에 절약 폭이 줄었어요'
                : '',
          ),
      ],
    );
  }

  SailTradeResult sell(String portId, String goodId, int qty, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final block = _tradeBlock(portId);
    if (block != null) return SailTradeResult(ok: false, message: block);
    final lot = state.lot(portId, goodId);
    if (qty <= 0 || lot.qty < qty) return const SailTradeResult(ok: false, message: '창고에 그만큼 없어요.');
    final day = dayAt(nowMs);
    final r = sailTradeTotal(
      seed: state.seed,
      portId: portId,
      goodId: goodId,
      gameDay: day,
      startPressure: state.cell(portId, goodId).pressureAt(day),
      qty: qty,
      buying: false,
      conflict: _cf(portId, goodId, day),
      sellMul: _sellMul,
      seasonOn: _seasonOn,
      newsOn: _newsOn,
      pressureOn: _pressureOn,
    );
    final tier = variableUnlocked(SailVariable.haggle) ? _takeDiscount(portId, day) : 0;
    final beforeCrew = (r.total * (100 + tier) / 100).round();
    final got = _crewSell(beforeCrew);
    final costOut = lot.take(qty).cost;
    state.gold += got;
    _recordTradeNet(got - costOut, nowMs);
    if (_pressureOn) {
      state.market.putIfAbsent(portId, () => {})[goodId] = SailMarketCell(r.endPressure, day);
    }
    final (gain, hurt) = _onTrade(portId, goodId, got);
    _feed(nowMs, '${sailPort(portId).name}에서 ${sailGood(goodId).name} $qty상자를 ${sailFmt(got)}두캇에 팔았어요(이윤 ${sailFmt(got - costOut)}).',
        got >= costOut ? 1 : 2);
    return SailTradeResult(
      ok: true,
      message: '${sailGood(goodId).name} $qty상자를 팔았어요.',
      total: got,
      qty: qty,
      discountPct: tier,
      realizedProfit: got - costOut,
      trustGain: gain ~/ 100,
      rivalsHurt: hurt,
      contributions: [
        if (companionHired('accountant') && got - beforeCrew != 0)
          SailContribution(
            companionId: 'accountant',
            label: '판매 대금 보너스 · 손익분기 확인',
            amount: got - beforeCrew,
          ),
      ],
    );
  }

  // ── 조선소 ──

  static double shipyardMul(String portId) => portId == 'venice' ? 0.9 : 1.0;

  int shipPriceAt(String portId, String typeId) => (sailShipType(typeId).price * shipyardMul(portId)).round();

  SailTradeResult buyShip(String portId, String typeId, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final block = _tradeBlock(portId);
    if (block != null) return SailTradeResult(ok: false, message: block);
    if (state.ships.isNotEmpty && !variableUnlocked(SailVariable.multipleShips)) {
      return SailTradeResult(ok: false, message: lockedMessage(SailVariable.multipleShips));
    }
    if (state.ships.length >= kSailMaxShips) {
      return const SailTradeResult(ok: false, message: '선단은 다섯 척까지예요.');
    }
    final price = shipPriceAt(portId, typeId);
    if (state.gold < price) return SailTradeResult(ok: false, message: '두캇이 모자라요. ${sailFmt(price)}두캇이 필요해요.');
    final used = {for (final s in state.ships) s.name};
    final name = kSailShipNames.firstWhere((n) => !used.contains(n), orElse: () => '모페 ${state.nextId}호');
    state.gold -= price;
    state.ships.add(SailShip(id: 's${state.nextId++}', typeId: typeId, name: name, portId: portId));
    if (state.ships.length > 1) _markUsed(SailVariable.multipleShips);
    _feed(nowMs, '${sailPort(portId).name} 조선소에서 ${sailShipType(typeId).name} \'$name\'을(를) 샀어요(-${sailFmt(price)}두캇).', 1);
    return SailTradeResult(ok: true, message: '${sailShipType(typeId).name} \'$name\'이(가) 선단에 들어왔어요!', total: price);
  }

  SailTradeResult sellShip(String shipId, int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    final s = shipById(shipId);
    if (s == null || s.portId == null) return const SailTradeResult(ok: false, message: '항구에 정박한 배만 팔 수 있어요.');
    if (state.ships.length <= 1) return const SailTradeResult(ok: false, message: '마지막 배는 팔 수 없어요.');
    final got = (sailShipType(s.typeId).price * kSailShipResale).round();
    state.ships.remove(s);
    state.gold += got;
    _feed(nowMs, '\'${s.name}\'을(를) ${sailFmt(got)}두캇에 팔았어요.', 0);
    return SailTradeResult(ok: true, message: '\'${s.name}\'을(를) 팔았어요.', total: got);
  }

  // ── 항해 계획 ──

  SailTransport transportFor(SailPlan plan) {
    final s = shipById(plan.shipId);
    return s == null ? SailTransport.caravanSpec : SailTransport.ship(s);
  }

  List<SailRouteOption> routeOptions(String from, String to, SailCrew crew, String? shipId, int nowMs,
      {Set<SailItemKind> items = const {}}) {
    final day = dayAt(nowMs).floor();
    final ship = shipById(shipId);
    final news = newsAt(nowMs);
    final out = <SailRouteOption>[];
    for (final r in sailRoutesBetween(from, to)) {
      final caravanLocked =
          r.kind == SailRouteKind.land && !variableUnlocked(SailVariable.caravan);
      final t = r.kind == SailRouteKind.land
          ? SailTransport.caravanSpec
          : (ship == null ? null : SailTransport.ship(ship));
      final usable = t != null && !caravanLocked;
      final spec = t ?? SailTransport.ship(SailShip(id: '-', typeId: 'sloop', name: '-'));
      final mods = voyageMods(r, items, dayAt(nowMs), from: from, shipId: shipId);
      final base = _modDays(sailBaseDays(r, spec, crew), mods);
      final wind = _windOn && r.kind == SailRouteKind.sea
          ? sailWindForRoute(r, from,
              season: seasonAt(nowMs), seed: state.seed, day: dayAt(nowMs))
          : null;
      final raidScale = sailRaidRiskScale(level);
      final regions = <SailRegion>[];
      for (final g in r.regionsFrom(from)) {
        if (!regions.contains(g)) regions.add(g);
      }
      out.add(SailRouteOption(
        route: r,
        baseDays: base,
        plannedDays: sailPlannedDays(base),
        raidChance: raidScale == 0
            ? 0
            : (sailRaidChance(r, crew, spec, news, raidScale: raidScale) *
                        mods.raidMul +
                    mods.raidAdd)
                .clamp(0.0, 0.95)
                .toDouble(),
        defendChance: sailDefendChance(crew, spec, bonus: _defendBonus(shipId)),
        lossRate: sailRaidLossRate(crew, spec, cap: sailRaidLossCap(level)),
        customsChance: sailCustomsChance(r, news,
            customsOn: variableUnlocked(SailVariable.governmentTax) &&
                variableUnlocked(SailVariable.caravan),
            patrolMul: mods.customsMul),
        forecast: [
          for (final g in regions)
            for (var d = 0; d < 3; d++)
              SailForecastCell(
                  g,
                  d,
                  sailForecastAt(state.seed, g, day + d, crew.navigators,
                      stormExposure: r.stormExposure,
                      weatherRiskOn: _weatherOn,
                      newsOn: _newsOn)),
        ],
        accuracy: _weatherOn ? sailForecastAccuracy(crew.navigators) : 1.0,
        usable: usable,
        reason: caravanLocked
            ? lockedMessage(SailVariable.caravan)
            : (usable ? '' : '이 항구에 정박한 배가 있어야 바닷길로 갈 수 있어요.'),
        conflictNote: mods.conflict == null ? '' : mods.notes.firstWhere(
          (note) => note.contains('분쟁 해역 우회') || note.contains('분쟁 인근 항로'),
          orElse: () => ''),
        detour: mods.detour,
        windLabel: wind?.label ?? '',
        windNote: wind?.note ?? '',
        forecastReliability: sailWindForecastReliability(
          navigatorEffectiveStat: companionEffectiveStat('navigator'),
          crewNavigators: crew.navigators,
        ),
        weatherOn: _weatherOn,
        governmentNote: mods.governmentNote,
        patrolStrength: mods.patrolStrength,
        pirateActivityMul: mods.raidMul,
      ));
    }
    return out;
  }

  int _cargoCost(String portId, Map<String, int> cargo) {
    var sum = 0;
    for (final e in cargo.entries) {
      final lot = state.lot(portId, e.key);
      if (lot.qty == 0 || e.value <= 0) continue;
      sum += (lot.cost * e.value / lot.qty).round();
    }
    return sum;
  }

  /// 라시드 기여와 선원 피로도를 반영한 방어 확률 보정.
  double _defendBonus(String? shipId) {
    var bonus = effectiveCrewPerks.stat('guard') * 0.01;
    if (_fatigueOn && shipId != null) {
      bonus += sailFatigueSuccessAdjustment(state.crewFatigue[shipId] ?? 0);
    }
    return bonus;
  }

  /// 출항 계획의 동료 기여 스냅샷(금액·시간·확률 분리).
  List<SailContribution> departureContributions(SailPlan plan, int nowMs) {
    final route = sailRoute(plan.routeId);
    final t = transportFor(plan);
    final rawBase = sailBaseDays(route, t, plan.crew);
    final perks = effectiveCrewPerks;
    final out = <SailContribution>[];
    if (companionHired('navigator') && perks.stat('navigator') > 0) {
      final saved = rawBase - rawBase * perks.daysMul;
      out.add(SailContribution(
        companionId: 'navigator',
        label: _windOn ? '항로·바람 판독으로 항해 단축' : '항로 판단으로 항해 단축',
        timeDaysSaved: saved,
        detail: _windOn
            ? '바람 예보 신뢰도 ${(sailWindForecastReliability(navigatorEffectiveStat: perks.stat('navigator'), crewNavigators: plan.crew.navigators) * 100).round()}%'
            : '',
      ));
    }
    if (companionHired('guard') && sailRaidRiskScale(level) > 0) {
      final news = newsAt(nowMs);
      final withGuard = sailRaidChance(route, plan.crew, t, news,
          raidScale: sailRaidRiskScale(level));
      final without = sailRaidChance(route, plan.crew, t, news,
          raidScale: sailRaidRiskScale(level));
      // 라시드는 voyageMods의 raidAdd로 반영돼요. 여기서는 그 감소폭을 보여 줘요.
      final cut = math.min(without, perks.raidCut);
      if (cut > 0) {
        out.add(SailContribution(
          companionId: 'guard',
          label: '습격 확률 감소',
          probabilityDelta: -cut,
          detail: '기대 손실도 함께 줄어요(현재 습격 확률 ${(math.max(0, withGuard - cut) * 100).round()}%)',
        ));
      }
    }
    if (companionHired('sailor') && _weatherOn && perks.stormMul < 1) {
      out.add(SailContribution(
        companionId: 'sailor',
        label: '폭풍 화물 피해 감소',
        probabilityDelta: -(1 - perks.stormMul),
        detail: plan.crates > t.capacity * 0.9 ? '과적재에 가까워요. 적재량을 확인해요.' : '적재 상태 확인',
      ));
    }
    if (companionHired('secretary')) {
      out.add(SailContribution(
        companionId: 'secretary',
        label: '정보 품질 ${(perks.violetInfoQuality * 100).round()}%',
        detail: crewPerks.violetTier == 'A'
            ? '뉴스·분쟁 선행 확인 가능'
            : crewPerks.violetTier == 'B'
                ? '소문 신선도·가격 범위 판독'
                : '소문 값 할인',
      ));
    }
    if (companionHired('negotiator')) {
      final cargoCost = _cargoCost(plan.origin, plan.cargo);
      final saved = cargoCost - _crewBuy(cargoCost);
      if (saved != 0) {
        out.add(SailContribution(
            companionId: 'negotiator', label: '화물 매입가 절약(원가 기준)', amount: saved));
      }
    }
    if (companionHired('accountant')) {
      var revenue = 0;
      for (final e in plan.cargo.entries) {
        final q = quote(plan.dest, e.key, nowMs);
        if (q.sell != null) revenue += q.sell! * e.value;
      }
      final bonus = _crewSell(revenue) - revenue;
      if (bonus != 0) {
        out.add(SailContribution(
            companionId: 'accountant', label: '예상 판매 대금 보너스', amount: bonus));
      }
    }
    return out;
  }

  /// 첫 왕복(해상 출항 1·2번째) 튜토리얼 현실 시간 배속.
  /// 게임 일·비용은 그대로 두고 첫 출항 3분 30초, 두 번째 5분 30초로 압축해요.
  /// 세 번째 출항부터는 평소 비동기 시간이에요.
  double tutorialTimeScale(SailPlan plan, double actualDays) {
    final route = sailRoute(plan.routeId);
    if (route.kind != SailRouteKind.sea) return 1.0;
    if (state.seaDepartures >= 2) return 1.0;
    if (state.onboardStep < 0) return 1.0; // 예전 저장·안내 없음
    final normalMinutes = actualDays * kSailMsPerGameDay / 60000;
    final targetMinutes = state.seaDepartures == 0 ? 3.5 : 5.5;
    if (normalMinutes <= targetMinutes) return 1.0;
    return (targetMinutes / normalMinutes).clamp(0.02, 1.0).toDouble();
  }

  /// 메인 화면 기회 카드: 오늘의 기회·핵심 위험·동료 기여·바로 출항.
  SailOpportunityCard opportunityCard(String portId, int nowMs) {
    final ships = shipsAt(portId);
    final cargo = <String, int>{
      for (final e in (state.warehouses[portId] ?? const <String, SailLot>{}).entries)
        if (e.value.qty > 0) e.key: e.value.qty,
    };
    final crates = cargo.values.fold(0, (a, b) => a + b);
    final capacity = ships.isEmpty ? 0 : sailShipType(ships.first.typeId).capacity;
    final base = SailPlan(
      origin: portId,
      dest: portId,
      routeId: '',
      shipId: ships.isEmpty ? null : ships.first.id,
      cargo: cargo,
      crew: SailCrew(
          sailors: ships.isEmpty ? 0 : sailShipType(ships.first.typeId).minCrew),
    );
    SailVoyageAdviceOption? best;
    try {
      best = adviseVoyage(base, nowMs).best;
    } catch (_) {
      best = null;
    }
    if (best == null) {
      return SailOpportunityCard(
        dest: '',
        headline: '오늘의 기회를 찾는 중이에요',
        netLow: null,
        netHigh: null,
        perDay: null,
        riskLabel: '위험 낮음',
        infoLabel: level < 2 ? '핵심 무역 판단만 열려 있어요' : '소문·뉴스로 시세를 확인해요',
        cargoLabel: '화물 $crates상자 · 적재량 $capacity상자',
        companionChips: const [],
        warning: ships.isEmpty ? '이 항구에 정박한 배가 없어요.' : '',
        canLaunch: false,
      );
    }
    final plan = _planFor(base, best.dest, best.option.route);
    final est = estimate(plan, nowMs);
    final net = best.riskAdjustedNet ?? best.net;
    final spread = net == null
        ? null
        : math.max(30, (net.abs() * 0.15 * (1 - effectiveCrewPerks.violetInfoQuality * 0.5)).round());
    final warnings = <String>[
      if (_fatigueOn)
        for (final id in state.hiredCompanions)
          if ((state.companionFatigue[id] ?? 0) >= 70)
            sailFatigueAdvice(sailCompanionName(id), state.companionFatigue[id]!),
      if (best.option.windNote.isNotEmpty &&
          best.option.windLabel.contains('역풍'))
        best.option.windNote,
      if (best.option.raidChance >= 0.15)
        '습격 확률 ${(best.option.raidChance * 100).round()}% · 호위병을 확인해요.',
      if (best.option.governmentNote.isNotEmpty)
        best.option.governmentNote,
    ];
    return SailOpportunityCard(
      dest: best.dest,
      headline: '${sailPort(portId).name} → ${sailPort(best.dest).name} 기회',
      netLow: net == null ? null : net - spread!,
      netHigh: net == null ? null : net + spread!,
      perDay: net == null || best.option.baseDays <= 0
          ? null
          : (net / best.option.baseDays).round(),
      riskLabel: '위험 ${best.option.riskLevel.label}',
      infoLabel: effectiveCrewPerks.violetInfoQuality > 0
          ? '바이올렛 정보 품질 ${(effectiveCrewPerks.violetInfoQuality * 100).round()}%'
          : (level < 2 ? '소문 시세 · 신선도는 Lv2부터' : '소문·뉴스 확인'),
      cargoLabel: '화물 $crates상자 · 적재량 $capacity상자',
      companionChips: [
        for (final c in est.contributions.take(3)) c.displayText,
      ],
      warning: warnings.isEmpty ? '' : warnings.first,
      canLaunch: est.ok && crates > 0,
    );
  }

  List<String> validate(SailPlan plan, {int? nowMs}) {
    final errs = <String>[];
    if (_seasonClosedAt(nowMs ?? state.lastSeenMs)) errs.add('시즌이 끝났어요.');
    SailRoute? route;
    for (final r in kSailRoutes) {
      if (r.id == plan.routeId) route = r;
    }
    if (route == null || !route.connects(plan.origin, plan.dest)) {
      errs.add('이 두 항구를 잇는 길이 아니에요.');
      return errs;
    }
    if (route.kind == SailRouteKind.land &&
        !variableUnlocked(SailVariable.caravan)) {
      errs.add(lockedMessage(SailVariable.caravan));
    }
    if (plan.insured && !variableUnlocked(SailVariable.insurance)) {
      errs.add(lockedMessage(SailVariable.insurance));
    }
    if (plan.insured && plan.crates == 0) {
      errs.add('보험은 화물이 있을 때만 가입할 수 있어요.');
    }
    final t = transportFor(plan);
    final ship = shipById(plan.shipId);
    if (route.kind == SailRouteKind.sea) {
      if (ship == null) errs.add('바닷길은 배가 있어야 해요.');
      if (ship != null && ship.portId != plan.origin) errs.add('그 배는 지금 ${sailPort(plan.origin).name}에 없어요.');
    } else if (ship != null) {
      errs.add('육로는 카라반으로만 갈 수 있어요.');
    }
    final c = plan.crew;
    if (!t.caravan) {
      if (c.sailors < t.minCrew) errs.add('선원이 모자라요. 최소 ${t.minCrew}명이 있어야 출항할 수 있어요.');
      if (c.persons > t.maxCrew + t.maxGuards + kSailMaxNavigators) errs.add('배에 사람을 너무 많이 태웠어요.');
      if (c.sailors > t.maxCrew) errs.add('선원은 최대 ${t.maxCrew}명이에요.');
    } else if (c.sailors > 0) {
      errs.add('카라반에는 선원이 필요 없어요.');
    }
    if (c.navigators > kSailMaxNavigators) errs.add('항해사는 최대 $kSailMaxNavigators명이에요.');
    if (c.guards > t.maxGuards) errs.add('호위병은 최대 ${t.maxGuards}명이에요.');
    if (plan.marginDays < 0 || plan.marginDays > 3) errs.add('보급품 여유는 0~3일이에요.');
    for (final e in plan.cargo.entries) {
      if (e.value < 0) errs.add('화물 수량이 이상해요.');
      if (e.value > state.lot(plan.origin, e.key).qty) {
        errs.add('${sailPort(plan.origin).name} 창고에 ${sailGood(e.key).name}이(가) 모자라요.');
      }
    }
    if (plan.crates > t.capacity) errs.add('적재량(${t.capacity}상자)을 넘었어요.');
    final base = _modDays(sailBaseDays(route, t, c),
        voyageMods(route, plan.items, dayAt(nowMs ?? state.lastSeenMs), from: plan.origin, shipId: plan.shipId));
    final pre = _freeDeparturesFor(route) > 0
        ? 0
        : sailPrepaid(t, c, sailPlannedDays(base), plan.marginDays);
    final premium = insurancePremiumFor(plan);
    if (pre + premium > state.gold) {
      errs.add('출발 비용(고용 수수료+보급품${premium > 0 ? '+보험료' : ''}) ${sailFmt(pre + premium)}두캇이 모자라요.');
    }
    return errs;
  }

  /// 첫 해상 출항 세 번에 적용하는 정착 지원(육로 제외).
  int _freeDeparturesFor(SailRoute route) => route.kind == SailRouteKind.sea
      ? math.max(0, 3 - state.seaDepartures)
      : 0;

  /// 출발 전 예상 정산서.
  SailEstimate estimate(SailPlan plan, int nowMs) {
    final errors = validate(plan, nowMs: nowMs);
    SailRoute? found;
    for (final r in kSailRoutes) {
      if (r.id == plan.routeId) found = r;
    }
    if (found == null) {
      return SailEstimate(
        ledger: const SailLedger(costs: [], revenues: []),
        errors: errors,
        prepaid: 0,
        plannedDays: 0,
        baseDays: 0,
        revenueKnown: false,
      );
    }
    final route = found;
    final t = transportFor(plan);
    final mods = voyageMods(route, plan.items, dayAt(nowMs), from: plan.origin, shipId: plan.shipId);
    final base = _modDays(sailBaseDays(route, t, plan.crew), mods);
    final planned = sailPlannedDays(base);
    final freeRemaining = _freeDeparturesFor(route);
    final cargo = {for (final e in plan.cargo.entries) if (e.value > 0) e.key: e.value};
    final cargoCostTotal = _cargoCost(plan.origin, cargo);
    final premium = plan.insured ? sailInsurancePremium(cargoCostTotal) : 0;
    final costs = [
      ...sailCostLines(
        taxMul: mods.taxMul,
        dest: plan.dest,
        route: route,
        t: t,
        crew: plan.crew,
        cargo: cargo,
        cargoCostTotal: cargoCostTotal,
        billedDays: planned,
        prepaidDays: planned + plan.marginDays,
        includeCargo: plan.autoSell,
        freeDeparture: freeRemaining > 0,
        tollOn: variableUnlocked(SailVariable.caravan),
      ),
      if (premium > 0)
        SailLedgerLine('insurance', '화물 보험료', premium,
            '화물 가치 ${sailFmt(cargoCostTotal)}두캇 × 5.5% · 습격·폭풍 손실의 65% 보상'),
    ];
    var known = plan.autoSell;
    final revenues = <SailLedgerLine>[];
    if (plan.autoSell) {
      for (final e in cargo.entries) {
        final q = quote(plan.dest, e.key, nowMs);
        if (q.sell == null) {
          known = false;
          continue;
        }
        revenues.add(SailLedgerLine('sale', '예상 판매: ${sailGood(e.key).name}', q.sell! * e.value,
            '${sailFmt(q.sell!)}두캇 × ${e.value}상자'));
      }
    }
    final ledger = SailLedger(costs: costs, revenues: revenues);
    final scale = tutorialTimeScale(plan, base);
    final spread = math.max(
        30, (ledger.net.abs() * 0.15 * (1 - effectiveCrewPerks.violetInfoQuality * 0.5)).round());
    return SailEstimate(
      ledger: ledger,
      errors: errors,
      prepaid: (freeRemaining > 0 ? 0 : sailPrepaid(t, plan.crew, planned, plan.marginDays)) + premium,
      insurancePremium: premium,
      freeDeparturesRemaining: freeRemaining,
      plannedDays: planned,
      baseDays: base,
      revenueKnown: known && cargo.isNotEmpty,
      contributions: departureContributions(plan, nowMs),
      netLow: known && cargo.isNotEmpty ? ledger.net - spread : null,
      netHigh: known && cargo.isNotEmpty ? ledger.net + spread : null,
      windNote: _windOn && route.kind == SailRouteKind.sea
          ? sailWindForRoute(route, plan.origin,
                  season: seasonAt(nowMs), seed: state.seed, day: dayAt(nowMs))
              .note
          : '',
      tutorialMinutes:
          scale < 1 ? (base * kSailMsPerGameDay * scale / 60000).round() : null,
      governmentNote: mods.governmentNote,
    );
  }

  /// 「예상 순이익 맞히기」 보기 4개(정답 1 + 흔한 실수 3).
  List<SailQuizChoice> quizChoices(SailEstimate est) {
    final l = est.ledger;
    final net = l.net;
    final cands = <SailQuizChoice>[
      SailQuizChoice(net, true, '수입에서 모든 비용을 뺐어요.'),
      SailQuizChoice(net + l.costOf('wages'), false, '급여를 빼는 걸 잊었어요.'),
      SailQuizChoice(l.totalRevenue - l.costOf('cargo'), false, '화물 원가만 빼고 운송 비용을 빠뜨렸어요.'),
      SailQuizChoice(l.totalRevenue, false, '판매액(매출)을 그대로 이익으로 착각했어요.'),
      SailQuizChoice(net + l.costOf('tax') + l.costOf('supplies'), false, '입항세와 보급품을 빠뜨렸어요.'),
      SailQuizChoice(net - l.costOf('wages'), false, '급여를 두 번 뺐어요.'),
      SailQuizChoice(net + 100, false, '덧셈을 한 군데 틀렸어요.'),
    ];
    final seen = <int>{};
    final pick = <SailQuizChoice>[];
    for (final c in cands) {
      if (seen.add(c.value)) pick.add(c);
      if (pick.length == 4) break;
    }
    // 결정론적 섞기
    final r = sailRand(state.seed, [state.nextId, net, 77]);
    final shift = (r * pick.length).floor();
    return [for (var i = 0; i < pick.length; i++) pick[(i + shift) % pick.length]];
  }

  SailLaunchResult launch(SailPlan plan, int nowMs, {int? quizAnswer, int? quizNetAtQuestion}) {
    if (_seasonClosedAt(nowMs)) return SailLaunchResult(error: _seasonClosedResult.message);
    _advanceFatigueClock(nowMs);
    final errs = validate(plan, nowMs: nowMs);
    if (errs.isNotEmpty) return SailLaunchResult(error: errs.first);
    final est = estimate(plan, nowMs);
    final route = sailRoute(plan.routeId);
    final t = transportFor(plan);
    final cargo = {for (final e in plan.cargo.entries) if (e.value > 0) e.key: e.value};
    final cargoCost = <String, int>{};
    for (final e in cargo.entries) {
      final lot = state.lot(plan.origin, e.key);
      cargoCost[e.key] = lot.take(e.value).cost;
    }
    final id = 'v${state.nextId++}';
    final day = dayAt(nowMs);
    final mods = voyageMods(route, plan.items, day, from: plan.origin, shipId: plan.shipId);
    final script = sailSimulateVoyage(
      daysMul: mods.daysMul,
      raidAdd: mods.raidAdd,
      damageMul: mods.damageMul,
      stormDamageMul: effectiveCrewPerks.stormMul,
      weatherOn: _weatherOn,
      newsOn: _newsOn,
      raidScale: sailRaidRiskScale(level),
      raidLossCap: sailRaidLossCap(level),
      customsOn: variableUnlocked(SailVariable.governmentTax) &&
          variableUnlocked(SailVariable.caravan),
      defendBonus: _defendBonus(plan.shipId),
      raidMul: mods.raidMul,
      customsMul: mods.customsMul,
      encounterMode: level >= 2,
      seed: state.seed,
      voyageId: '${state.seasonNo}-$id',
      route: route,
      from: plan.origin,
      to: plan.dest,
      launchDay: day,
      launchMs: nowMs,
      t: t,
      crew: plan.crew,
      cargo: cargo,
      cargoCostTotal: cargoCost.values.fold(0, (a, b) => a + b),
      marginDays: plan.marginDays,
    );
    bool? quiz;
    if (quizAnswer != null && est.revenueKnown &&
        (quizNetAtQuestion == null || quizNetAtQuestion == est.ledger.net)) {
      quiz = quizAnswer == est.ledger.net;
      state.quizTried++;
      if (quiz) {
        state.quizRight++;
        _increasePortTrust(plan.dest, 200);
        _increasePortTrust(plan.origin, 100);
      }
    }
    state.gold -= est.prepaid;
    final ship = shipById(plan.shipId);
    ship?.portId = null;
    final timeScale = tutorialTimeScale(plan, script.actualDays);
    final arriveMs =
        nowMs + (script.actualDays * kSailMsPerGameDay * timeScale).round();
    // 도착 뒤 하루 안에 다시 떠나면 빠른 재출항으로 피로도가 더 쌓여요.
    final lastArrival = state.voyages
        .where((v) => v.settlement != null)
        .fold<int>(0, (a, v) => math.max(a, v.arriveMs));
    final quickTurnaround = _fatigueOn &&
        lastArrival > 0 &&
        nowMs - lastArrival < kSailMsPerGameDay;
    final scaledEvents = timeScale == 1.0
        ? script.events
        : [
            for (final e in script.events)
              SailVoyageEvent(
                id: e.id,
                type: e.type,
                dayOffset: e.dayOffset,
                atMs: nowMs + ((e.atMs - nowMs) * timeScale).round(),
                weather: e.weather,
                lost: e.lost,
                amount: e.amount,
                delayDays: e.delayDays,
                text: e.text,
              ),
          ];
    // Patch 4B: 습격 판정이 나면 조우를 만들어 항해에 저장해요.
    // 탐지 시각에 멈춰 선택·전투를 하고, 결과는 도착 정산 전에
    // 반영돼요. Lv1은 해적이 없어요.
    SailPirateEncounter? encounter;
    if (script.encounterAtProgress != null &&
        script.encounterDayOffset != null) {
      encounter = sailCreateEncounter(
        voyageId: id,
        level: level,
        routeKind: route.kind,
        routeRisk: route.raidRisk,
        patrolMul: mods.raidMul,
        cargoValue: cargoCost.values.fold(0, (a, b) => a + b),
        cargoCrates: cargo.values.fold(0, (a, b) => a + b),
        detectedAtMs: nowMs +
            (script.encounterDayOffset! * kSailMsPerGameDay * timeScale)
                .round(),
        detectedDayOffset: script.encounterDayOffset!,
        detectedProgress: script.encounterAtProgress!,
        seed: state.seed,
        party: battlePartyMembers(),
        guards: plan.crew.guards,
        shipDefense: t.defense,
        shieldItem: plan.items.contains(SailItemKind.shield),
        firstEncounter: state.pirateEncountersResolved == 0,
        winsByGroup: state.pirateWinsByGroup,
        seasonBountySoFar: state.seasonBountyTotal,
        regionKey: route.id,
      );
    }
    final v = SailVoyage(
      id: id,
      shipId: plan.shipId,
      origin: plan.origin,
      dest: plan.dest,
      routeId: plan.routeId,
      cargo: cargo,
      cargoCost: cargoCost,
      crew: plan.crew,
      marginDays: plan.marginDays,
      autoSell: plan.autoSell,
      launchMs: nowMs,
      arriveMs: arriveMs,
      baseDays: script.baseDays,
      plannedDays: script.plannedDays,
      actualDays: script.actualDays,
      keyframes: script.keyframes,
      dayWeather: script.dayWeather,
      dayRegion: script.dayRegion,
      events: scaledEvents,
      estimate: est.ledger,
      prepaid: est.prepaid,
      freeDeparture: est.freeDeparturesRemaining > 0,
      quizCorrect: quiz,
      items: [for (final k in SailItemKind.values) if (plan.items.contains(k) && k != SailItemKind.compass) k],
      taxMul: mods.taxMul,
      conflictNote: mods.notes.join(' · '),
      contributions: est.contributions,
      windNote: est.windNote,
      timeScale: timeScale,
      quickTurnaround: quickTurnaround,
      insured: plan.insured,
      insurancePremium: est.insurancePremium,
      governmentNote: mods.governmentNote,
      patrolMul: mods.raidMul,
      govTaxMul: mods.govTaxFactor,
      encounter: encounter,
      fatigueAtLaunch: {
        for (final id in state.hiredCompanions)
          if ((state.companionFatigue[id] ?? 0) > 0) id: state.companionFatigue[id]!,
        if (plan.shipId != null && (state.crewFatigue[plan.shipId] ?? 0) > 0)
          plan.shipId!: state.crewFatigue[plan.shipId]!,
      },
    );
    state.voyages.add(v);
    if (plan.insured) _markUsed(SailVariable.insurance);
    if (mods.governmentNote.isNotEmpty) {
      _markUsed(SailVariable.governmentTax);
      _markUsed(SailVariable.governmentPatrol);
      final gov = governmentEventAtDay(day);
      if (gov?.kind == SailGovernmentEventKind.rebellion) {
        _markUsed(SailVariable.rebellion);
      }
    }
    if (v.isCaravan) _markUsed(SailVariable.caravan);
    if (state.ships.length > 1) _markUsed(SailVariable.multipleShips);
    if (_newsOn && newsAt(nowMs) != null) _markUsed(SailVariable.news);
    if (!v.isCaravan) state.seaDepartures++;
    onboardComplete(2, jump: true);
    _feed(
        nowMs,
        '${t.label}이(가) ${sailPort(plan.origin).name} → ${sailPort(plan.dest).name} (${route.name})로 떠났어요.'
        '${timeScale < 1 ? ' 첫 왕복 튜토리얼이라 현실 시간은 약 ${(script.actualDays * kSailMsPerGameDay * timeScale / 60000).round()}분으로 압축돼요. 이후 항해는 평소 비동기 시간이에요.' : ''}',
        0);
    return SailLaunchResult(voyage: v, quizCorrect: quiz);
  }

  // ── 진행·정산 ──

  SailVoyageView view(SailVoyage v, int nowMs) {
    final pauseMs = v.encounter?.appliedPauseMs ?? 0;
    final dayOff =
        (nowMs - v.launchMs - pauseMs) / (kSailMsPerGameDay * v.timeScale);
    final pending = v.encounterPending &&
        nowMs >= (v.encounter?.detectedAtMs ?? 0);
    final settled =
        v.settlement != null || (nowMs >= v.arriveMs && !pending);
    final progress = pending
        ? (v.encounter?.detectedProgress ?? 0)
        : settled
            ? 1.0
            : sailProgressAt(v.keyframes, dayOff).clamp(0.0, 1.0);
    final route = sailRoute(v.routeId);
    final path = route.pathFrom(v.origin);
    final pt = sailPointOnPath(path, progress);
    final idx = v.dayWeather.isEmpty ? 0 : dayOff.floor().clamp(0, v.dayWeather.length - 1);
    return SailVoyageView(
      voyage: v,
      progress: progress,
      x: pt.x,
      y: pt.y,
      headingRad: pt.heading,
      region: v.dayRegion.isEmpty ? route.regions.first : v.dayRegion[idx],
      weather: v.dayWeather.isEmpty ? SailWeather.clear : v.dayWeather[idx],
      revealed: [
        for (final e in v.events)
          if (e.atMs <= nowMs &&
              (!pending || e.atMs <= (v.encounter?.detectedAtMs ?? nowMs)))
            e
      ],
      remainingMs: math.max(0, v.arriveMs - nowMs),
      path: path,
      kind: route.kind,
    );
  }

  Map<String, int> remainingCargo(SailVoyage v) {
    final m = Map<String, int>.from(v.cargo);
    for (final e in v.events) {
      e.lost.forEach((k, n) => m[k] = (m[k] ?? 0) - n);
    }
    m.removeWhere((k, n) => n <= 0);
    return m;
  }

  /// 전투로 잃은 화물의 원가(정산 분리 표시용).
  int _battleLossValue(SailVoyage v) {
    var value = 0;
    for (final e in v.events) {
      if (!e.id.startsWith('battle-result-')) continue;
      e.lost.forEach((good, n) {
        final totalQty = v.cargo[good] ?? 0;
        if (totalQty > 0 && n > 0) {
          value += ((v.cargoCost[good] ?? 0) * n / totalQty).round();
        }
      });
    }
    return value;
  }

  SailSettlement _settle(SailVoyage v) {
    final at = v.arriveMs;
    final day = dayAt(at);
    final route = sailRoute(v.routeId);
    final ship = shipById(v.shipId);
    final t = ship == null ? SailTransport.caravanSpec : SailTransport.ship(ship);
    int sumType(SailVoyageEventType ty) =>
        v.events.where((e) => e.type == ty).fold(0, (a, e) => a + e.amount);
    final remaining = remainingCargo(v);
    final lost = <String, int>{};
    for (final e in v.events) {
      e.lost.forEach((k, n) => lost[k] = (lost[k] ?? 0) + n);
    }
    final cargoCostTotal = v.cargoCost.values.fold(0, (a, b) => a + b);
    final billed = math.max(1, v.actualDays.ceil());
    final costs = sailCostLines(
      dest: v.dest,
      route: route,
      t: t,
      crew: v.crew,
      cargo: v.cargo,
      cargoCostTotal: cargoCostTotal,
      billedDays: billed,
      prepaidDays: v.plannedDays + v.marginDays,
      includeCargo: v.autoSell,
      freeDeparture: v.freeDeparture,
      emergency: sumType(SailVoyageEventType.emergencySupplies),
      customs: sumType(SailVoyageEventType.customsCheck),
      bonus: sumType(SailVoyageEventType.guardsRepelled),
      taxMul: v.taxMul,
      tollOn: variableUnlocked(SailVariable.caravan),
    );
    if (v.insured && v.insurancePremium > 0) {
      costs.add(SailLedgerLine('insurance', '화물 보험료', v.insurancePremium,
          '화물 가치의 5.5% · 습격·폭풍 손실의 65% 보상'));
    }
    // Patch 4B: 협상금은 전투 비용, 현상금은 전투 수입으로 분리해요.
    final enc = v.encounter;
    if (enc != null && enc.moneyPaid > 0) {
      costs.add(SailLedgerLine('pirateNegotiation', '해적 협상금',
          enc.moneyPaid, '큰 해적과 협상해 안전하게 지나간 돈이에요'));
    }
    final revenues = <SailLedgerLine>[];
    final settleContributions = <SailContribution>[...v.contributions];
    final reasons = <String>[for (final e in v.events) if (e.severity >= 1 && e.type != SailVoyageEventType.depart) e.text];
    if (v.windNote.isNotEmpty) reasons.add('바람: ${v.windNote}');
    if (v.governmentNote.isNotEmpty) {
      reasons.add('정부 세율·순찰: ${v.governmentNote}');
    }
    final sold = <String, int>{};
    state.posts.add(v.dest);
    if (v.autoSell) {
      for (final e in remaining.entries) {
        final r = sailTradeTotal(
          seed: state.seed,
          portId: v.dest,
          goodId: e.key,
          gameDay: day,
          startPressure: state.cell(v.dest, e.key).pressureAt(day),
          qty: e.value,
          buying: false,
          conflict: _cf(v.dest, e.key, day),
          sellMul: _sellMul,
          seasonOn: _seasonOn,
          newsOn: _newsOn,
          pressureOn: _pressureOn,
        );
        if (_pressureOn) {
          state.market.putIfAbsent(v.dest, () => {})[e.key] =
              SailMarketCell(r.endPressure, day);
        }
        final total = _crewSell(r.total);
        if (companionHired('accountant') && total - r.total != 0) {
          settleContributions.add(SailContribution(
            companionId: 'accountant',
            label: '정산 판매 대금 보너스 (${sailGood(e.key).name})',
            amount: total - r.total,
          ));
        }
        revenues.add(SailLedgerLine('sale', '판매: ${sailGood(e.key).name}', total,
            '${e.value}상자 (평균 ${sailFmt((total / e.value).round())}두캇)'));
        sold[e.key] = e.value;
        _onTrade(v.dest, e.key, total);
      }
    }
    // 옛 저장의 푹 쉰 선원 보너스(rb)는 읽어 제거만 하고 돈은 지급하지 않아요.
    final legacyRestPct = state.restBonus.remove(v.id) ?? 0;
    if (legacyRestPct > 0) {
      reasons.add('오래 쉬었다고 받는 현금 보너스는 폐지되어 지급되지 않았어요. 휴식은 피로도를 회복하는 역할만 해요.');
    }
    // 보험 보상: 해적·산적 습격과 폭풍으로 잃은 화물의 원가만 검증해요.
    // 관세·세금·가격 하락·양도는 보상하지 않아요.
    var insuranceVerifiedLoss = 0;
    if (v.insured) {
      for (final e in v.events) {
        if (!sailInsuranceCovers(e.type)) continue;
        // 양도·협상·도주는 보험 보상 대상이 아니에요(Patch 4B).
        if (e.id.startsWith('battle-result-') &&
            enc != null &&
            enc.outcome != SailBattleOutcome.defeated) {
          continue;
        }
        e.lost.forEach((good, n) {
          final totalQty = v.cargo[good] ?? 0;
          if (totalQty > 0 && n > 0) {
            insuranceVerifiedLoss +=
                ((v.cargoCost[good] ?? 0) * n / totalQty).round();
          }
        });
      }
    }
    final insurancePayout = v.insured ? sailInsurancePayout(insuranceVerifiedLoss) : 0;
    if (insurancePayout > 0) {
      revenues.add(SailLedgerLine('insurancePayout', '보험 보상', insurancePayout,
          '검증된 습격·폭풍 손실 ${sailFmt(insuranceVerifiedLoss)}두캇 × 65%'));
      reasons.add(
          '보험 보상 ${sailFmt(insurancePayout)}두캇을 받았어요(검증된 습격·폭풍 손실의 65%). 관세·세금·가격 하락은 보상 대상이 아니에요.');
    } else if (v.insured) {
      reasons.add('보험에 가입했지만 보상 대상인 습격·폭풍 손실이 없어 보상은 없어요.');
    }
    if (enc != null && enc.bounty > 0) {
      revenues.add(SailLedgerLine('bounty', '현상금', enc.bounty,
          '화물 가치 기준 · 반복 승리 시 감소 · 시즌 상한 적용'));
    }
    if (enc != null && enc.resolved) {
      reasons.add(
          '전투 결과(${enc.outcome!.label}): ${enc.resultText} 무역 손익과 전투 손실·현상금은 따로 계산해요.');
    }
    final ledger = SailLedger(costs: costs, revenues: revenues);
    final cargoLine = ledger.costOf('cargo');
    final transportCost = ledger.totalCost - cargoLine;
    // 보험료·협상금은 매몰 비용이라 창고 원가에 얹지 않아요.
    final freightCost = transportCost -
        (v.insured ? v.insurancePremium : 0) -
        (enc?.moneyPaid ?? 0);
    // 원가는 살 때, 선불(수수료·보급품)은 출발 때 이미 냈어요.
    state.gold += ledger.totalRevenue - (transportCost - v.prepaid);
    if (!v.autoSell && remaining.isNotEmpty) {
      final crates = remaining.values.fold(0, (a, b) => a + b);
      final wh = state.warehouses.putIfAbsent(v.dest, () => {});
      var allocated = 0;
      final keys = remaining.keys.toList();
      for (var i = 0; i < keys.length; i++) {
        final k = keys[i];
        final q = remaining[k]!;
        final base = ((v.cargoCost[k] ?? 0) * q / (v.cargo[k] ?? q)).round();
        final share = i == keys.length - 1 ? freightCost - allocated : (freightCost * q / crates).round();
        allocated += share;
        final lot = wh.putIfAbsent(k, () => SailLot(0, 0));
        lot.qty += q;
        lot.cost += base + share;
        lot.freight += share;
      }
      reasons.add('화물을 ${sailPort(v.dest).name} 창고에 넣었어요. 운송비 ${sailFmt(freightCost)}두캇이 화물 원가에 더해졌어요.');
    }
    ship?.portId = v.dest;
    final emergency = _coverNegativeGold(at);
    if (emergency > 0) {
      reasons.add('두캇이 모자라 부족분 ${sailFmt(emergency)}두캇을 긴급 대출로 바꿨어요. 빌린 돈은 판매 수입이 아니에요.');
    }
    _increasePortTrust(v.dest, 100);
    _applyVoyageFatigue(v, reasons);
    final s = SailSettlement(
      voyageId: v.id,
      arriveMs: at,
      ledger: ledger,
      sold: sold,
      lost: lost,
      reasons: reasons,
      autoSold: v.autoSell,
      contributions: settleContributions,
      insurancePremium: v.insured ? v.insurancePremium : 0,
      insuranceVerifiedLoss: insuranceVerifiedLoss,
      insurancePayout: insurancePayout,
      battleOutcome: enc?.outcome?.label ?? '',
      battleCargoLossValue: enc == null
          ? 0
          : _battleLossValue(v),
      bounty: enc?.bounty ?? 0,
      negotiationPaid: enc?.moneyPaid ?? 0,
      surrenderValue:
          enc?.outcome == SailBattleOutcome.surrendered ? _battleLossValue(v) : 0,
    );
    v.settlement = s;
    // 이미 판매/입고한 화물을 운송 중 자산으로 중복 계산하지 않아요.
    reasons.addAll(resolveInsolvency(at));
    onboardComplete(3, jump: true);
    if (v.crates > 0) {
      state.voyageProgress = state.voyageProgress.recordSettledVoyage();
    }
    _recordTradeNet(sailSettledTradeNet(v, s), at);
    final label = ship == null ? '카라반' : '${sailShipType(ship.typeId).name} \'${ship.name}\'';
    _feed(
      at,
      v.autoSell
          ? '$label이(가) ${sailPort(v.dest).name}에 도착! 순이익 ${s.net >= 0 ? '+' : ''}${sailFmt(s.net)}두캇'
          : '$label이(가) ${sailPort(v.dest).name}에 도착해 화물을 창고에 넣었어요.',
      s.net >= 0 ? 1 : 3,
    );
    return s;
  }

  /// 항해 정산 때 피로도 누적(Lv2부터). Lv1에서는 중립이라 쌓이지 않아요.
  void _applyVoyageFatigue(SailVoyage v, List<String> reasons) {
    if (!_fatigueOn) return;
    final badDays = v.dayWeather.where((w) => w.isBad).length.toDouble();
    // 조우 전투 피로도는 결과 반영 때 따로 쌓았어요. 옛 습격만 세요.
    final pirates = v.encounter != null
        ? 0
        : v.events
            .where((e) =>
                e.type == SailVoyageEventType.pirateAttack ||
                e.type == SailVoyageEventType.banditAttack)
            .length;
    final emergency = v.events.any(
        (e) => e.type == SailVoyageEventType.emergencySupplies);
    final route = sailRoute(v.routeId);
    final t = v.shipId == null
        ? SailTransport.caravanSpec
        : SailTransport.ship(shipById(v.shipId) ??
            SailShip(id: '-', typeId: 'sloop', name: '-'));
    final overloaded = v.crates > t.capacity * 0.9;
    double after(double current) => sailFatigueAfterVoyage(
          current,
          voyageDays: v.actualDays,
          badWeatherDays: badDays,
          pirateEncounters: pirates,
          supplyShortageDays: emergency ? 1 : 0,
          overloaded: overloaded,
          quickTurnaround: v.quickTurnaround,
        );
    for (final id in state.hiredCompanions) {
      final next = after(state.companionFatigue[id] ?? 0);
      if (next > 0) {
        state.companionFatigue[id] = next;
      } else {
        state.companionFatigue.remove(id);
      }
    }
    if (v.shipId != null) {
      final next = after(state.crewFatigue[v.shipId!] ?? 0);
      if (next > 0) {
        state.crewFatigue[v.shipId!] = next;
      } else {
        state.crewFatigue.remove(v.shipId);
      }
      if (next >= 50) {
        reasons.add(
            '선원 피로도가 ${next.round()}까지 쌓였어요. 항구에 정박하거나 숙소에서 쉬면 정상 성능으로 회복해요(보너스는 없어요).');
      }
    }
    final tired = [
      for (final id in state.hiredCompanions)
        if ((state.companionFatigue[id] ?? 0) >= 70)
          sailFatigueAdvice(sailCompanionName(id), state.companionFatigue[id]!),
    ];
    reasons.addAll(tired);
    // route 변수는 과적재 판단 맥락용으로 남겨 둬요.
    assert(route.id == v.routeId);
  }

  /// 정박 시간만큼 피로도 회복. 항해 중인 배의 선원과, 항해가 진행
  /// 중일 때의 동료는 회복하지 않아요. 숙소 휴식 기간에는 더 빨라요.
  /// 회복은 정상 성능(100%)까지만이에요.
  void _recoverFatigueSegment(int fromMs, int toMs) {
    if (!_fatigueOn || toMs <= fromMs) return;
    final days = (toMs - fromMs) / kSailMsPerGameDay;
    final lodging = state.lodgingRestUntilDay >= dayAt(toMs);
    final active = [
      for (final v in state.voyages)
        if (v.settlement == null && v.launchMs <= fromMs && v.arriveMs > fromMs) v,
    ];
    if (active.isEmpty) {
      for (final id in state.companionFatigue.keys.toList()) {
        final next = sailFatigueAfterRest(state.companionFatigue[id]!,
            restDays: days, lodging: lodging);
        if (next > 0) {
          state.companionFatigue[id] = next;
        } else {
          state.companionFatigue.remove(id);
        }
      }
    }
    final sailingShips = {for (final v in active) v.shipId};
    for (final shipId in state.crewFatigue.keys.toList()) {
      if (sailingShips.contains(shipId)) continue;
      final next = sailFatigueAfterRest(state.crewFatigue[shipId]!,
          restDays: days, lodging: lodging);
      if (next > 0) {
        state.crewFatigue[shipId] = next;
      } else {
        state.crewFatigue.remove(shipId);
      }
    }
  }

  /// 마지막 계산 시각부터 [nowMs]까지, 출항·도착 경계를 나눠 회복해요.
  /// 항해 기간에는 회복하지 않고, 도착 뒤 정박 기간만 회복해요.
  /// [settleDue]가 있으면 도착 경계에서 정산까지 함께 해요(sync용).
  List<SailSettlement> _advanceFatigueClock(int nowMs,
      {bool settleDue = false}) {
    final settled = <SailSettlement>[];
    if (nowMs <= state.fatigueClockMs) {
      if (settleDue) {
        final due = [
          for (final v in activeVoyages)
            if (v.arriveMs <= nowMs && !v.encounterPending) v
        ]..sort((a, b) => a.arriveMs.compareTo(b.arriveMs));
        settled.addAll([for (final v in due) _settle(v)]);
      }
      return settled;
    }
    final lodgingEnd = state.seasonStartMs +
        (state.lodgingRestUntilDay * kSailMsPerGameDay).round();
    final boundaries = <int>{
      if (lodgingEnd > state.fatigueClockMs && lodgingEnd < nowMs) lodgingEnd,
      for (final v in state.voyages)
        if (v.settlement == null &&
            v.launchMs > state.fatigueClockMs &&
            v.launchMs < nowMs)
          v.launchMs,
      if (settleDue)
        for (final v in activeVoyages)
          if (v.arriveMs > state.fatigueClockMs && v.arriveMs <= nowMs)
            v.arriveMs,
    }.toList()
      ..sort();
    var cursor = state.fatigueClockMs;
    for (final b in boundaries) {
      _recoverFatigueSegment(cursor, b);
      cursor = b;
      if (settleDue) {
        final due = [
          for (final v in activeVoyages)
            if (v.arriveMs == b && !v.encounterPending) v
        ];
        settled.addAll([for (final v in due) _settle(v)]);
      }
    }
    _recoverFatigueSegment(cursor, nowMs);
    state.fatigueClockMs = nowMs;
    if (settleDue) {
      // 경계보다 먼저 도착해 있던 항해(옛 저장 등)도 정산해요.
      final due = [
        for (final v in activeVoyages)
          if (v.arriveMs <= nowMs && !v.encounterPending) v
      ]..sort((a, b) => a.arriveMs.compareTo(b.arriveMs));
      settled.addAll([for (final v in due) _settle(v)]);
    }
    return settled;
  }

  /// 숙소에서 쉬어요(게임 1일 동안 회복 속도 2배 이상). 돈 보너스는 없고
  /// 정상 성능으로 돌아오는 회복만 해요.
  SailTradeResult restAtLodging(int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    if (!_fatigueOn) {
      return SailTradeResult(ok: false, message: lockedMessage(SailVariable.fatigue));
    }
    if (activeVoyages.isNotEmpty) {
      return const SailTradeResult(
          ok: false, message: '항해 중에는 숙소에서 쉴 수 없어요. 도착한 뒤 쉬어요.');
    }
    _advanceFatigueClock(nowMs);
    state.lodgingRestUntilDay = dayAt(nowMs) + 1;
    _feed(nowMs, '숙소에서 쉬기로 했어요. 하루 동안 피로도가 빠르게 회복돼요(정상 성능까지만).', 1);
    return const SailTradeResult(
        ok: true, message: '숙소에서 쉬어요. 피로도가 빠르게 회복돼요.');
  }

  /// 순자산 기준 레벨 평가. 이미 열린 레벨은 다시 잠그지 않아요.
  List<String> _evaluateLevels(int nowMs) {
    final messages = <String>[];
    var guard = 0;
    while (guard++ < 4) {
      final before = state.voyageProgress;
      final after = before.evaluateLevelClear(netAssetsAt(nowMs));
      if (identical(after, before) ||
          (after.level == before.level &&
              after.level4Cleared == before.level4Cleared)) {
        break;
      }
      state.voyageProgress = after;
      // 로컬 개방 즉시 기록을 남겨요. 공식 확정은 서버 검증 뒤예요.
      final cleared = before.level;
      final record = SailLevelRecord(
        attemptId: sailLevelAttemptId(
          clearedLevel: cleared,
          seasonNo: state.seasonNo,
          settledVoyages: before.settledVoyagesInLevel,
          netAssets: netAssetsAt(nowMs),
          createdMs: nowMs,
        ),
        clearedLevel: cleared,
        unlockedLevel: after.level,
        rulesVersion: kSailLevelRulesVersion,
        levelProfit: before.levelProfit(netAssetsAt(nowMs)) ?? 0,
        netAssets: netAssetsAt(nowMs),
        debt: state.debt,
        settledVoyages: before.settledVoyagesInLevel,
        usedVariables: before.usedVariables.toList()..sort(),
        createdMs: nowMs,
      );
      if (!state.levelRecords.any((r) => r.attemptId == record.attemptId)) {
        state.levelRecords.add(record);
      }
      final msg = after.level4Cleared && !before.level4Cleared
          ? '항해 Lv 4 클리어! 공식 기록 확인을 기다려요.'
          : '순자산 기준 달성! 항해 Lv ${after.level}를 열었어요. 새 변수: '
              '${sailLevelRule(after.level).newVariables.map(sailVariableLabel).join(' · ')}';
      messages.add(msg);
      _feed(nowMs, msg, 1);
    }
    return messages;
  }

  /// 서버 검증 결과 반영(제출 자체는 이후 패치의 서버 연동이 맡아요).
  /// 로컬 개방은 되돌리지 않고, 공식 기록 상태만 바꿔요.
  bool applyServerVerdict(String attemptId, {required bool verified}) {
    final i = state.levelRecords.indexWhere((r) => r.attemptId == attemptId);
    if (i < 0) return false;
    state.levelRecords[i] = state.levelRecords[i].copyWith(
        status: verified
            ? SailLevelRecordStatus.verified
            : SailLevelRecordStatus.rejected);
    state.voyageProgress = state.voyageProgress
        .copyWith(serverStatus: verified ? 'verified' : 'rejected');
    return true;
  }

  /// 시간을 now까지 흘려요: 드러난 사건·도착 정산·시즌 종료를 돌려줘요.
  SailTickResult sync(int nowMs) {
    if (state.ended) {
      return const SailTickResult(revealed: [], settled: [],
          seasonEnded: false, clockRewound: false);
    }
    var now = nowMs;
    var rewound = false;
    if (now < state.lastSeenMs) {
      rewound = true;
      now = state.lastSeenMs;
    }
    state.clockRewound = rewound;
    // 옛 저장에서 금화가 음수로 남아 있으면 긴급 대출로 전환해요.
    final from = state.lastSeenMs;
    final limit = math.min(now, state.seasonEndMs);
    _coverNegativeGold(limit);
    resolveInsolvency(limit);
    // Patch 4B 조우: 탐지 시각이 지나면 멈춰서 선택을 기다려요.
    // 드러나기 전에 도착 시각까지 시간이 흘렀고 자동전투 태도가
    // 직접 지휘가 아니면, 태도대로 해결하고 정산을 막지 않아요.
    for (final v in activeVoyages) {
      final e = v.encounter;
      if (e == null || e.resolved) continue;
      if (limit >= e.detectedAtMs && limit < v.arriveMs) {
        e.activated = true;
      } else if (limit >= v.arriveMs &&
          !e.activated &&
          state.autoBattleMode != SailAutoBattleMode.manual) {
        e.runAuto(state.autoBattleMode);
        if (e.resolved) _finalizeEncounter(v, v.arriveMs);
      }
    }
    final revealed = <SailRevealed>[];
    for (final v in activeVoyages) {
      final pending = v.encounterPending;
      for (final e in v.events) {
        if (e.atMs > from && e.atMs <= limit) {
          // 조우가 멈춘 동안에는 도착 이벤트를 먼저 드러내지 않아요.
          if (pending && e.atMs > (v.encounter?.detectedAtMs ?? limit)) {
            continue;
          }
          revealed.add(SailRevealed(v, e));
        }
      }
    }
    revealed.sort((a, b) => a.event.atMs.compareTo(b.event.atMs));
    for (final r in revealed) {
      if (r.event.severity >= 2) _feed(r.event.atMs, r.event.text, r.event.severity);
    }
    final settled = _advanceFatigueClock(limit, settleDue: true);
    final levelMessages = _evaluateLevels(limit);
    final started = <SailConflict>[];
    if (_conflictOn && state.conflictsOn && limit > from) {
      final d0 = dayAt(from), d1 = dayAt(limit);
      for (final c in seasonConflicts) {
        if (c.startDay > d0 && c.startDay <= d1) {
          started.add(c);
          _feed(state.seasonStartMs + (c.startDay * kSailMsPerGameDay).round(), c.headline, 2);
        }
      }
    }
    // 정부 사건 시작 적용(Patch 4A): 시작 안내와 민란 신뢰도
    // 변화를 한 번만 적용해요. 이미 끝난 사건은 소급하지 않아요.
    final govStarted = <SailGovernmentEvent>[];
    if (_governmentOn && limit > from) {
      final d1 = dayAt(limit);
      for (final e in seasonGovernmentEvents) {
        if (e.kind == SailGovernmentEventKind.rebellion &&
            !_rebellionOn) {
          continue;
        }
        if (!e.activeAt(d1)) continue;
        if (state.governmentApplied.contains(e.id)) continue;
        state.governmentApplied.add(e.id);
        govStarted.add(e);
        final atMs =
            state.seasonStartMs + (e.startDay * kSailMsPerGameDay).round();
        _feed(atMs > limit ? limit : atMs, e.headline,
            e.kind == SailGovernmentEventKind.rebellion ? 3 : 2);
        if (e.kind == SailGovernmentEventKind.rebellion) {
          final dPort = e.trustDeltaFor(e.portId);
          if (dPort != 0) _increasePortTrust(e.portId, dPort * 100);
          for (final n in e.nearPorts) {
            final d = e.trustDeltaFor(n);
            if (d != 0) _increasePortTrust(n, d * 100);
          }
          _markUsed(SailVariable.rebellion);
        }
        _markUsed(SailVariable.governmentTax);
        _markUsed(SailVariable.governmentPatrol);
        if (_townSignalOn) _markUsed(SailVariable.townInfoSignal);
      }
    }
    var ended = false;
    if (!state.ended && now >= state.seasonEndMs) {
      state.ended = true;
      ended = true;
      _feed(state.seasonEndMs, '시즌이 끝났어요! 시즌 리포트를 확인해요.', 1);
    }
    state.lastSeenMs = limit;
    return SailTickResult(
        revealed: revealed,
        settled: settled,
        seasonEnded: ended,
        clockRewound: rewound,
        conflictsStarted: started,
        levelMessages: levelMessages,
        governmentStarted: govStarted);
  }

  // ── 알림 예약 ──

  SailEngine _clone() => SailEngine(SailState.fromJson(
      jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>))
    ..studyS = Map<String, int>.from(studyS);

  /// 앞으로 울릴 알림 전체(도착 정산 + 하루 1회 선단 보고 + 시즌 종료).
  /// 상태가 바뀔 때마다 다시 계산해서 통째로 바꿔 예약하면 돼요.
  List<SailNotice> projectNotices(int nowMs, {int dailyHour = 20}) {
    final out = <SailNotice>[];
    final sim = _clone();
    final arrivals = [for (final v in sim.activeVoyages) if (v.arriveMs > nowMs && v.arriveMs <= state.seasonEndMs) v]
      ..sort((a, b) => a.arriveMs.compareTo(b.arriveMs));
    final dailyTimes = <int>[];
    if (state.dailyReport) {
      var d = DateTime.fromMillisecondsSinceEpoch(nowMs);
      var t = DateTime(d.year, d.month, d.day, dailyHour);
      if (!t.isAfter(d)) t = DateTime(d.year, d.month, d.day + 1, dailyHour);
      while (t.millisecondsSinceEpoch < state.seasonEndMs && dailyTimes.length < 8) {
        dailyTimes.add(t.millisecondsSinceEpoch);
        t = DateTime(t.year, t.month, t.day + 1, dailyHour);
      }
    }
    final timeline = <(int, int, SailVoyage?)>[
      for (final v in arrivals) (v.arriveMs, 0, v),
      for (final t in dailyTimes) (t, 1, null),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    var dailyIdx = 0;
    var arrivedSinceDaily = 0;
    var netSinceDaily = 0;
    for (final item in timeline) {
      final res = sim.sync(item.$1);
      for (final s in res.settled) {
        final v = sim.state.voyages.firstWhere((x) => x.id == s.voyageId);
        final ship = sim.shipById(v.shipId);
        final label = ship == null ? '카라반' : '${sailShipType(ship.typeId).name} \'${ship.name}\'';
        final worst = v.events.where((e) => e.severity >= 3 || e.type == SailVoyageEventType.guardsRepelled).toList();
        final reason = worst.isEmpty ? '' : ' · ${worst.first.text}';
        arrivedSinceDaily++;
        netSinceDaily += s.net;
        out.add(SailNotice(
          id: sailHash('${state.seasonNo}-${v.id}') & 0x3FFFFFFF,
          atMs: v.arriveMs,
          kind: SailNoticeKind.arrival,
          title: '⚓ $label이(가) ${sailPort(v.dest).name}에 도착했어요!',
          body: s.autoSold
              ? '순이익 ${s.net >= 0 ? '+' : ''}${sailFmt(s.net)}두캇$reason'
              : '화물을 창고에 넣었어요. 정산서를 확인해요.$reason',
        ));
      }
      if (item.$2 == 1) {
        final atSea = sim.activeVoyages.length;
        out.add(SailNotice(
          id: 0x40000000 + dailyIdx,
          atMs: item.$1,
          kind: SailNoticeKind.dailyReport,
          title: '📜 오늘의 선단 보고',
          body: '오늘 도착 $arrivedSinceDaily척 (순이익 ${netSinceDaily >= 0 ? '+' : ''}${sailFmt(netSinceDaily)}두캇) · '
              '항해 중 $atSea척 · 보유 ${sailFmt(sim.state.gold)}두캇',
        ));
        dailyIdx++;
        arrivedSinceDaily = 0;
        netSinceDaily = 0;
      }
    }
    if (state.seasonEndMs > nowMs) {
      out.add(SailNotice(
        id: 0x50000000 + state.seasonNo,
        atMs: state.seasonEndMs,
        kind: SailNoticeKind.seasonEnd,
        title: '🏆 대항해 시즌 ${state.seasonNo} 끝!',
        body: '이번 주 성적표가 나왔어요. 호롱이와 함께 확인해요.',
      ));
    }
    out.sort((a, b) => a.atMs.compareTo(b.atMs));
    return out;
  }

  // ── 시즌 리포트 ──

  SailReport report() {
    final shipValue = _shipValue;
    final goods = goodsValueAt(state.lastSeenMs);
    final total = netAssets;
    final startAssets = state.seasonStartAssets ?? kSailStartAssets;
    final profit = total - startAssets;
    final settled = [for (final v in settledVoyages) v.settlement!];
    SailSettlement? best;
    for (final s in settled) {
      if (s.autoSold && (best == null || s.net > best.net)) best = s;
    }
    final lostCrates = settled.fold<int>(0, (a, s) => a + s.lost.values.fold(0, (x, y) => x + y));
    final emergencies = settledVoyages.where((v) => v.events.any((e) => e.type == SailVoyageEventType.emergencySupplies)).length;
    final raidsLost = settledVoyages
        .where((v) => v.events.any((e) => e.type == SailVoyageEventType.pirateAttack || e.type == SailVoyageEventType.banditAttack))
        .length;
    final grade = sailGradeOf(profit);
    final fb = <String>[
      '이윤은 「수입 − 비용」이에요. 이번 시즌 총자산이 ${sailFmt(startAssets)}두캇에서 ${sailFmt(total)}두캇이 됐으니 순이익은 ${sailFmt(profit)}두캇이에요.',
      if (best != null)
        '가장 잘한 항해는 순이익 ${sailFmt(best.net)}두캇이었어요. 매출 ${sailFmt(best.ledger.totalRevenue)}두캇에서 비용 ${sailFmt(best.ledger.totalCost)}두캇을 뺀 값이에요.',
      if (state.quizTried > 0)
        '예상 순이익 계산을 ${state.quizTried}번 중 ${state.quizRight}번 맞혔어요. ${state.quizRight * 2 >= state.quizTried ? '스스로 계산하는 힘이 대단해요!' : '비용 줄을 하나씩 더해 보면 금방 늘 거예요.'}',
      '한 항구에 같은 물건을 많이 팔면 값이 떨어지고, 많이 사면 값이 올랐죠? 이게 수요·공급의 원리예요.',
      '한 배로 한 길을 고르면 다른 길에서 벌 수 있던 돈은 포기하게 돼요. 이걸 기회비용이라고 해요.',
      if (raidsLost > 0) '습격으로 화물을 잃은 항해가 $raidsLost번 있었어요. 호위병 급여와 잃을 수 있는 화물 값을 비교해 보세요.',
      if (emergencies > 0) '보급품이 모자라 2배 값을 낸 적이 $emergencies번 있었어요. 날씨가 나쁜 계절엔 여유 일수를 늘려 봐요.',
      if (state.debt > 0) '아직 갚지 않은 빚 ${sailFmt(state.debt)}두캇은 총자산에서 빼고 계산했어요. 빌린 돈에는 이자가 붙어요.',
      if (lostCrates > 0 && raidsLost == 0) '폭풍으로 화물 $lostCrates상자를 잃었어요. 항해사는 폭풍 피해를 줄여 줘요.',
    ];
    return SailReport(
      totalAssets: total,
      startAssets: startAssets,
      gold: state.gold,
      shipValue: shipValue,
      goodsValue: goods,
      profit: profit,
      trades: state.trades,
      voyages: settled.length,
      bestVoyage: best,
      trust: {for (final p in kSailPorts) p.id: trustOf(p.id)},
      grade: grade,
      feedback: fb,
      quizRight: state.quizRight,
      quizTried: state.quizTried,
      lostCrates: lostCrates,
      emergencyCount: emergencies,
      debt: state.debt,
    );
  }

  void _recordTradeNet(int change, int nowMs) {
    final before = state.voyageProgress;
    state.voyageProgress = before.record(change, netAssets: netAssetsAt(nowMs));
    if (!before.level2Unlocked && state.voyageProgress.level2Unlocked) {
      _feed(nowMs, '누적 거래 순이익 달성! 항해 Lv 2를 열었어요.', 1);
    }
    // 순자산 기준 평가: 현금만이 아니라 창고 재고·선박·빚까지 반영해요.
    _evaluateLevels(nowMs);
  }

  /// 다음 시즌 시작(최고 기록은 저장소가 따로 지켜요).
  /// 빚은 다음 시즌으로 이월해요. 시즌 말에 빌려 등급을 올리는 악용을
  /// 막기 위해, 이월 빚은 새 시즌 시작 순자산에도 반영돼요.
  void startNextSeason(int nowMs) {
    final progress = state.voyageProgress;
    final seaDepartures = state.seaDepartures;
    final carriedDebt = state.debt;
    final nextSeed = sailHash('${state.seed}-${state.seasonNo + 1}');
    final next = newState(
        seed: nextSeed,
        nowMs: nowMs,
        seasonNo: state.seasonNo + 1,
        conflicts: state.conflictsOn,
        brand: state.brand,
        debt: carriedDebt)
      ..townBooks.addAll(state.townBooks)
      ..lodgingRead.addAll(state.lodgingRead)
      ..hiredCompanions.addAll(state.hiredCompanions)
      ..companionFatigue.addAll(state.companionFatigue)
      ..crewFatigue.addAll(state.crewFatigue)
      ..premiumDemandResidual.addAll(state.premiumDemandResidual)
      ..levelRecords.addAll(state.levelRecords)
      ..bankruptcyCount = state.bankruptcyCount
      ..autoBattleMode = state.autoBattleMode
      ..battlePartyIds = [...state.battlePartyIds]
      ..pirateEncountersResolved = state.pirateEncountersResolved
      ..roleBase = state.roleBase
      // 시즌이 바뀌면 자산이 초기화되므로 레벨 수익 기준점을 새 시즌
      // 시작 순자산으로 다시 잡아요. 열린 레벨과 정산 항해 수는 유지해요.
      ..voyageProgress = progress.rebaseForSeason(kSailStartAssets - carriedDebt)
      ..seaDepartures = seaDepartures
      ..fatigueClockMs = nowMs;
    if (carriedDebt > 0) {
      next.feed.add(SailFeedItem(
          nowMs, '지난 시즌 빚 ${sailFmt(carriedDebt)}두캇이 새 시즌으로 이월됐어요. 시즌 성적에서 빚은 빼고 계산해요.', 2));
    }
    state = next;
  }

  // ── 은행(빚과 이자) ──

  /// 한 번에 빌리는 돈과 이자율, 빚 한도.
  static const int loanUnit = 1000;
  static const int loanInterestPct = 20;
  static const int debtLimit = 3600;

  SailTradeResult borrow(int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    if (!variableUnlocked(SailVariable.loan)) {
      return SailTradeResult(ok: false, message: lockedMessage(SailVariable.loan));
    }
    if (state.ended) return const SailTradeResult(ok: false, message: '시즌이 끝났어요.');
    final owe = loanUnit * (100 + loanInterestPct) ~/ 100;
    if (state.debt + owe > debtLimit) {
      return const SailTradeResult(ok: false, message: '더는 빌릴 수 없어요. 먼저 빚을 갚아요.');
    }
    state.gold += loanUnit;
    state.debt += owe;
    _markUsed(SailVariable.loan);
    _feed(nowMs, '은행에서 ${sailFmt(loanUnit)}두캇을 빌렸어요. 갚을 돈은 이자 $loanInterestPct%를 더한 ${sailFmt(owe)}두캇이에요.', 2);
    return SailTradeResult(ok: true, message: '${sailFmt(loanUnit)}두캇을 빌렸어요(갚을 돈 ${sailFmt(owe)}두캇).', total: loanUnit);
  }

  SailTradeResult repay(int nowMs) {
    if (_seasonClosedAt(nowMs)) return _seasonClosedResult;
    if (state.debt <= 0) return const SailTradeResult(ok: false, message: '갚을 빚이 없어요.');
    final pay = math.min(state.debt, state.gold);
    if (pay <= 0) return const SailTradeResult(ok: false, message: '두캇이 없어요.');
    state.gold -= pay;
    state.debt -= pay;
    _feed(nowMs, '빚 ${sailFmt(pay)}두캇을 갚았어요. 남은 빚 ${sailFmt(state.debt)}두캇.', 1);
    return SailTradeResult(ok: true, message: '빚 ${sailFmt(pay)}두캇을 갚았어요.', total: pay);
  }

  // ── 개발자 도구 ──

  void devWarp(int ms) => state.warpMs += ms;

  /// 가장 먼저 도착할 배를 바로 도착시키기. 돌려준 값은 당긴 시간(ms).
  int devArriveNext(int nowMs) {
    final act = activeVoyages..sort((a, b) => a.arriveMs.compareTo(b.arriveMs));
    if (act.isEmpty) return 0;
    final need = math.max(0, act.first.arriveMs - nowMs);
    state.warpMs += need;
    return need;
  }

  void devAddGold(int n) {
    state.gold += n;
    if (n > 0) {
      state.voyageProgress = state.voyageProgress.recordExternalInjection(n);
    }
  }
}
