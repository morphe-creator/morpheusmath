// 중2 (9) 지권의 변화 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/earth_crust_unit.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u09_math/g2u09_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u09_math/g2u09_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u09_math/g2u09_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: earthCrustUnit,
      grade: SciGrade.g2,
      prefix: 'u9',
      sources: g2u09Sources,
      plan: g2u09Plan,
      figureNames: kMidSciG2u09FigureNames,
      doers: const [],
      stills: const ['u9_diagram:layers', 'u9_diagram:grain', 'u9_diagram:cycle', 'u9_diagram:evidence', 'u9_graph:spread', 'u9_diagram:bound', 'u9_bars:quake', 'u9_chain:answer'],
      terms: const ['지구계', '지권', '지각', '맨틀', '외핵', '내핵', '광물', '조흔색', '화성암', '퇴적암', '변성암', '암석의 순환', '대륙이동설', '판게아', '판', '판의 경계', '지진대', '화산대', '해령', '해구'],
      advancedOnly: const ['맨틀 대류', '해저 확장설'],
      linksId: 'u9_links:11',
      prereq: g2u09Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g2u09Sources.values, ...g2u09Branches.values].join('\n');
        expect(all.contains('외핵은 액체'), isTrue, reason: '외핵은 액체');
        expect(all.contains('6400 ÷ 32 = 200'), isTrue, reason: '6400 ÷ 32 = 200');
        expect(all.contains('1년에 3 cm'), isTrue, reason: '1년에 3 cm');
        expect(all.contains('내핵은 액체'), isFalse, reason: '내핵은 액체');
        expect(all.contains('맨틀은 액체'), isFalse, reason: '맨틀은 액체');
      });
    },
  );
}
