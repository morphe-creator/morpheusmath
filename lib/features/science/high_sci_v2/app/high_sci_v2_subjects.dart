/// 고등 선택과학 v2 과목 목록 (2026-12-04 PC 이식).
///
/// - 일반선택 4과목: 물리학Ⅰ · 화학Ⅰ · 생명과학Ⅰ · 지구과학Ⅰ (각 6단원 = 24단원)
/// - 진로선택 1과목: 역학과 에너지 (6단원, 역학-01 · 02 실험실 포함)
/// - 합계 5과목 30단원.
///
/// 기존 과학학습소(`AppRoutes.scienceTraining`)의 물리 숲 · 「역학과 에너지」(P-EY-*) 지도와
/// 고등 통합과학(29단원)은 건드리지 않는다. 이 학습소는 과학학습실 칠판 「고등 선택과학」에서 연다.
library;

import 'package:flutter/material.dart';

import '../mech_units/catalog.dart' as mech;
import '../template/spec.dart';
import '../units/catalog.dart' as sci;

enum HighSciV2Track {
  general('일반선택'),
  career('진로선택');

  const HighSciV2Track(this.label);
  final String label;
}

class HighSciV2Subject {
  const HighSciV2Subject({required this.id, required this.area, required this.track, required this.units, required this.contentGrade});

  /// 저장 · 보상 · 이용권 키에 쓰는 짧은 id
  final String id;
  final SciArea area;
  final HighSciV2Track track;
  final List<UnitSpec> units;

  /// 보상 학년 번호(고2 = 11). 내 학년보다 낮으면 구슬 · 별빛 결정이 없다(복습 전용).
  final int contentGrade;

  /// 화면 이름 (물리학Ⅰ · 화학Ⅰ · 생명과학Ⅰ · 지구과학Ⅰ · 역학과 에너지)
  String get label => area.deepSubject == '물리Ⅰ' ? '물리학Ⅰ' : area.deepSubject;
  Color get color => area.color;
}

final List<HighSciV2Subject> highSciV2Subjects = [
  HighSciV2Subject(id: 'physics1', area: SciArea.physics, track: HighSciV2Track.general, units: sci.physics1, contentGrade: 11),
  HighSciV2Subject(id: 'chemistry1', area: SciArea.chemistry, track: HighSciV2Track.general, units: sci.chemistry1, contentGrade: 11),
  HighSciV2Subject(id: 'life1', area: SciArea.life, track: HighSciV2Track.general, units: sci.life1, contentGrade: 11),
  HighSciV2Subject(id: 'earth1', area: SciArea.earth, track: HighSciV2Track.general, units: sci.earth1, contentGrade: 11),
  HighSciV2Subject(id: 'mech', area: SciArea.mechanics, track: HighSciV2Track.career, units: mech.mechEnergy, contentGrade: 11),
];

/// 연결된 모든 단원(과목 순서)
List<UnitSpec> get highSciV2AllUnits => [for (final s in highSciV2Subjects) ...s.units];

HighSciV2Subject highSciV2SubjectOf(UnitSpec u) => highSciV2Subjects.firstWhere((s) => s.area == u.area);

/// 단원 id: `high_sci_v2:<배지>` (예: `high_sci_v2:물리1-01`, `high_sci_v2:역학-02`).
/// 기존 과학학습소(P-EY-*) · 통합과학 · 중등 과학 키와 겹치지 않는다.
String highSciV2UnitId(UnitSpec u) => 'high_sci_v2:${u.badge}';
