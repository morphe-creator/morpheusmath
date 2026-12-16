/// 「우리 고장 배치하기」 공용 마을 계획 게임 — 판 설계(스펙) + 점수 규칙 엔진 (UX v2 · 큰 지도판).
///
/// 판은 배경 WebP 한 장([ElemSocTownPlanSpec.mapAsset]) 위에 정규화 좌표(0.0~1.0)로 적는다.
/// 같은 위젯(`ElemSocTownPlannerScreen`)으로 다른 단원(고장·환경·지역 계획 등)의 판도 만들 수 있다.
///
/// - 부지(lot)는 지도 위 좌표 (x, y) 와 성격 표시(tags: quiet/center/roadside/upstream …)를 가진다.
/// - 거리는 지도 높이를 1로 본 실제 거리(가로는 [ElemSocTownPlanSpec.mapAspect] 배)로 잰다.
///   가까움(near) = 거리가 [ElemSocTownPlanSpec.nearDist] 이하(조건마다 `within` 으로 바꿀 수 있다).
/// - 규칙은 조건이 모두 맞을 때 점수 항목에 더하거나 빼고, 주민 말풍선을 띄운다.
/// - 규칙에 꼭 필요한 건물이 아직 판에 없으면 그 규칙은 건너뛴다(놓는 동안 실시간으로 바뀐다).
///   「멀리 있다(notNear)」의 상대 건물은 아직 없으면 멀리 있는 것으로 본다.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// 지도 위 작은 이름표(그림에는 글자가 없어서 위젯이 덧그린다. 예: 「뒷산」, 「큰길」).
class ElemSocMapLabel {
  const ElemSocMapLabel(this.text, this.x, this.y);

  final String text;

  /// 정규화 좌표(0~1, 이름표 가운데).
  final double x;
  final double y;
}

/// 건물을 놓을 수 있는 부지 한 곳(지도 위 정규화 좌표).
class ElemSocLot {
  const ElemSocLot(this.id, this.x, this.y, this.hint, this.tags);

  final String id;

  /// 지도 왼쪽 위가 (0, 0), 오른쪽 아래가 (1, 1).
  final double x;
  final double y;

  /// 부지 이름(예: 「강변 산책로」). 지도·안내 글에 보여 준다.
  final String hint;
  final Set<String> tags;

  /// 지도 높이를 1로 본 거리. 가로 길이는 [aspect](가로÷세로)배.
  double distance(ElemSocLot o, double aspect) {
    final dx = (x - o.x) * aspect;
    final dy = y - o.y;
    return math.sqrt(dx * dx + dy * dy);
  }
}

/// 놓을 건물 타일.
class ElemSocBuilding {
  const ElemSocBuilding(this.id, this.name, this.emoji);

  final String id;
  final String name;
  final String emoji;
}

/// 점수 항목(0~100으로 자른다).
class ElemSocPlanCategory {
  const ElemSocPlanCategory(this.id, this.name, this.emoji, {this.base = 50});

  final String id;
  final String name;
  final String emoji;
  final int base;
}

enum ElemSocCondKind { near, notNear, inZone, notInZone }

/// 규칙 조건 하나.
class ElemSocCond {
  /// [within]: 가깝다고 보는 거리(없으면 판의 [ElemSocTownPlanSpec.nearDist]). 소음처럼 멀리 퍼지는 것은 더 크게 적는다.
  const ElemSocCond.near(this.a, String this.b, {this.within})
      : kind = ElemSocCondKind.near,
        zone = null;
  const ElemSocCond.notNear(this.a, String this.b, {this.within})
      : kind = ElemSocCondKind.notNear,
        zone = null;
  const ElemSocCond.inZone(this.a, String this.zone)
      : kind = ElemSocCondKind.inZone,
        b = null,
        within = null;
  const ElemSocCond.notInZone(this.a, String this.zone)
      : kind = ElemSocCondKind.notInZone,
        b = null,
        within = null;

  final ElemSocCondKind kind;
  final String a;
  final String? b;
  final String? zone;
  final double? within;

  /// 조건에 나오는 건물 전부.
  Set<String> get buildings => {a, ?b};

  /// 이 조건을 따지려면 판에 꼭 있어야 하는 건물. 「멀리 있다(notNear)」는 [b]가 아직 없어도 참이다.
  Set<String> get required => kind == ElemSocCondKind.near ? {a, ?b} : {a};
}

/// 위치 규칙: 조건이 모두 맞으면 [category]에 [delta]를 더하고 [speaker]가 [say]를 말한다.
class ElemSocPlanRule {
  const ElemSocPlanRule({
    required this.id,
    required this.when,
    required this.category,
    required this.delta,
    required this.speaker,
    required this.speakerEmoji,
    required this.say,
  });

  final String id;
  final List<ElemSocCond> when;
  final String category;
  final int delta;
  final String speaker;
  final String speakerEmoji;
  final String say;

  bool get positive => delta > 0;
}

/// 등급 기준(총점 이상).
class ElemSocPlanGradeCut {
  const ElemSocPlanGradeCut(this.letter, this.min, this.title);

  final String letter;
  final int min;
  final String title;
}

const kElemSocPlanDefaultCuts = [
  ElemSocPlanGradeCut('S', 90, '모두가 행복한 고장!'),
  ElemSocPlanGradeCut('A', 75, '살기 좋은 고장이에요'),
  ElemSocPlanGradeCut('B', 55, '조금만 더 바꿔 봐요'),
  ElemSocPlanGradeCut('C', 0, '주민들의 말을 들어 봐요'),
];

/// 게임 판 전체 설계.
class ElemSocTownPlanSpec {
  const ElemSocTownPlanSpec({
    required this.id,
    required this.unitId,
    required this.title,
    required this.intro,
    required this.mapAsset,
    required this.mapAspect,
    this.nearDist = 0.30,
    this.labels = const [],
    required this.lots,
    required this.buildings,
    required this.categories,
    required this.rules,
    this.cuts = kElemSocPlanDefaultCuts,
    this.wrapUp = '',
  });

  final String id;
  final String unitId;
  final String title;
  final String intro;

  /// 배경 지도 WebP 경로(글자 없는 조감 그림).
  final String mapAsset;

  /// 지도 그림의 가로÷세로(예: 1.6 = 16:10).
  final double mapAspect;

  /// 「가깝다」로 보는 기본 거리(지도 높이 = 1).
  final double nearDist;
  final List<ElemSocMapLabel> labels;
  final List<ElemSocLot> lots;
  final List<ElemSocBuilding> buildings;
  final List<ElemSocPlanCategory> categories;
  final List<ElemSocPlanRule> rules;
  final List<ElemSocPlanGradeCut> cuts;

  /// 결과 화면에서 정리해 주는 한 줄(배운 점).
  final String wrapUp;

  ElemSocLot lot(String id) => lots.firstWhere((l) => l.id == id);
  ElemSocBuilding building(String id) => buildings.firstWhere((b) => b.id == id);
}

/// 주민 한마디(규칙이 맞았을 때).
@immutable
class ElemSocPlanOpinion {
  const ElemSocPlanOpinion(this.rule);

  final ElemSocPlanRule rule;
  bool get positive => rule.positive;
}

/// 점수 계산 결과.
@immutable
class ElemSocPlanResult {
  const ElemSocPlanResult({
    required this.scores,
    required this.total,
    required this.grade,
    required this.opinions,
    required this.complete,
  });

  /// 항목 id → 0~100.
  final Map<String, int> scores;

  /// 항목 평균(반올림).
  final int total;
  final ElemSocPlanGradeCut grade;
  final List<ElemSocPlanOpinion> opinions;

  /// 건물을 모두 놓았는지.
  final bool complete;
}

/// 배치(건물 id → 땅 id)를 채점한다. 순수 함수라 화면 없이 시험할 수 있다.
ElemSocPlanResult elemSocEvaluatePlan(ElemSocTownPlanSpec spec, Map<String, String> placement) {
  final lots = {for (final l in spec.lots) l.id: l};
  ElemSocLot? at(String building) {
    final id = placement[building];
    return id == null ? null : lots[id];
  }

  bool holds(ElemSocCond c) {
    final a = at(c.a)!;
    switch (c.kind) {
      case ElemSocCondKind.near:
        return a.distance(at(c.b!)!, spec.mapAspect) <= (c.within ?? spec.nearDist);
      case ElemSocCondKind.notNear:
        final b = at(c.b!);
        return b == null || a.distance(b, spec.mapAspect) > (c.within ?? spec.nearDist);
      case ElemSocCondKind.inZone:
        return a.tags.contains(c.zone);
      case ElemSocCondKind.notInZone:
        return !a.tags.contains(c.zone);
    }
  }

  final raw = {for (final c in spec.categories) c.id: c.base};
  final opinions = <ElemSocPlanOpinion>[];
  for (final r in spec.rules) {
    final needed = {for (final c in r.when) ...c.required};
    if (!needed.every((b) => at(b) != null)) continue;
    if (!r.when.every(holds)) continue;
    raw[r.category] = (raw[r.category] ?? 0) + r.delta;
    opinions.add(ElemSocPlanOpinion(r));
  }
  final scores = {for (final e in raw.entries) e.key: e.value.clamp(0, 100)};
  final total = scores.isEmpty ? 0 : (scores.values.reduce((a, b) => a + b) / scores.length).round();
  final grade = spec.cuts.firstWhere((c) => total >= c.min, orElse: () => spec.cuts.last);
  final complete = spec.buildings.every((b) => placement.containsKey(b.id));
  return ElemSocPlanResult(scores: scores, total: total, grade: grade, opinions: opinions, complete: complete);
}
