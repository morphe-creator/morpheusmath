/// 고등 사회학습소(v2) 과목 · 트랙 목록.
///
/// - 사회 탐구 5과목(통합사회 10 · 생활과 윤리 7 · 사회·문화 6 · 정치와 법 7 · 경제 7 = 37단원)
/// - 역사 선택 2과목(동아시아사 6 · 세계사 6 = 12단원, 인터랙션 4종)
/// - 한국사 · 지리 3과목(한국사 6 · 한국지리 6 · 세계지리 6 = 18단원, 인터랙션 6종, T-170 2026-12-04 연결)
/// - 합계 10과목 67단원. 준비 중 과목 없음([highSocV2PendingSubjects]는 비어 있다).
///
/// 새 한국사 6단원은 호롱이 이야기 · 체험 버전이다. 기존 앱 중 · 고등 한국사(연표 · 암기 · 모의시험)는 그대로 둔다.
///
/// 기존 고등 통합사회(29단원, `AppRoutes.socialIntegrated`)와 중2 세계사 데이터는 건드리지 않는다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/catalog.dart' as hg;
import 'package:morpheusmath/features/social/high_v2/history_units/catalog.dart' as hist;
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/units/catalog.dart' as soc;

enum HighSocV2Track {
  social('사회 탐구'),
  history('역사 선택'),
  koreaGeo('한국사 · 지리');

  const HighSocV2Track(this.label);
  final String label;
}

class HighSocV2Subject {
  const HighSocV2Subject({required this.id, required this.area, required this.track, required this.units, required this.contentGrade});

  /// 저장 · 보상 키에 쓰는 짧은 id
  final String id;
  final SubjArea area;
  final HighSocV2Track track;
  final List<UnitSpec> units;

  /// 보상 학년 번호(고1 = 10, 고2 = 11). 내 학년보다 낮으면 구슬 · 별빛 결정이 없다(복습 전용).
  final int contentGrade;

  String get label => area.label;
  Color get color => area.color;
}

/// 준비 중 과목 자리(감수 후 연결). 지금은 비어 있다.
class HighSocV2PendingSubject {
  const HighSocV2PendingSubject(this.label, this.unitCount, this.track);
  final String label;
  final int unitCount;
  final HighSocV2Track track;
}

final List<HighSocV2Subject> highSocV2Subjects = [
  HighSocV2Subject(id: 'tongsa', area: SubjArea.tongsa, track: HighSocV2Track.social, units: soc.tongsaUnits, contentGrade: 10),
  HighSocV2Subject(id: 'ethics', area: SubjArea.ethics, track: HighSocV2Track.social, units: soc.ethicsUnits, contentGrade: 11),
  HighSocV2Subject(id: 'soccul', area: SubjArea.soccul, track: HighSocV2Track.social, units: soc.socculUnits, contentGrade: 11),
  HighSocV2Subject(id: 'polilaw', area: SubjArea.polilaw, track: HighSocV2Track.social, units: soc.polilawUnits, contentGrade: 11),
  HighSocV2Subject(id: 'econ', area: SubjArea.econ, track: HighSocV2Track.social, units: soc.econUnits, contentGrade: 11),
  HighSocV2Subject(id: 'eastasia', area: SubjArea.eastasia, track: HighSocV2Track.history, units: hist.eastasiaUnits, contentGrade: 11),
  HighSocV2Subject(id: 'worldhist', area: SubjArea.worldhist, track: HighSocV2Track.history, units: hist.worldhistUnits, contentGrade: 11),
  HighSocV2Subject(id: 'korhist', area: SubjArea.korhist, track: HighSocV2Track.koreaGeo, units: hg.korhistUnits, contentGrade: 10),
  HighSocV2Subject(id: 'korgeo', area: SubjArea.korgeo, track: HighSocV2Track.koreaGeo, units: hg.korgeoUnits, contentGrade: 11),
  HighSocV2Subject(id: 'worldgeo', area: SubjArea.worldgeo, track: HighSocV2Track.koreaGeo, units: hg.worldgeoUnits, contentGrade: 11),
];

const List<HighSocV2PendingSubject> highSocV2PendingSubjects = [];

/// 연결된 모든 단원(과목 순서)
List<UnitSpec> get highSocV2AllUnits => [for (final s in highSocV2Subjects) ...s.units];

HighSocV2Subject highSocV2SubjectOf(UnitSpec u) => highSocV2Subjects.firstWhere((s) => s.area == u.area);

/// 단원 id: `high_soc_v2:<배지>` (예: `high_soc_v2:통사1-01`). 기존 통합사회 · 중등 사회 키와 겹치지 않는다.
String highSocV2UnitId(UnitSpec u) => 'high_soc_v2:${u.badge}';
