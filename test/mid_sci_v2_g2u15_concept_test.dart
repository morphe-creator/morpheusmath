// 중2 (15) 별과 우주 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2_u15_stars.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u15_math/g2u15_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u15_math/g2u15_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u15_math/g2u15_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g2u15,
      grade: SciGrade.g2,
      prefix: 'u15',
      sources: g2u15Sources,
      plan: g2u15Plan,
      figureNames: kMidSciG2u15FigureNames,
      doers: const [],
      stills: const ['u15_diagram:parallax', 'u15_bars:bright', 'u15_diagram:mag', 'u15_diagram:color', 'u15_diagram:galaxy', 'u15_diagram:hier', 'u15_diagram:balloon', 'u15_graph:hub', 'u15_chain:answer'],
      terms: const ['연주 시차', '파섹', '광년', '겉보기 등급', '절대 등급', '표면 온도', '우리은하', '성운', '성단', '은하', '외부 은하', '팽창하는 우주', '허블 법칙'],
      advancedOnly: const ['빅뱅', '우주 배경 복사'],
      linksId: 'u15_links:11',
      prereq: g2u15Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g2u15Sources.values, ...g2u15Branches.values].join('\n');
        expect(all.contains('1 ÷ 연주 시차'), isTrue, reason: '1 ÷ 연주 시차');
        expect(all.contains('9분의 1'), isTrue, reason: '9분의 1');
        expect(all.contains('표면 온도가 높은'), isTrue, reason: '표면 온도가 높은');
        expect(all.contains('별은 모두 같은 색'), isFalse, reason: '별은 모두 같은 색');
        expect(all.contains('지구가 우주의 중심'), isFalse, reason: '지구가 우주의 중심');
      });
    },
  );
}
