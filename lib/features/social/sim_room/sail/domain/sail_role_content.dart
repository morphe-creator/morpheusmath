/// 「대항해 모페 거상」 Patch 5 기반: Lv4 클리어 뒤 역할 콘텐츠.
///
/// 이 파일은 **기반(도메인 모델 + 잠금 게이트)까지만**이에요.
/// - 입장 조건: Lv4 로컬 클리어 + 서버 검증 완료(verified 기록) 둘 다.
///   로컬 클리어만으로는 열리지 않아요.
/// - 공개 매칭·다른 학습자와의 대결은 서버 검증·신고·차단·연령 정책이
///   준비되기 전까지 열지 않아요([kSailRolePublicMatchingEnabled] = false).
/// - 아동 대상 경계: 다른 사람의 재산을 빼앗는 약탈 역할은 만들지 않아요.
///   역할은 정보 수집·호위·검문·협상·신뢰 쌓기처럼 서로 돕고 규칙을
///   지키는 역할극으로 제한해요. 거점 운영도 농사·식량·목재·배 제작·
///   선원 돌봄 같은 살림 경영이 중심이에요.
/// - 위기 표현은 파산·선원 이탈·사기 하락까지만 쓰고, 폭력·부상·사망
///   표현은 쓰지 않아요.
library;

/// 공개 매칭 스위치. 서버 검증·안전 정책이 준비되기 전에는 켜지 않아요.
/// 클라이언트에서 이 값을 바꿔도 서버가 입장을 다시 검증해야 해요.
const bool kSailRolePublicMatchingEnabled = false;

/// 역할 콘텐츠 입장 게이트 상태.
enum SailRoleGate {
  /// 아직 Lv4를 클리어하지 못했어요.
  levelNotCleared,

  /// Lv4는 클리어했지만 공식 기록 확인(서버 검증)을 기다리고 있어요.
  awaitingVerification,

  /// 공식 기록이 반려됐어요. 다시 도전해 기록을 남겨야 해요.
  verificationRejected,

  /// Lv4 클리어 + 서버 검증 완료. 거점 준비를 시작할 수 있어요.
  open,
}

extension SailRoleGateText on SailRoleGate {
  bool get isOpen => this == SailRoleGate.open;

  String get label => switch (this) {
        SailRoleGate.levelNotCleared => '항해 Lv 4 클리어 뒤에 열려요',
        SailRoleGate.awaitingVerification => '공식 기록 확인을 기다리는 중이에요',
        SailRoleGate.verificationRejected => '공식 기록이 반려됐어요. 다시 도전해 주세요',
        SailRoleGate.open => '역할 콘텐츠 거점을 준비할 수 있어요',
      };

  String get detail => switch (this) {
        SailRoleGate.levelNotCleared =>
          'Lv1~4 무역 판단을 모두 익히고 Lv4를 클리어하면 역할 콘텐츠가 준비돼요.',
        SailRoleGate.awaitingVerification =>
          '로컬 클리어만으로는 열리지 않아요. 서버가 공식 기록을 확인한 뒤에 열려요.',
        SailRoleGate.verificationRejected =>
          '기록이 확인되지 않았어요. Lv4 조건을 다시 채우면 새 기록이 남아요.',
        SailRoleGate.open =>
          '거점에서 농사·식량·목재·배 제작·선원 돌봄을 준비할 수 있어요. '
              '다른 학습자와의 공개 매칭은 안전 준비가 끝날 때까지 열리지 않아요.',
      };
}

/// 게이트 판정(순수 함수). [hasVerifiedLv4Record]는 서버 검증을 통과한
/// Lv4 클리어 기록이 있는지를 뜻해요. 세 조건이 모두 맞아야 열려요.
SailRoleGate sailRoleGate({
  required bool level4Cleared,
  required String serverStatus,
  required bool hasVerifiedLv4Record,
}) {
  if (!level4Cleared) return SailRoleGate.levelNotCleared;
  if (serverStatus == 'rejected') return SailRoleGate.verificationRejected;
  if (serverStatus != 'verified' || !hasVerifiedLv4Record) {
    return SailRoleGate.awaitingVerification;
  }
  return SailRoleGate.open;
}

/// 공개 매칭 허용 여부. 게이트가 열려 있어도 서버 안전 준비 전에는
/// 항상 false예요.
bool sailRolePublicMatchingAllowed(SailRoleGate gate) =>
    kSailRolePublicMatchingEnabled && gate.isOpen;

/// 맡을 수 있는 역할. 약탈 역할은 없어요.
enum SailRole {
  /// 상인: 항로를 오가며 물건과 소식을 전해요.
  merchant,

  /// 호위대장: 상선 곁을 지키며 안전한 항로를 안내해요.
  escort,

  /// 검문관: 항구 규칙과 화물 신고를 확인해요.
  inspector,

  /// 정보상: 소문과 시세의 출처를 확인해 나눠요.
  informant,

  /// 협상가: 다툼을 말로 풀고 약속을 지켜요.
  negotiator,

  /// 거점 운영자: 농사·식량·목재·배 제작으로 거점을 돌봐요.
  baseKeeper,
}

extension SailRoleText on SailRole {
  String get label => switch (this) {
        SailRole.merchant => '상인',
        SailRole.escort => '호위대장',
        SailRole.inspector => '검문관',
        SailRole.informant => '정보상',
        SailRole.negotiator => '협상가',
        SailRole.baseKeeper => '거점 운영자',
      };

  String get detail => switch (this) {
        SailRole.merchant => '물건과 소식을 전하며 신뢰를 쌓아요.',
        SailRole.escort => '상선 곁을 지키고 안전한 항로를 안내해요.',
        SailRole.inspector => '항구 규칙과 화물 신고를 공정하게 확인해요.',
        SailRole.informant => '소문의 출처를 확인해 정확한 정보만 나눠요.',
        SailRole.negotiator => '다툼을 말로 풀고 한 약속을 지켜요.',
        SailRole.baseKeeper => '농사·식량·목재·배 제작으로 거점 살림을 돌봐요.',
      };
}

/// 거점 위기 상태. 폭력 표현 없이 살림 위기로만 표현해요.
enum SailRoleBaseCrisis {
  none,

  /// 식량이 모자라요.
  foodShortage,

  /// 운영 자금이 바닥나 파산 위기에요.
  bankrupt,

  /// 사기가 너무 낮아 선원 일부가 거점을 떠났어요.
  crewLeft,
}

/// 거점 운영 초기값(밸런스 시뮬레이션으로 조정할 값).
const int kSailRoleBaseStartCost = 1500; // 시작할 때 무역 금화에서 옮기는 돈
const int kSailRoleBaseStartFood = 30;
const int kSailRoleBaseStartTimber = 10;
const int kSailRoleBaseStartCrew = 6;
const int kSailRoleBaseRecruitCost = 80;
const int kSailRoleBaseWagePerCrewDay = 3;
const int kSailRoleBaseUpkeepPerDay = 10;
const int kSailRoleBaseFarmPlotCost = 120;
const int kSailRoleBaseFarmGrowDays = 5;
const int kSailRoleBaseFarmHarvestFood = 12;
const int kSailRoleBaseTimberPerWorkerDay = 2;
const int kSailRoleBaseShipTimberNeeded = 60;

/// 거점 상태. 아직 시작하지 않았으면 [started]가 false인 준비 상태예요.
class SailRoleBaseState {
  const SailRoleBaseState({
    this.started = false,
    this.role = SailRole.baseKeeper,
    this.funds = 0,
    this.food = 0,
    this.timber = 0,
    this.farmPlots = 0,
    this.farmGrowthDays = 0,
    this.farmWorkers = 0,
    this.timberWorkers = 0,
    this.shipTimberInvested = 0,
    this.crew = 0,
    this.morale = 70,
    this.trust = 50,
    this.daysElapsed = 0,
    this.crisis = SailRoleBaseCrisis.none,
  });

  /// 거점 운영을 시작했는지. 게이트가 열리기 전에는 시작할 수 없어요.
  final bool started;
  final SailRole role;

  /// 거점 운영 자금(두캇). 무역 금화와 분리해 파산이 학습 기록이나
  /// 열린 레벨을 건드리지 않게 해요.
  final int funds;

  /// 식량. 선원 1명이 하루에 1을 먹어요.
  final int food;

  /// 목재. 배 제작과 거점 확장에 써요.
  final int timber;

  /// 밭 수와 자라는 중인 밭의 성장 일수(0~[kSailRoleBaseFarmGrowDays]).
  final int farmPlots;
  final int farmGrowthDays;

  /// 일 배정: 농사·목재 채집 인원. 나머지는 쉬며 사기를 지켜요.
  final int farmWorkers;
  final int timberWorkers;

  /// 배 제작에 넣은 목재(목표 [kSailRoleBaseShipTimberNeeded]).
  final int shipTimberInvested;

  final int crew;

  /// 사기 0~100. 낮으면 선원이 떠나고, 식량·임금·휴식으로 회복해요.
  final int morale;

  /// 주변 항구와의 신뢰 0~100. 약속을 지킬수록 올라요.
  final int trust;

  final int daysElapsed;
  final SailRoleBaseCrisis crisis;

  bool get shipBuilt => shipTimberInvested >= kSailRoleBaseShipTimberNeeded;

  double get shipProgress =>
      (shipTimberInvested / kSailRoleBaseShipTimberNeeded).clamp(0, 1).toDouble();

  /// 편히 지낼 수 있는 인원. 넘으면 사기가 조금씩 떨어져요.
  int get crewCapacity => 10 + farmPlots * 2;

  bool get overcrowded => crew > crewCapacity;

  int get upkeepPerDay =>
      kSailRoleBaseUpkeepPerDay + crew * kSailRoleBaseWagePerCrewDay;

  /// 지금 식량으로 버틸 수 있는 날수(선원이 없으면 무한대로 보지 않고 0).
  int get foodDays => crew <= 0 ? 0 : food ~/ crew;

  SailRoleBaseState copyWith({
    bool? started,
    SailRole? role,
    int? funds,
    int? food,
    int? timber,
    int? farmPlots,
    int? farmGrowthDays,
    int? farmWorkers,
    int? timberWorkers,
    int? shipTimberInvested,
    int? crew,
    int? morale,
    int? trust,
    int? daysElapsed,
    SailRoleBaseCrisis? crisis,
  }) =>
      SailRoleBaseState(
        started: started ?? this.started,
        role: role ?? this.role,
        funds: funds ?? this.funds,
        food: (food ?? this.food).clamp(0, 1 << 30).toInt(),
        timber: (timber ?? this.timber).clamp(0, 1 << 30).toInt(),
        farmPlots: (farmPlots ?? this.farmPlots).clamp(0, 1 << 20).toInt(),
        farmGrowthDays: (farmGrowthDays ?? this.farmGrowthDays)
            .clamp(0, kSailRoleBaseFarmGrowDays)
            .toInt(),
        farmWorkers: (farmWorkers ?? this.farmWorkers).clamp(0, 1 << 20).toInt(),
        timberWorkers:
            (timberWorkers ?? this.timberWorkers).clamp(0, 1 << 20).toInt(),
        shipTimberInvested: (shipTimberInvested ?? this.shipTimberInvested)
            .clamp(0, kSailRoleBaseShipTimberNeeded)
            .toInt(),
        crew: (crew ?? this.crew).clamp(0, 1 << 20).toInt(),
        morale: (morale ?? this.morale).clamp(0, 100).toInt(),
        trust: (trust ?? this.trust).clamp(0, 100).toInt(),
        daysElapsed: (daysElapsed ?? this.daysElapsed).clamp(0, 1 << 30).toInt(),
        crisis: crisis ?? this.crisis,
      );

  Map<String, dynamic> toJson() => {
        if (started) 'st': true,
        'role': role.name,
        'funds': funds,
        'food': food,
        'timber': timber,
        'plots': farmPlots,
        'grow': farmGrowthDays,
        'fw': farmWorkers,
        'tw': timberWorkers,
        'ship': shipTimberInvested,
        'crew': crew,
        'morale': morale,
        'trust': trust,
        'days': daysElapsed,
        if (crisis != SailRoleBaseCrisis.none) 'crisis': crisis.name,
      };

  factory SailRoleBaseState.fromJson(Map<String, dynamic> j) {
    int n(String k, int d) => ((j[k] as num?)?.toInt() ?? d);
    return SailRoleBaseState(
      started: j['st'] == true,
      role: SailRole.values.firstWhere(
        (r) => r.name == j['role'],
        orElse: () => SailRole.baseKeeper,
      ),
      funds: n('funds', 0),
      food: n('food', 0).clamp(0, 1 << 30).toInt(),
      timber: n('timber', 0).clamp(0, 1 << 30).toInt(),
      farmPlots: n('plots', 0).clamp(0, 1 << 20).toInt(),
      farmGrowthDays:
          n('grow', 0).clamp(0, kSailRoleBaseFarmGrowDays).toInt(),
      farmWorkers: n('fw', 0).clamp(0, 1 << 20).toInt(),
      timberWorkers: n('tw', 0).clamp(0, 1 << 20).toInt(),
      shipTimberInvested:
          n('ship', 0).clamp(0, kSailRoleBaseShipTimberNeeded).toInt(),
      crew: n('crew', 0).clamp(0, 1 << 20).toInt(),
      morale: n('morale', 70).clamp(0, 100).toInt(),
      trust: n('trust', 50).clamp(0, 100).toInt(),
      daysElapsed: n('days', 0).clamp(0, 1 << 30).toInt(),
      crisis: SailRoleBaseCrisis.values.firstWhere(
        (c) => c.name == j['crisis'],
        orElse: () => SailRoleBaseCrisis.none,
      ),
    );
  }
}

/// 거점 행동 결과. 실패하면 상태는 그대로예요.
class SailRoleActionResult {
  const SailRoleActionResult({
    required this.ok,
    required this.message,
    required this.state,
  });

  final bool ok;
  final String message;
  final SailRoleBaseState state;
}

SailRoleActionResult _fail(SailRoleBaseState s, String message) =>
    SailRoleActionResult(ok: false, message: message, state: s);

/// 거점 시작 상태. 게이트 검사는 호출자(엔진)가 먼저 해요.
SailRoleBaseState sailRoleBaseInitial(SailRole role) => SailRoleBaseState(
      started: true,
      role: role,
      funds: kSailRoleBaseStartCost,
      food: kSailRoleBaseStartFood,
      timber: kSailRoleBaseStartTimber,
      farmPlots: 1,
      farmWorkers: 2,
      timberWorkers: 2,
      crew: kSailRoleBaseStartCrew,
    );

/// 일 배정 바꾸기. 농사+목재 인원은 선원 수를 넘을 수 없어요.
SailRoleActionResult sailRoleAssignWorkers(
  SailRoleBaseState s, {
  required int farmWorkers,
  required int timberWorkers,
}) {
  if (!s.started) return _fail(s, '아직 거점을 시작하지 않았어요.');
  if (farmWorkers < 0 || timberWorkers < 0) {
    return _fail(s, '인원은 0명부터 정할 수 있어요.');
  }
  if (farmWorkers + timberWorkers > s.crew) {
    return _fail(s, '일하는 인원이 선원 수(${s.crew}명)를 넘을 수 없어요.');
  }
  return SailRoleActionResult(
    ok: true,
    message: '농사 $farmWorkers명 · 목재 채집 $timberWorkers명으로 정했어요. '
        '나머지는 쉬며 사기를 지켜요.',
    state: s.copyWith(farmWorkers: farmWorkers, timberWorkers: timberWorkers),
  );
}

/// 선원 모집. 정원을 넘기면 사기가 떨어지니 미리 알려요.
SailRoleActionResult sailRoleRecruitCrew(SailRoleBaseState s) {
  if (!s.started) return _fail(s, '아직 거점을 시작하지 않았어요.');
  if (s.funds < kSailRoleBaseRecruitCost) {
    return _fail(s, '모집 비용 $kSailRoleBaseRecruitCost두캇이 모자라요.');
  }
  final crew = s.crew + 1;
  final crowded = crew > s.crewCapacity;
  return SailRoleActionResult(
    ok: true,
    message: crowded
        ? '새 선원이 왔어요. 다만 거점이 붐벼 사기가 조금 떨어져요. 밭을 늘리면 지낼 자리가 넓어져요.'
        : '새 선원이 거점에 합류했어요.',
    state: s.copyWith(
      funds: s.funds - kSailRoleBaseRecruitCost,
      crew: crew,
      morale: s.morale - (crowded ? 4 : 0),
    ),
  );
}

/// 밭 늘리기. 식량 자급과 지낼 자리(정원)를 함께 넓혀요.
SailRoleActionResult sailRoleExpandFarm(SailRoleBaseState s) {
  if (!s.started) return _fail(s, '아직 거점을 시작하지 않았어요.');
  if (s.funds < kSailRoleBaseFarmPlotCost) {
    return _fail(s, '밭을 늘리는 비용 $kSailRoleBaseFarmPlotCost두캇이 모자라요.');
  }
  return SailRoleActionResult(
    ok: true,
    message: '밭을 하나 늘렸어요. 식량과 지낼 자리가 넓어져요.',
    state: s.copyWith(
      funds: s.funds - kSailRoleBaseFarmPlotCost,
      farmPlots: s.farmPlots + 1,
    ),
  );
}

/// 목재를 배 제작에 넣기.
SailRoleActionResult sailRoleInvestTimberInShip(
  SailRoleBaseState s, {
  int amount = 10,
}) {
  if (!s.started) return _fail(s, '아직 거점을 시작하지 않았어요.');
  if (s.shipBuilt) return _fail(s, '배는 이미 완성됐어요.');
  final use = amount.clamp(0, s.timber).toInt();
  if (use <= 0) return _fail(s, '배 제작에 넣을 목재가 없어요.');
  final invested = (s.shipTimberInvested + use)
      .clamp(0, kSailRoleBaseShipTimberNeeded)
      .toInt();
  final spent = invested - s.shipTimberInvested;
  final next = s.copyWith(
    timber: s.timber - spent,
    shipTimberInvested: invested,
  );
  return SailRoleActionResult(
    ok: true,
    message: next.shipBuilt
        ? '거점의 배가 완성됐어요! 호위·검문·협상 항해 준비가 됐어요.'
        : '목재 $spent개를 배 제작에 넣었어요. '
            '진행 ${invested}/$kSailRoleBaseShipTimberNeeded',
    state: next,
  );
}

/// 하루 운영(순수 함수): 농사·채집 → 식량 소비 → 유지비 → 사기·위기.
///
/// - 식량이 모자라면 사기가 크게 떨어지고 위기 상태가 돼요.
/// - 자금이 음수가 되면 파산 위기예요. 동료·학습 기록·열린 레벨은
///   건드리지 않고 거점 살림만 어려워져요.
/// - 사기가 10 이하이면 선원 일부가 떠나고 사기가 조금 회복돼요.
SailRoleActionResult sailRoleBaseTickDay(SailRoleBaseState s) {
  if (!s.started) return _fail(s, '아직 거점을 시작하지 않았어요.');

  var food = s.food;
  var timber = s.timber;
  var growth = s.farmGrowthDays;
  final notes = <String>[];

  // 농사: 일하는 사람이 있어야 자라고, 다 자라면 수확해요.
  if (s.farmPlots > 0 && s.farmWorkers > 0) {
    growth += 1;
    if (growth >= kSailRoleBaseFarmGrowDays) {
      final harvest = kSailRoleBaseFarmHarvestFood * s.farmPlots;
      food += harvest;
      growth = 0;
      notes.add('밭에서 식량 $harvest을 수확했어요.');
    }
  }
  // 목재 채집.
  final gathered = s.timberWorkers * kSailRoleBaseTimberPerWorkerDay;
  if (gathered > 0) timber += gathered;

  // 식량 소비.
  var crisis = SailRoleBaseCrisis.none;
  var morale = s.morale;
  if (food >= s.crew) {
    food -= s.crew;
  } else {
    food = 0;
    crisis = SailRoleBaseCrisis.foodShortage;
    morale -= 12;
    notes.add('식량이 모자라 선원들이 배고파해요. 농사 인원을 늘리거나 선원 수를 살펴봐요.');
  }

  // 유지비(임금+운영비).
  final funds = s.funds - s.upkeepPerDay;
  if (funds < 0) {
    crisis = SailRoleBaseCrisis.bankrupt;
    morale -= 10;
    notes.add('운영 자금이 바닥났어요. 파산 위기예요. 선원을 줄이거나 무역으로 자금을 보태야 해요.');
  }

  // 붐빔·휴식 사기 조정.
  if (s.overcrowded) {
    morale -= 5;
    notes.add('거점이 붐벼 사기가 떨어져요.');
  } else if (crisis == SailRoleBaseCrisis.none && morale < 75) {
    morale += 2;
  }

  var crew = s.crew;
  var trust = s.trust;
  var farmWorkers = s.farmWorkers;
  var timberWorkers = s.timberWorkers;
  if (morale <= 10 && crew > 2) {
    crew = (crew / 2).ceil().clamp(2, crew).toInt();
    morale = 35;
    trust -= 10;
    crisis = SailRoleBaseCrisis.crewLeft;
    // 떠난 인원만큼 일 배정도 줄여요.
    while (farmWorkers + timberWorkers > crew) {
      if (timberWorkers > 0) {
        timberWorkers -= 1;
      } else {
        farmWorkers -= 1;
      }
    }
    notes.add('사기가 너무 낮아 선원 일부가 거점을 떠났어요. 남은 선원을 잘 돌봐 신뢰를 다시 쌓아요.');
  }

  final next = s.copyWith(
    funds: funds,
    food: food,
    timber: timber,
    farmGrowthDays: growth,
    farmWorkers: farmWorkers,
    timberWorkers: timberWorkers,
    crew: crew,
    morale: morale,
    trust: trust,
    daysElapsed: s.daysElapsed + 1,
    crisis: crisis,
  );
  return SailRoleActionResult(
    ok: true,
    message: notes.isEmpty
        ? '거점 하루 운영을 마쳤어요. 식량 ${next.food} · 목재 ${next.timber} · 자금 ${next.funds}두캇'
        : notes.join(' '),
    state: next,
  );
}
