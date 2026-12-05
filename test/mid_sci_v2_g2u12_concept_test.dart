// 중2 (12) 식물과 에너지 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2_u12_plants.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u12_math/g2u12_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u12_math/g2u12_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u12_math/g2u12_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g2u12,
      grade: SciGrade.g2,
      prefix: 'u12',
      sources: g2u12Sources,
      plan: g2u12Plan,
      figureNames: kMidSciG2u12FigureNames,
      doers: const [],
      stills: const ['u12_diagram:photosyn', 'u12_diagram:starch', 'u12_graph:sat', 'u12_graph:temp', 'u12_diagram:stoma', 'u12_bars:trans', 'u12_bars:o2', 'u12_diagram:day', 'u12_chain:answer'],
      terms: const ['광합성', '엽록체', '엽록소', '포도당', '산소', '이산화 탄소', '광포화', '증산 작용', '기공', '공변세포', '호흡', '녹말', '저장 기관'],
      advancedOnly: const ['명반응', '캘빈 회로'],
      linksId: 'u12_links:11',
      prereq: g2u12Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g2u12Sources.values, ...g2u12Branches.values].join('\n');
        expect(all.contains('물 + 이산화 탄소'), isTrue, reason: '물 + 이산화 탄소');
        expect(all.contains('낮과 밤 모두'), isTrue, reason: '낮과 밤 모두');
        expect(all.contains('12 − 2 = 10'), isTrue, reason: '12 − 2 = 10');
        expect(all.contains('식물은 호흡을 하지 않'), isFalse, reason: '식물은 호흡을 하지 않');
        expect(all.contains('밤에도 광합성'), isFalse, reason: '밤에도 광합성');
      });
    },
  );
}
