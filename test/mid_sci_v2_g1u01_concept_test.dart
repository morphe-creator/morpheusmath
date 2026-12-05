// 중1 (1) 과학과 인류의 지속가능한 삶 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1_u01_sustainable.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u01_math/g1u01_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u01_math/g1u01_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u01_math/g1u01_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g1u01,
      grade: SciGrade.g1,
      prefix: 'u1',
      sources: g1u01Sources,
      plan: g1u01Plan,
      figureNames: kMidSciG1u01FigureNames,
      doers: const [],
      stills: const ['u1_diagram:inquiry', 'u1_graph:sugar', 'u1_diagram:vars', 'u1_diagram:tech', 'u1_diagram:cycle', 'u1_bars:cups', 'u1_chain:answer'],
      terms: const ['문제 인식', '가설', '탐구 설계', '자료 해석', '결론 도출', '독립 변인', '종속 변인', '통제 변인', '평균', '과학 기술', '지속가능한 발전', '재생 에너지', '자원 순환', '기후 변화'],
      advancedOnly: const ['탄소 중립', '전 과정 평가'],
      linksId: 'u1_links:11',
      prereq: g1u01Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g1u01Sources.values, ...g1u01Branches.values].join('\n');
        expect(all.contains('바꾸는 조건을 하나만'), isTrue, reason: '바꾸는 조건을 하나만');
        expect(all.contains('미래 세대'), isTrue, reason: '미래 세대');
        expect(all.contains('감소율'), isTrue, reason: '감소율');
        expect(all.contains('가설은 반드시 맞아야'), isFalse, reason: '가설은 반드시 맞아야');
        expect(all.contains('한 번만 재도 충분'), isFalse, reason: '한 번만 재도 충분');
      });
    },
  );
}
