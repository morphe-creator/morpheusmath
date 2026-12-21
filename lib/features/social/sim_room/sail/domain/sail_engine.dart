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
  final double? infoAgeDays;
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

  /// 현실 시간으로 걸리는 시간(분, 날씨 제외).
  int get realMinutes => (baseDays * kSailMsPerGameDay / 60000).round();

  /// 한눈에 보는 위험 점수 = 습격 확률(호위병 반영) + 폭풍 노출 가산 + 검문 가산.
  double get riskScore => raidChance + math.max(0.0, route.stormExposure - 1.0) * 0.1 + customsChance * 0.25;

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
  });
  final SailLedger ledger;
  final List<String> errors;
  final int prepaid;
  final int plannedDays;
  final double baseDays;
  final bool revenueKnown;
  final int freeDeparturesRemaining;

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
  });
  final List<SailRevealed> revealed;
  final List<SailSettlement> settled;
  final bool seasonEnded;
  final bool clockRewound;

  /// 이번 동기화 사이에 새로 터진 지역 분쟁.
  final List<SailConflict> conflictsStarted;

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

/// 푹 쉰 선원 보너스: 배가 항구에 [kSailRestFreeHours]시간 넘게 쉬었다 떠나면
/// 1시간마다 [kSailRestPctPerHour]%씩(최대 [kSailRestMaxPct]%) 도착 때 남은 화물 원가만큼 보너스를 받아요.
/// 하루 한두 번만 들어오는 학생도 매시간 들어오는 학생과 수익 차이가 너무 벌어지지 않게 해요.
const int kSailRestFreeHours = 6;
const int kSailRestPctPerHour = 4;
const int kSailRestMaxPct = 72;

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
  SailEngine(this.state);

  SailState state;

  /// 동료 직군 id → 연결 과목의 학습 S등급 개수(저장하지 않아요. 컨트롤러가 학습 기록에서 읽어 넣어요).
  Map<String, int> studyS = const {};

  // ── 숙소 동료(C등급 고용 + 학습 S등급 보너스) ──

  bool companionHired(String id) => state.hiredCompanions.contains(id);

  /// 현재 능력치(고용 전이면 0).
  int companionStat(String id) => companionHired(id) ? sailCompanionStat(studyS[id] ?? 0) : 0;

  /// 고용한 동료들의 능력치 → 실제 게임 계산 보정.
  SailCrewPerks get crewPerks => SailCrewPerks({
        for (final id in state.hiredCompanions)
          if (sailCompanionPerk(id) != null) id: sailCompanionStat(studyS[id] ?? 0),
      });

  /// 동료를 C등급으로 고용해요(두캇). 이미 고용했거나 두캇이 모자라면 실패해요.
  SailTradeResult hireCompanion(String id, int nowMs) {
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

  int _crewBuy(int amount) {
    final p = crewPerks.buyDiscountPermille;
    return p == 0 ? amount : (amount * (1000 - p) / 1000).round();
  }

  int _crewSell(int amount) {
    final p = crewPerks.sellBonusPermille;
    return p == 0 ? amount : (amount * (1000 + p) / 1000).round();
  }

  /// 지금 소문 값(비서 동료가 있으면 깎아 줘요).
  int get rumorFeeNow => math.max(5, rumorFee - crewPerks.rumorCut);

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

  SailNews? newsAt(int nowMs) => sailNewsAt(state.seed, dayAt(nowMs));

  // ── 지역 분쟁 · 브랜드 이미지 ──

  /// 이번 시즌 분쟁 일정(시드·시즌 번호로 결정).
  List<SailConflict> get seasonConflicts => sailConflictsForSeason(state.seed, state.seasonNo);

  /// 그날 진행 중인 분쟁(분쟁 이벤트가 꺼져 있으면 null).
  SailConflict? conflictAtDay(double day) => state.conflictsOn ? sailConflictAt(state.seed, state.seasonNo, day) : null;

  SailConflict? activeConflict(int nowMs) => conflictAtDay(dayAt(nowMs));

  /// 아직 기업 결정을 하지 않은 진행 중 분쟁.
  SailConflict? pendingConflict(int nowMs) {
    if (state.ended) return null;
    final c = activeConflict(nowMs);
    return c != null && !state.conflictChoices.containsKey(c.id) ? c : null;
  }

  SailBrandGrade get brandGrade => sailBrandGrade(state.brand);

  /// 브랜드 이미지 거래 혜택(파는 값 배율).
  double get _sellMul => brandGrade.saleMul;

  double _cf(String port, String good, double day) => conflictAtDay(day)?.priceFactor(port, good) ?? 1.0;

  void _brand(int delta) => state.brand = (state.brand + delta).clamp(0, 100).toInt();

  /// 분쟁 때 기업 결정(인도적 지원 · 전쟁 특수 고가 판매 · 중립·우회 운항).
  SailTradeResult decideConflict(SailConflictChoice choice, int nowMs) {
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
  SailVoyageMods voyageMods(SailRoute route, Set<SailItemKind> items, double day) {
    var daysMul = 1.0, raidAdd = 0.0;
    final notes = <String>[];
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
    final perks = crewPerks;
    if (perks.stat('navigator') > 0) {
      daysMul *= perks.daysMul;
      notes.add('항해사 동료: 항해 시간 −${perks.stat('navigator')}%');
    }
    if (perks.raidCut > 0) {
      raidAdd -= perks.raidCut;
      notes.add('호위 동료: 습격 확률 −${perks.stat('guard')}%p');
    }
    final shield = items.contains(SailItemKind.shield);
    if (shield) notes.add('항해 보호막: 폭풍·해적 피해 −${((1 - kSailShieldDamageMul) * 100).round()}%');
    return SailVoyageMods(
      daysMul: daysMul,
      raidAdd: raidAdd,
      damageMul: shield ? kSailShieldDamageMul : 1.0,
      taxMul: brandGrade.taxMul,
      notes: notes,
      conflict: hit,
      detour: detour,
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
    final day = dayAt(nowMs);
    final cur = state.advisorUntil[a.name] ?? day;
    state.advisorUntil[a.name] = math.max(cur, day) + kSailAdvisorDays;
    _feed(nowMs, '호롱의 구슬 ${a.orbCost}개로 ${a.label}를 고용했어요(게임 ${kSailAdvisorDays.round()}일).', 1);
  }

  /// 회계사 분석: 판매가 4단계 × 차별화 4가지 중 예상 순이익이 가장 큰 조합.
  SailSalePreview? recommendSale(String portId, String goodId, int offered, int nowMs) {
    SailSalePreview? best;
    for (final t in SailPriceTier.values) {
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

  num trustScoreOf(String portId) => state.trust[portId] ?? sailPort(portId).startTrust;

  int _increasePortTrust(String portId, int cents) =>
      _increaseTrust(state.trust, portId, cents, initial: sailPort(portId).startTrust);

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
    final hint = eff.hint.isEmpty ? '' : '${season.label}: ${eff.hint}';
    if (state.posts.contains(portId)) {
      final p = state.cell(portId, goodId).pressureAt(day);
      final cf = _cf(portId, goodId, day);
      return SailQuote(
        goodId: goodId,
        buy: sailBuyUnit(state.seed, portId, goodId, day, p, conflict: cf),
        sell: sailSellUnit(state.seed, portId, goodId, day, p, conflict: cf, sellMul: _sellMul),
        role: role,
        parts: sailPriceParts(state.seed, portId, goodId, day, p, conflict: cf),
        seasonHint: hint,
        known: true,
      );
    }
    final r = state.rumors[portId];
    return SailQuote(
      goodId: goodId,
      buy: r?.buy[goodId],
      sell: r?.sell[goodId],
      role: role,
      parts: null,
      seasonHint: hint,
      known: false,
      infoAgeDays: r == null ? null : day - r.day,
    );
  }

  List<SailQuote> quotes(String portId, int nowMs) => [for (final g in kSailGoods) quote(portId, g.id, nowMs)];

  /// 다른 항구 시세 소문 사기(20두캇).
  static const int rumorFee = 20;

  // ── 판매가 결정 & 차별화 전략 ──

  String _heatKey(String portId, String goodId) => '$portId|$goodId';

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
    final parts = sailPriceParts(state.seed, portId, goodId, day, pressure, conflict: cf);
    final marketUnit = sailSellUnit(state.seed, portId, goodId, day, pressure, conflict: cf, sellMul: _sellMul);
    final listUnit = math.max(1, (marketUnit * (100 + tier.pct) / 100).round());
    final isDemand = sailPort(portId).roleOf(goodId) == SailGoodRole.consumer;
    final surge = parts.season >= 1.1;
    final trust = trustOf(portId);
    final heat = tier.isPremium ? _heatCount(portId, goodId, day) : 0;
    final effDiff = tier.isPremium ? diff : SailDiffStrategy.none;
    final rp = sailSaleRate(
      tier: tier,
      diff: effDiff,
      trust: trust,
      isDemand: isDemand,
      seasonSurge: surge,
      heatCount: heat,
      brandBonus: tier.isPremium ? brandGrade.premiumBonus : 0,
    );
    final sold = sailSoldQty(offered, rp.rate);
    final fee = sailPackagingFee(marketUnit);
    final diffCost = effDiff == SailDiffStrategy.packaging ? fee * offered : 0;
    var rev = 0;
    var p = pressure;
    final depth = sailGood(goodId).depth;
    for (var i = 0; i < sold; i++) {
      final m = sailSellUnit(state.seed, portId, goodId, day, p, conflict: cf, sellMul: _sellMul);
      rev += math.max(1, (m * (100 + tier.pct) / 100).round());
      p -= 1 / depth;
    }
    final haggle = sold > 0 ? pendingDiscount(portId, nowMs) : 0;
    final revenue = (rev * (100 + haggle) / 100).round();
    final costOfSold = lot.qty > 0 && sold > 0 ? (lot.cost * sold / lot.qty).round() : 0;
    String err = '';
    if (state.ended) {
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
      trustDelta: sailTierTrustDelta(tier, offered, sold),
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
      final depth = sailGood(goodId).depth;
      final pressure = state.cell(portId, goodId).pressureAt(day);
      state.market.putIfAbsent(portId, () => {})[goodId] = SailMarketCell(pressure - pv.sold / depth, day);
    }
    state.gold += pv.revenue - pv.diffCost;
    _recordTradeNet(pv.netProfit, nowMs);
    var gain = 0;
    var hurt = const <String>[];
    if (pv.sold > 0) {
      final r = _onTrade(portId, goodId, pv.revenue);
      gain = r.$1 ~/ 100;
      hurt = r.$2;
    }
    if (pv.trustDelta != 0) {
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
            conflict: _cf(targetPort, g.id, day)),
    }, {
      for (final g in kSailGoods)
        g.id: sailSellUnit(state.seed, targetPort, g.id, day, state.cell(targetPort, g.id).pressureAt(day),
            conflict: _cf(targetPort, g.id, day), sellMul: _sellMul),
    });
    _feed(nowMs, '선술집에서 ${sailPort(targetPort).name} 시세 소문을 샀어요(-$fee두캇).', 0);
    onboardComplete(1, jump: true);
    return SailTradeResult(ok: true, message: '${sailPort(targetPort).name} 시세 소문을 들었어요.', total: fee);
  }

  // ── 신뢰도 ──

  (int, List<String>) _onTrade(String portId, String goodId, int value, {int? purchaseBoxes}) {
    final role = sailPort(portId).roleOf(goodId);
    final gain = purchaseBoxes == null
        ? (1 + math.min(3, value ~/ 600).toInt()) * 100
        : _purchaseTrustCents(goodId, purchaseBoxes);
    final applied = _increasePortTrust(portId, gain);
    final hurt = <String>[];
    for (final e in state.partners.entries) {
      if (e.key == portId || !e.value.contains(goodId)) continue;
      if (sailPort(e.key).roleOf(goodId) != role) continue;
      _increasePortTrust(e.key, -100);
      hurt.add(sailPort(e.key).name);
    }
    state.partners.putIfAbsent(portId, () => <String>{}).add(goodId);
    state.trades++;
    return (purchaseBoxes == null ? gain : applied, hurt);
  }

  // ── 흥정 ──

  double haggleChance(String portId, int tier, {double bonus = 0}) {
    final t = trustScoreOf(portId);
    final c = switch (tier) {
      5 => 0.45 + t / 200,
      10 => t < 30 ? 0.05 : 0.2 + (t - 30) / 100,
      _ => t < 60 ? 0.03 : 0.15 + (t - 60) / 100,
    };
    final extra = brandGrade.haggleBonus + bonus;
    return extra == 0 ? c.clamp(0.03, 0.95) : (c + extra).clamp(0.03, 0.95);
  }

  /// 흥정 필요 신뢰도.
  static int haggleNeed(int tier) => switch (tier) { 5 => 0, 10 => 30, _ => 60 };

  /// [bonus]: 행운의 나침반 같은 아이템 보정(성공률 덧셈).
  SailHaggleState haggle(String portId, int tier, int nowMs, {double bonus = 0}) {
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
        message: '그건 너무 무리예요! 신뢰도가 3 떨어지고 오늘은 흥정할 수 없어요.',
      );
      _feed(nowMs, '${sailPort(portId).name}에서 $tier% 흥정이 거절됐어요(신뢰도 -3).', 2);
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
    );
    final tier = pendingDiscount(portId, nowMs);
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
    final block = _tradeBlock(port);
    if (shop == null || block != null || items.isEmpty ||
        items.entries.any((line) => !shop.goods.contains(line.key) || line.value <= 0 || line.value > 50)) {
      return (subtotal: 0, paid: 0, boxes: 0, error: block ?? '상품과 상자 수를 확인해 주세요.');
    }
    int subtotal = 0, paid = 0, boxes = 0;
    bool first = true;
    for (final line in items.entries) {
      final q = previewTrade(port, line.key, line.value, true, nowMs);
      final picked = first ? q.discounted : q.total;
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
    );
    final tier = _takeDiscount(portId, day);
    final basePaid = _crewBuy((r.total * (100 - tier) / 100).round());
    final paid = merchantDiscount == 0 ? basePaid : _townLinePrice(basePaid, merchantDiscount);
    state.gold -= paid;
    state.market.putIfAbsent(portId, () => {})[goodId] = SailMarketCell(r.endPressure, day);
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
    );
  }

  SailTradeResult sell(String portId, String goodId, int qty, int nowMs) {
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
    );
    final tier = _takeDiscount(portId, day);
    final got = _crewSell((r.total * (100 + tier) / 100).round());
    final costOut = lot.take(qty).cost;
    state.gold += got;
    _recordTradeNet(got - costOut, nowMs);
    state.market.putIfAbsent(portId, () => {})[goodId] = SailMarketCell(r.endPressure, day);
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
    );
  }

  // ── 조선소 ──

  static double shipyardMul(String portId) => portId == 'venice' ? 0.9 : 1.0;

  int shipPriceAt(String portId, String typeId) => (sailShipType(typeId).price * shipyardMul(portId)).round();

  SailTradeResult buyShip(String portId, String typeId, int nowMs) {
    final block = _tradeBlock(portId);
    if (block != null) return SailTradeResult(ok: false, message: block);
    if (state.ships.length >= kSailMaxShips) {
      return const SailTradeResult(ok: false, message: '선단은 다섯 척까지예요.');
    }
    final price = shipPriceAt(portId, typeId);
    if (state.gold < price) return SailTradeResult(ok: false, message: '두캇이 모자라요. ${sailFmt(price)}두캇이 필요해요.');
    final used = {for (final s in state.ships) s.name};
    final name = kSailShipNames.firstWhere((n) => !used.contains(n), orElse: () => '모페 ${state.nextId}호');
    state.gold -= price;
    state.ships.add(SailShip(id: 's${state.nextId++}', typeId: typeId, name: name, portId: portId));
    _feed(nowMs, '${sailPort(portId).name} 조선소에서 ${sailShipType(typeId).name} \'$name\'을(를) 샀어요(-${sailFmt(price)}두캇).', 1);
    return SailTradeResult(ok: true, message: '${sailShipType(typeId).name} \'$name\'이(가) 선단에 들어왔어요!', total: price);
  }

  SailTradeResult sellShip(String shipId, int nowMs) {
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
      final t = r.kind == SailRouteKind.land
          ? SailTransport.caravanSpec
          : (ship == null ? null : SailTransport.ship(ship));
      final usable = t != null;
      final spec = t ?? SailTransport.ship(SailShip(id: '-', typeId: 'sloop', name: '-'));
      final mods = voyageMods(r, items, dayAt(nowMs));
      final base = _modDays(sailBaseDays(r, spec, crew), mods);
      final regions = <SailRegion>[];
      for (final g in r.regionsFrom(from)) {
        if (!regions.contains(g)) regions.add(g);
      }
      out.add(SailRouteOption(
        route: r,
        baseDays: base,
        plannedDays: sailPlannedDays(base),
        raidChance: mods.raidAdd == 0
            ? sailRaidChance(r, crew, spec, news)
            : (sailRaidChance(r, crew, spec, news) + mods.raidAdd).clamp(0.0, 0.95),
        defendChance: sailDefendChance(crew, spec),
        lossRate: sailRaidLossRate(crew, spec),
        customsChance: sailCustomsChance(r, news),
        forecast: [
          for (final g in regions)
            for (var d = 0; d < 3; d++)
              SailForecastCell(g, d,
                  sailForecastAt(state.seed, g, day + d, crew.navigators, stormExposure: r.stormExposure)),
        ],
        accuracy: sailForecastAccuracy(crew.navigators),
        usable: usable,
        reason: usable ? '' : '이 항구에 정박한 배가 있어야 바닷길로 갈 수 있어요.',
        conflictNote: mods.conflict == null ? '' : mods.notes.first,
        detour: mods.detour,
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

  List<String> validate(SailPlan plan, {int? nowMs}) {
    final errs = <String>[];
    if (state.ended) errs.add('시즌이 끝났어요.');
    SailRoute? route;
    for (final r in kSailRoutes) {
      if (r.id == plan.routeId) route = r;
    }
    if (route == null || !route.connects(plan.origin, plan.dest)) {
      errs.add('이 두 항구를 잇는 길이 아니에요.');
      return errs;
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
    final base = _modDays(sailBaseDays(route, t, c), voyageMods(route, plan.items, dayAt(nowMs ?? state.lastSeenMs)));
    final pre = _freeDeparturesFor(route) > 0
        ? 0
        : sailPrepaid(t, c, sailPlannedDays(base), plan.marginDays);
    if (pre > state.gold) errs.add('출발 비용(고용 수수료+보급품) ${sailFmt(pre)}두캇이 모자라요.');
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
    final mods = voyageMods(route, plan.items, dayAt(nowMs));
    final base = _modDays(sailBaseDays(route, t, plan.crew), mods);
    final planned = sailPlannedDays(base);
    final freeRemaining = _freeDeparturesFor(route);
    final cargo = {for (final e in plan.cargo.entries) if (e.value > 0) e.key: e.value};
    final costs = sailCostLines(
      taxMul: mods.taxMul,
      dest: plan.dest,
      route: route,
      t: t,
      crew: plan.crew,
      cargo: cargo,
      cargoCostTotal: _cargoCost(plan.origin, cargo),
      billedDays: planned,
      prepaidDays: planned + plan.marginDays,
      includeCargo: plan.autoSell,
      freeDeparture: freeRemaining > 0,
    );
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
    return SailEstimate(
      ledger: SailLedger(costs: costs, revenues: revenues),
      errors: errors,
      prepaid: freeRemaining > 0 ? 0 : sailPrepaid(t, plan.crew, planned, plan.marginDays),
      freeDeparturesRemaining: freeRemaining,
      plannedDays: planned,
      baseDays: base,
      revenueKnown: known && cargo.isNotEmpty,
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

  SailLaunchResult launch(SailPlan plan, int nowMs, {int? quizAnswer}) {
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
    final mods = voyageMods(route, plan.items, day);
    final script = sailSimulateVoyage(
      daysMul: mods.daysMul,
      raidAdd: mods.raidAdd,
      damageMul: mods.damageMul,
      stormDamageMul: crewPerks.stormMul,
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
    if (quizAnswer != null && est.revenueKnown) {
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
      arriveMs: nowMs + (script.actualDays * kSailMsPerGameDay).round(),
      baseDays: script.baseDays,
      plannedDays: script.plannedDays,
      actualDays: script.actualDays,
      keyframes: script.keyframes,
      dayWeather: script.dayWeather,
      dayRegion: script.dayRegion,
      events: script.events,
      estimate: est.ledger,
      prepaid: est.prepaid,
      freeDeparture: est.freeDeparturesRemaining > 0,
      quizCorrect: quiz,
      items: [for (final k in SailItemKind.values) if (plan.items.contains(k) && k != SailItemKind.compass) k],
      taxMul: mods.taxMul,
      conflictNote: mods.notes.join(' · '),
    );
    state.voyages.add(v);
    if (!v.isCaravan) state.seaDepartures++;
    final rest = _restPct(ship, nowMs);
    if (rest > 0 && cargo.isNotEmpty) state.restBonus[id] = rest;
    onboardComplete(2, jump: true);
    _feed(nowMs, '${t.label}이(가) ${sailPort(plan.origin).name} → ${sailPort(plan.dest).name} (${route.name})로 떠났어요.', 0);
    return SailLaunchResult(voyage: v, quizCorrect: quiz);
  }

  /// 배가 마지막으로 도착한(또는 시즌을 시작한) 뒤 쉰 시간으로 푹 쉰 선원 보너스(%)를 정해요.
  int _restPct(SailShip? ship, int nowMs) {
    if (ship == null) return 0;
    var last = state.seasonStartMs;
    for (final v in state.voyages) {
      if (v.shipId == ship.id && v.settlement != null && v.arriveMs > last) last = v.arriveMs;
    }
    final hours = (nowMs - last) / (60 * 60 * 1000);
    return ((hours - kSailRestFreeHours) * kSailRestPctPerHour).floor().clamp(0, kSailRestMaxPct).toInt();
  }

  /// 지금 출항하면 받을 푹 쉰 선원 보너스(%) — 출항 계획 화면 안내용.
  int restPctFor(String? shipId, int nowMs) => _restPct(shipById(shipId), nowMs);

  // ── 진행·정산 ──

  SailVoyageView view(SailVoyage v, int nowMs) {
    final dayOff = (nowMs - v.launchMs) / kSailMsPerGameDay;
    final settled = v.settlement != null || nowMs >= v.arriveMs;
    final progress = settled ? 1.0 : sailProgressAt(v.keyframes, dayOff).clamp(0.0, 1.0);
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
      revealed: [for (final e in v.events) if (e.atMs <= nowMs) e],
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
    );
    final revenues = <SailLedgerLine>[];
    final reasons = <String>[for (final e in v.events) if (e.severity >= 1 && e.type != SailVoyageEventType.depart) e.text];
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
        );
        state.market.putIfAbsent(v.dest, () => {})[e.key] = SailMarketCell(r.endPressure, day);
        final total = _crewSell(r.total);
        revenues.add(SailLedgerLine('sale', '판매: ${sailGood(e.key).name}', total,
            '${e.value}상자 (평균 ${sailFmt((total / e.value).round())}두캇)'));
        sold[e.key] = e.value;
        _onTrade(v.dest, e.key, total);
      }
    }
    final restPct = state.restBonus.remove(v.id) ?? 0;
    if (restPct > 0) {
      var keptCost = 0;
      for (final e in remaining.entries) {
        keptCost += ((v.cargoCost[e.key] ?? 0) * e.value / (v.cargo[e.key] ?? e.value)).round();
      }
      final bonus = (keptCost * restPct / 100).round();
      if (bonus > 0) {
        revenues.add(SailLedgerLine('rest', '푹 쉰 선원 보너스', bonus, '남은 화물 원가 ${sailFmt(keptCost)}두캇 × $restPct%'));
      }
    }
    final ledger = SailLedger(costs: costs, revenues: revenues);
    final cargoLine = ledger.costOf('cargo');
    final transportCost = ledger.totalCost - cargoLine;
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
        final share = i == keys.length - 1 ? transportCost - allocated : (transportCost * q / crates).round();
        allocated += share;
        final lot = wh.putIfAbsent(k, () => SailLot(0, 0));
        lot.qty += q;
        lot.cost += base + share;
        lot.freight += share;
      }
      reasons.add('화물을 ${sailPort(v.dest).name} 창고에 넣었어요. 운송비 ${sailFmt(transportCost)}두캇이 화물 원가에 더해졌어요.');
    }
    ship?.portId = v.dest;
    _increasePortTrust(v.dest, 100);
    final s = SailSettlement(
      voyageId: v.id,
      arriveMs: at,
      ledger: ledger,
      sold: sold,
      lost: lost,
      reasons: reasons,
      autoSold: v.autoSell,
    );
    v.settlement = s;
    onboardComplete(3, jump: true);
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

  /// 시간을 now까지 흘려요: 드러난 사건·도착 정산·시즌 종료를 돌려줘요.
  SailTickResult sync(int nowMs) {
    var now = nowMs;
    var rewound = false;
    if (now < state.lastSeenMs) {
      rewound = true;
      now = state.lastSeenMs;
    }
    state.clockRewound = rewound;
    final from = state.lastSeenMs;
    final limit = math.min(now, state.seasonEndMs);
    final revealed = <SailRevealed>[];
    for (final v in activeVoyages) {
      for (final e in v.events) {
        if (e.atMs > from && e.atMs <= limit) revealed.add(SailRevealed(v, e));
      }
    }
    revealed.sort((a, b) => a.event.atMs.compareTo(b.event.atMs));
    for (final r in revealed) {
      if (r.event.severity >= 2) _feed(r.event.atMs, r.event.text, r.event.severity);
    }
    final due = [for (final v in activeVoyages) if (v.arriveMs <= limit) v]
      ..sort((a, b) => a.arriveMs.compareTo(b.arriveMs));
    final settled = [for (final v in due) _settle(v)];
    final started = <SailConflict>[];
    if (state.conflictsOn && limit > from) {
      final d0 = dayAt(from), d1 = dayAt(limit);
      for (final c in seasonConflicts) {
        if (c.startDay > d0 && c.startDay <= d1) {
          started.add(c);
          _feed(state.seasonStartMs + (c.startDay * kSailMsPerGameDay).round(), c.headline, 2);
        }
      }
    }
    var ended = false;
    if (!state.ended && now >= state.seasonEndMs) {
      state.ended = true;
      ended = true;
      _feed(state.seasonEndMs, '시즌이 끝났어요! 시즌 리포트를 확인해요.', 1);
    }
    state.lastSeenMs = now;
    return SailTickResult(
        revealed: revealed, settled: settled, seasonEnded: ended, clockRewound: rewound, conflictsStarted: started);
  }

  // ── 알림 예약 ──

  SailEngine _clone() => SailEngine(SailState.fromJson(
      jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>));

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
    final shipValue = state.ships.fold<int>(0, (a, s) => a + (sailShipType(s.typeId).price * kSailShipResale).round());
    var goods = 0;
    for (final p in state.warehouses.values) {
      for (final l in p.values) {
        goods += l.cost;
      }
    }
    for (final v in activeVoyages) {
      final rem = remainingCargo(v);
      for (final e in rem.entries) {
        goods += ((v.cargoCost[e.key] ?? 0) * e.value / (v.cargo[e.key] ?? e.value)).round();
      }
    }
    final total = state.gold + shipValue + goods - state.debt;
    final profit = total - kSailStartAssets;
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
      '이윤은 「수입 − 비용」이에요. 이번 시즌 총자산이 ${sailFmt(kSailStartAssets)}두캇에서 ${sailFmt(total)}두캇이 됐으니 순이익은 ${sailFmt(profit)}두캇이에요.',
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
      startAssets: kSailStartAssets,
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
    state.voyageProgress = before.record(change);
    if (!before.level2Unlocked && state.voyageProgress.level2Unlocked) {
      _feed(nowMs, '누적 거래 순이익 달성! 항해 Lv 2를 열었어요.', 1);
    }
  }

  /// 다음 시즌 시작(최고 기록은 저장소가 따로 지켜요).
  void startNextSeason(int nowMs) {
    final progress = state.voyageProgress;
    final seaDepartures = state.seaDepartures;
    final nextSeed = sailHash('${state.seed}-${state.seasonNo + 1}');
    state = newState(
        seed: nextSeed, nowMs: nowMs, seasonNo: state.seasonNo + 1, conflicts: state.conflictsOn, brand: state.brand)
      ..townBooks.addAll(state.townBooks)
      ..lodgingRead.addAll(state.lodgingRead)
      ..hiredCompanions.addAll(state.hiredCompanions)
      ..voyageProgress = progress
      ..seaDepartures = seaDepartures;
  }

  // ── 은행(빚과 이자) ──

  /// 한 번에 빌리는 돈과 이자율, 빚 한도.
  static const int loanUnit = 1000;
  static const int loanInterestPct = 20;
  static const int debtLimit = 3600;

  SailTradeResult borrow(int nowMs) {
    if (state.ended) return const SailTradeResult(ok: false, message: '시즌이 끝났어요.');
    final owe = loanUnit * (100 + loanInterestPct) ~/ 100;
    if (state.debt + owe > debtLimit) {
      return const SailTradeResult(ok: false, message: '더는 빌릴 수 없어요. 먼저 빚을 갚아요.');
    }
    state.gold += loanUnit;
    state.debt += owe;
    _feed(nowMs, '은행에서 ${sailFmt(loanUnit)}두캇을 빌렸어요. 갚을 돈은 이자 $loanInterestPct%를 더한 ${sailFmt(owe)}두캇이에요.', 2);
    return SailTradeResult(ok: true, message: '${sailFmt(loanUnit)}두캇을 빌렸어요(갚을 돈 ${sailFmt(owe)}두캇).', total: loanUnit);
  }

  SailTradeResult repay(int nowMs) {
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

  void devAddGold(int n) => state.gold += n;
}
