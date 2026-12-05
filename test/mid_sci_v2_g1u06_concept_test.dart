// 중1 (6) 기체의 성질 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1_u06_gas.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u06_math/g1u06_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u06_math/g1u06_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u06_math/g1u06_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g1u06,
      grade: SciGrade.g1,
      prefix: 'u6',
      sources: g1u06Sources,
      plan: g1u06Plan,
      figureNames: kMidSciG1u06FigureNames,
      doers: const [],
      stills: const ['u6_diagram:collide', 'u6_diagram:syringe', 'u6_graph:boyle', 'u6_graph:charles', 'u6_bars:press', 'u6_chain:answer'],
      terms: const ['기체', '입자', '압력', '충돌', '부피', '온도', '보일 법칙', '샤를 법칙', '반비례', '대기압', '기압', '입자 운동'],
      advancedOnly: const ['절대 온도', '이상 기체'],
      linksId: 'u6_links:11',
      prereq: g1u06Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g1u06Sources.values, ...g1u06Branches.values].join('\n');
        expect(all.contains('압력과 부피의 곱은 일정'), isTrue, reason: '압력과 부피의 곱은 일정');
        expect(all.contains('1 °C 올라갈 때마다'), isTrue, reason: '1 °C 올라갈 때마다');
        expect(all.contains('30 ÷ 10 = 3'), isTrue, reason: '30 ÷ 10 = 3');
        expect(all.contains('기체 입자 자체가 커진다'), isFalse, reason: '기체 입자 자체가 커진다');
        expect(all.contains('온도가 2배가 되면 부피도 2배'), isFalse, reason: '온도가 2배가 되면 부피도 2배');
      });
    },
  );
}
