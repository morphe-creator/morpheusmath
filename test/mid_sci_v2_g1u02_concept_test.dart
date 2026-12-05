// 중1 (2) 생물의 구성과 다양성 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1_u02_living.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u02_math/g1u02_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u02_math/g1u02_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u02_math/g1u02_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g1u02,
      grade: SciGrade.g1,
      prefix: 'u2',
      sources: g1u02Sources,
      plan: g1u02Plan,
      figureNames: kMidSciG1u02FigureNames,
      doers: const [],
      stills: const ['u2_diagram:cells', 'u2_diagram:levels', 'u2_diagram:scope', 'u2_diagram:diversity', 'u2_graph:bird', 'u2_bars:count', 'u2_chain:answer'],
      terms: const ['세포', '핵', '세포막', '세포벽', '엽록체', '미토콘드리아', '조직', '기관', '기관계', '조직계', '개체', '생물다양성', '종', '변이', '분류', '5계'],
      advancedOnly: const ['DNA 염기 서열', '3역'],
      linksId: 'u2_links:11',
      prereq: g1u02Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g1u02Sources.values, ...g1u02Branches.values].join('\n');
        expect(all.contains('세포 → 조직 → 기관 → 기관계 → 개체'), isTrue, reason: '세포 → 조직 → 기관 → 기관계 → 개체');
        expect(all.contains('번식 능력이 있는 자손'), isTrue, reason: '번식 능력이 있는 자손');
        expect(all.contains('종 · 속 · 과 · 목 · 강 · 문 · 계'), isTrue, reason: '종 · 속 · 과 · 목 · 강 · 문 · 계');
        expect(all.contains('동물 세포에도 세포벽이 있다'), isFalse, reason: '동물 세포에도 세포벽이 있다');
        expect(all.contains('종이 많을수록 개체 수가 많다'), isFalse, reason: '종이 많을수록 개체 수가 많다');
      });
    },
  );
}
