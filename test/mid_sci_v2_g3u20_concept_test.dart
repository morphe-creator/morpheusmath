// 중과 (20) 자극과 반응 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u20_stimulus.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u20_math/g3u20_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u20_math/g3u20_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u20_math/g3u20_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g3u20,
      grade: SciGrade.g3,
      prefix: 'u20',
      sources: g3u20Sources,
      plan: g3u20Plan,
      figureNames: kMidSciG3u20FigureNames,
      doers: const [],
      stills: const ['u20_diagram:path', 'u20_diagram:neuron', 'u20_diagram:nsys', 'u20_diagram:reflex', 'u20_graph:sugar', 'u20_diagram:horm', 'u20_diagram:homeo', 'u20_diagram:ruler', 'u20_chain:answer'],
      terms: const ['감각 기관', '자극', '뉴런', '감각 신경', '운동 신경', '연합 뉴런', '중추 신경계', '말초 신경계', '반사', '호르몬', '인슐린', '항상성'],
      advancedOnly: const ['음성 되먹임', '길항 작용'],
      linksId: 'u20_links:11',
      prereq: g3u20Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g3u20Sources.values, ...g3u20Branches.values].join('\n');
        expect(all.contains('25 cm'), isTrue, reason: '25 cm');
        expect(all.contains('20 cm'), isTrue, reason: '20 cm');
        expect(all.contains('통점'), isTrue, reason: '통점');
        expect(all.contains('반사는 대뇌'), isFalse, reason: '반사는 대뇌');
        expect(all.contains('호르몬은 신경을 통해'), isFalse, reason: '호르몬은 신경을 통해');
      });
    },
  );
}
