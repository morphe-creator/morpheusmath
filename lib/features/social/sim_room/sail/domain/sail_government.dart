/// 「대항해 모페 거상」 Lv4 정부 세금·순찰·민란·마을 정보 신호(Patch 4A).
///
/// 한 시즌(1008일)을 4구간으로 나눠 구간마다 세율 인상·감세·민란·
/// 해적 소탕이 한 번씩 일어나요(순서와 항구는 시드·시즌으로 결정).
/// 사건이 시작되기 10일 전부터 마을 상인·행인 말풍선으로 전조가
/// 보여서, 숫자를 외우지 않아도 위험을 예측할 수 있어요.
///
/// 효과는 사건 항구에서 가장 크고, 길로 이어진 이웃 항구에서는
/// 약하게 번져요. Lv4 변수(정부 세금·정부 순찰·민란·마을 정보 신호)가
/// 잠긴 레벨에서는 엔진이 이 값을 계산에 넣지 않아 중립이에요.
/// 해적 출몰 배율([SailGovernmentEvent.raidMulForRoute])은 Patch 4B
/// 해적 조우 전투의 조우 확률·정부군 신호 도착 속도가 그대로 이어
/// 쓸 수 있게 항로 단위로 노출해요.
library;

import 'sail_core.dart';
import 'sail_corp.dart';
import 'sail_world.dart';

/// 정부 사건 종류.
enum SailGovernmentEventKind {
  /// 전쟁·순찰 기금으로 세율이 올라요. 순찰이 늘어 해적은 줄지만
  /// 입항세·관세 부담이 커져요.
  levy,

  /// 풍년·축제로 세율이 내려요. 순찰이 조금 느슨해져 해적이
  /// 살짝 늘어요.
  relief,

  /// 민란: 세금 징수가 마비되고 순찰이 무너져 해적이 늘며,
  /// 필수품 값이 뛰고 항구 신뢰도가 떨어져요. 이웃 항구는
  /// 진압 비용을 세금으로 전가해요.
  rebellion,

  /// 해적 소탕: 세금을 조금 올려 순찰을 크게 늘려요.
  crackdown,
}

extension SailGovernmentEventKindText on SailGovernmentEventKind {
  String get label => switch (this) {
        SailGovernmentEventKind.levy => '세율 인상',
        SailGovernmentEventKind.relief => '감세',
        SailGovernmentEventKind.rebellion => '민란',
        SailGovernmentEventKind.crackdown => '해적 소탕',
      };
}

/// 한 시즌을 나누는 구간 길이와 구간 수(지역 분쟁과 같은 리듬).
const int kSailGovernmentWindowDays = 252;
const int kSailGovernmentEventsPerSeason = 4;

/// 사건 시작 며칠 전부터 마을 말풍선 전조가 보이는지.
const double kSailGovernmentSignalDays = 10;

class SailGovernmentEvent {
  const SailGovernmentEvent({
    required this.id,
    required this.seasonNo,
    required this.index,
    required this.kind,
    required this.portId,
    required this.startDay,
    required this.endDay,
  });

  final String id;
  final int seasonNo;
  final int index;
  final SailGovernmentEventKind kind;
  final String portId;
  final double startDay;
  final double endDay;

  /// 말풍선 전조가 시작되는 날.
  double get signalStartDay => startDay - kSailGovernmentSignalDays;

  bool activeAt(double day) => day >= startDay && day < endDay;

  /// 전조 기간(아직 숫자 효과는 없고 말풍선만 보여요).
  bool signalingAt(double day) => day >= signalStartDay && day < startDay;

  /// 사건 항구와 길로 이어진 이웃 항구.
  List<String> get nearPorts => sailNeighbors(portId);

  bool touchesPort(String port) => port == portId || nearPorts.contains(port);

  String get title => '${sailPort(portId).name} ${kind.label}';

  String get headline => switch (kind) {
        SailGovernmentEventKind.levy =>
          '[세율 인상] ${sailPort(portId).name} 정부가 세율을 올렸어요. 입항세·관세가 늘고 순찰이 강해져 해적은 줄어요.',
        SailGovernmentEventKind.relief =>
          '[감세] ${sailPort(portId).name} 정부가 세율을 내렸어요. 입항 부담이 줄지만 순찰이 느슨해 해적이 살짝 늘어요.',
        SailGovernmentEventKind.rebellion =>
          '[민란] ${sailPort(portId).name}에서 민란이 일어났어요. 세금 징수가 마비되고 순찰이 무너져 해적이 늘며 필수품 값이 뛰어요.',
        SailGovernmentEventKind.crackdown =>
          '[해적 소탕] ${sailPort(portId).name} 정부가 해적 소탕에 나섰어요. 세금은 조금 오르지만 순찰이 크게 강해져요.',
      };

  /// 이 항구의 정부 세율 배율(입항세에 곱해요). 1이면 중립이에요.
  double taxFactorFor(String port) {
    if (port == portId) {
      return switch (kind) {
        SailGovernmentEventKind.levy => 1.5,
        SailGovernmentEventKind.relief => 0.6,
        SailGovernmentEventKind.rebellion => 0.7,
        SailGovernmentEventKind.crackdown => 1.3,
      };
    }
    if (nearPorts.contains(port)) {
      return switch (kind) {
        SailGovernmentEventKind.levy => 1.2,
        SailGovernmentEventKind.relief => 0.85,
        // 이웃 항구는 진압 비용을 세금으로 전가해요.
        SailGovernmentEventKind.rebellion => 1.2,
        SailGovernmentEventKind.crackdown => 1.1,
      };
    }
    return 1.0;
  }

  /// 이 항구·품목의 물건값 배율. 세금 전가와 민란의 필수품
  /// 품귀를 반영해요.
  double priceFactor(String port, String good) {
    final essential = kSailEssentials.contains(good);
    final luxury = kSailLuxuries.contains(good);
    if (port == portId) {
      return switch (kind) {
        SailGovernmentEventKind.levy => essential ? 1.08 : 1.0,
        SailGovernmentEventKind.relief => essential ? 0.95 : 1.0,
        SailGovernmentEventKind.rebellion =>
          essential ? 1.30 : (luxury ? 0.90 : 1.0),
        SailGovernmentEventKind.crackdown => essential ? 1.04 : 1.0,
      };
    }
    if (nearPorts.contains(port) && essential) {
      return switch (kind) {
        SailGovernmentEventKind.levy => 1.03,
        SailGovernmentEventKind.relief => 0.98,
        SailGovernmentEventKind.rebellion => 1.12,
        SailGovernmentEventKind.crackdown => 1.02,
      };
    }
    return 1.0;
  }

  /// 사건 항구 기준 정부 순찰 강도(1 = 평소).
  double get patrolStrength => switch (kind) {
        SailGovernmentEventKind.levy => 1.4,
        SailGovernmentEventKind.relief => 0.85,
        SailGovernmentEventKind.rebellion => 0.45,
        SailGovernmentEventKind.crackdown => 1.8,
      };

  /// 사건 항구 기준 해적·산적 출몰 배율(1 = 평소). 순찰이 강하면
  /// 줄고, 민란으로 순찰이 무너지면 늘어요. Patch 4B 조우 전투는
  /// 이 값을 조우 확률과 정부군 신호 도착 속도에 이어 써요.
  double get raidMul => switch (kind) {
        SailGovernmentEventKind.levy => 0.65,
        SailGovernmentEventKind.relief => 1.15,
        SailGovernmentEventKind.rebellion => 1.8,
        SailGovernmentEventKind.crackdown => 0.45,
      };

  /// 사건 항구 기준 관세 검문 배율(확률과 금액에 함께 곱해요).
  double get customsMul => switch (kind) {
        SailGovernmentEventKind.levy => 1.4,
        SailGovernmentEventKind.relief => 0.7,
        SailGovernmentEventKind.rebellion => 0.4,
        SailGovernmentEventKind.crackdown => 1.2,
      };

  /// 민란이 시작될 때 한 번만 적용하는 항구 신뢰도 변화.
  int trustDeltaFor(String port) {
    if (kind != SailGovernmentEventKind.rebellion) return 0;
    if (port == portId) return -6;
    if (nearPorts.contains(port)) return -2;
    return 0;
  }

  /// 항로가 사건 항구에 닿으면 전체 효과, 이웃 항구에만 닿으면
  /// 절반만 번져요. 닿지 않으면 중립(1)이에요.
  double _routeFactor(SailRoute route, double full) {
    if (route.a == portId || route.b == portId) return full;
    if (nearPorts.contains(route.a) || nearPorts.contains(route.b)) {
      return 1 + (full - 1) / 2;
    }
    return 1.0;
  }

  double patrolStrengthForRoute(SailRoute route) =>
      _routeFactor(route, patrolStrength);

  double raidMulForRoute(SailRoute route) => _routeFactor(route, raidMul);

  double customsMulForRoute(SailRoute route) =>
      _routeFactor(route, customsMul);
}

/// 시즌 하나의 정부 사건 일정. 같은 시드·시즌이면 언제나 같아요.
/// 세율 인상·감세·민란·해적 소탕이 구간마다 한 번씩, 순서는
/// 시드로 섞여요. 구간이 겹치지 않아 진행 중인 사건은 많아야
/// 하나예요.
List<SailGovernmentEvent> sailGovernmentEventsForSeason(
    int seed, int seasonNo) {
  // 종류 순서를 결정론적으로 섞어요(Fisher-Yates).
  final kinds = [...SailGovernmentEventKind.values];
  for (var i = kinds.length - 1; i > 0; i--) {
    final r = sailRand(seed, [seasonNo, i, 8200]);
    final j = (r * (i + 1)).floor().clamp(0, i).toInt();
    final tmp = kinds[i];
    kinds[i] = kinds[j];
    kinds[j] = tmp;
  }
  final out = <SailGovernmentEvent>[];
  for (var w = 0; w < kSailGovernmentEventsPerSeason; w++) {
    final r1 = sailRand(seed, [seasonNo, w, 8201]);
    final r2 = sailRand(seed, [seasonNo, w, 8202]);
    final r3 = sailRand(seed, [seasonNo, w, 8203]);
    final start = w * kSailGovernmentWindowDays + 30 + (r1 * 140).floorToDouble();
    final dur = 35 + (r2 * 25).floorToDouble();
    var idx = (r3 * kSailPorts.length).floor().clamp(0, kSailPorts.length - 1);
    // 첫 사건은 시작 항구(리스본)를 피해요(첫 판 적응용).
    if (w == 0 && kSailPorts[idx].id == 'lisbon') {
      idx = (idx + 1) % kSailPorts.length;
    }
    out.add(SailGovernmentEvent(
      id: 's$seasonNo-g$w',
      seasonNo: seasonNo,
      index: w,
      kind: kinds[w],
      portId: kSailPorts[idx].id,
      startDay: start,
      endDay: start + dur,
    ));
  }
  return out;
}

/// 그날 진행 중인 정부 사건(없으면 null).
SailGovernmentEvent? sailGovernmentEventAt(int seed, int seasonNo, double day) {
  for (final e in sailGovernmentEventsForSeason(seed, seasonNo)) {
    if (e.activeAt(day)) return e;
  }
  return null;
}

/// 그날 전조가 보이거나 진행 중인 정부 사건(말풍선용, 없으면 null).
SailGovernmentEvent? sailGovernmentSignalAt(
    int seed, int seasonNo, double day) {
  for (final e in sailGovernmentEventsForSeason(seed, seasonNo)) {
    if (e.signalingAt(day) || e.activeAt(day)) return e;
  }
  return null;
}

// ───────────────────────── 마을 말풍선 ─────────────────────────

/// 마을에서 짧게 건네는 한마디. 이동 중 스치는 반응이라 확대
/// 초상화 대화와 함께 띄우지 않아요(화면 쪽 규칙).
class SailTownSignal {
  const SailTownSignal({
    required this.speaker,
    required this.text,
    required this.eventId,
    required this.kind,
    required this.reliability,
    required this.daysUntilStart,
  });

  /// 말하는 사람(시장 상인·행인·항구 관리인·선술집 항해자).
  final String speaker;
  final String text;
  final String eventId;
  final SailGovernmentEventKind kind;

  /// 출처 신뢰도(0~1). 바이올렛 정보 품질이 높을수록 정확히 읽어요.
  final double reliability;

  /// 사건 시작까지 남은 일수. 이미 시작됐으면 0 이하예요.
  final double daysUntilStart;

  bool get isWarning => daysUntilStart > 0;
}

/// 사건에 대한 마을 말풍선 목록(최대 3개, 짧은 반응만).
///
/// [currentPort]가 사건 항구나 이웃이면 상인·관리인·행인의 말을,
/// 먼 항구면 선술집 항해자의 소문 한마디만 돌려줘요.
/// [infoQuality]는 바이올렛 정보 품질(0~1)이에요.
List<SailTownSignal> sailTownSignalsFor(
  SailGovernmentEvent event, {
  required String currentPort,
  required double day,
  double infoQuality = 0,
}) {
  final port = sailPort(event.portId).name;
  final until = event.startDay - day;
  final warning = until > 0;
  final near = event.touchesPort(currentPort);
  double rel(double base) =>
      (base + (1 - base) * infoQuality.clamp(0.0, 1.0) * 0.5)
          .clamp(0.0, 0.99)
          .toDouble();
  SailTownSignal sig(String speaker, String text, double base) =>
      SailTownSignal(
        speaker: speaker,
        text: text,
        eventId: event.id,
        kind: event.kind,
        reliability: rel(base),
        daysUntilStart: until,
      );

  if (!near) {
    return [
      sig(
        '선술집 항해자',
        switch (event.kind) {
          SailGovernmentEventKind.levy =>
            '$port에서 세율이 ${warning ? '오를 거라는 소문이 돌아요' : '올랐대요'}. 순찰은 늘었다는 말도 있어요.',
          SailGovernmentEventKind.relief =>
            '$port에서 세금을 ${warning ? '내릴 거라는 소문이 돌아요' : '내렸대요'}. 배가 몰릴지도 몰라요.',
          SailGovernmentEventKind.rebellion =>
            '$port에서 민란 ${warning ? '소문이 돌아요' : '이 일어났대요'}. 순찰이 줄었다는 말도 있어요.',
          SailGovernmentEventKind.crackdown =>
            '$port 정부가 해적 소탕에 ${warning ? '나설 거래요' : '나섰대요'}. 그쪽 바다가 조용해질 거예요.',
        },
        0.6,
      ),
    ];
  }

  return switch (event.kind) {
    SailGovernmentEventKind.levy => [
        sig(
            '시장 상인',
            warning
                ? '요즘 세금이 오를 것 같아 물건값이 들썩여요.'
                : '세금이 올라 물건값이 들썩여요. 입항 비용도 커졌어요.',
            0.75),
        sig(
            '항구 관리인',
            '세율이 오르면 정부군 순찰은 늘지만 입항 비용도 커집니다.',
            0.9),
        sig('행인', '순찰선이 늘어서 바다는 조용하대요. 해적 걱정은 줄었어요.', 0.5),
      ],
    SailGovernmentEventKind.relief => [
        sig(
            '시장 상인',
            warning
                ? '세금이 내릴 거라는 말에 다들 물건을 풀 준비를 해요.'
                : '세금이 내려 물건값이 한결 가벼워요.',
            0.75),
        sig('항구 관리인', '감세 기간에는 입항 부담이 줄어요. 대신 순찰은 조금 느슨합니다.', 0.9),
        sig('행인', '축제 분위기예요. 그래도 밤바다 해적은 조심하래요.', 0.5),
      ],
    SailGovernmentEventKind.rebellion => [
        sig(
            '시장 상인',
            warning
                ? '빵값이 올라 사람들이 화가 났대요. 필수품부터 챙겨 두세요.'
                : '민란으로 필수품 값이 뛰었어요. 세금 징수도 멈췄대요.',
            0.75),
        sig(
            '선술집 항해자',
            warning
                ? '$port에서 민란 소문이 돌아요. 순찰이 줄었다는 말도 있어요.'
                : '$port 순찰이 무너져 해적이 늘었대요. 호위병을 챙기세요.',
            0.6),
        sig('행인', '항구 사람들 표정이 어두워요. 신뢰를 잃지 않게 조심하세요.', 0.5),
      ],
    SailGovernmentEventKind.crackdown => [
        sig(
            '항구 관리인',
            warning
                ? '해적 소탕 작전이 곧 시작돼요. 세금이 조금 오를 수 있습니다.'
                : '소탕 작전 중이에요. 순찰이 강해 해적이 숨었어요.',
            0.9),
        sig('시장 상인', '세금은 조금 올라도 바다가 안전하면 장사가 돼요.', 0.75),
        sig('선술집 항해자', '해적들이 먼 바다로 달아났대요. 지금이 건너기 좋아요.', 0.6),
      ],
  };
}
