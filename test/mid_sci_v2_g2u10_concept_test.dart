// 중2 (10) 빛과 파동 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2_u10_light_wave.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u10_math/g2u10_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u10_math/g2u10_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u10_math/g2u10_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g2u10,
      grade: SciGrade.g2,
      prefix: 'u10',
      sources: g2u10Sources,
      plan: g2u10Plan,
      figureNames: kMidSciG2u10FigureNames,
      doers: const [],
      stills: const ['u10_diagram:reflect', 'u10_diagram:lens', 'u10_graph:wave', 'u10_bars:sound', 'u10_chain:answer'],
      terms: const ['광원', '반사', '법선', '입사각', '반사각', '정반사', '난반사', '굴절', '볼록 렌즈', '오목 렌즈', '볼록 거울', '오목 거울', '빛의 삼원색', '빛의 합성', '화소', '파동', '매질', '진폭', '파장', '진동수', '음색'],
      advancedOnly: const ['굴절률', '스넬', '초점 거리'],
      linksId: 'u10_links:11',
      prereq: g2u10Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g2u10Sources.values, ...g2u10Branches.values].join('\n');
        expect(all.contains('입사각과 반사각은 항상 같아'), isTrue, reason: '입사각과 반사각은 항상 같아');
        expect(all.contains('90° − 60° = 30°'), isTrue, reason: '90° − 60° = 30°');
        expect(all.contains('빨간빛 + 초록빛 = 노란빛'), isTrue, reason: '빨간빛 + 초록빛 = 노란빛');
        expect(all.contains('340 × 2 = 680 m'), isTrue, reason: '340 × 2 = 680 m');
        expect(all.contains('5 − 1 = 4 cm'), isTrue, reason: '5 − 1 = 4 cm');
        expect(all.contains('눈에서 빛이 나와 물체를 비춘다'), isFalse, reason: '눈에서 빛이 나와 물체를 비춘다');
        expect(all.contains('빛을 모두 섞으면 검정'), isFalse, reason: '빛을 모두 섞으면 검정');
      });
    },
  );
}
