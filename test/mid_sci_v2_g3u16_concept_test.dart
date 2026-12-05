// 중과 (16) 화학 반응의 규칙성 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u16_reaction.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u16_math/g3u16_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u16_math/g3u16_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u16_math/g3u16_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g3u16,
      grade: SciGrade.g3,
      prefix: 'u16',
      sources: g3u16Sources,
      plan: g3u16Plan,
      figureNames: kMidSciG3u16FigureNames,
      doers: const [],
      stills: const ['u16_diagram:change', 'u16_diagram:atoms', 'u16_diagram:closed', 'u16_graph:mg', 'u16_diagram:cu', 'u16_bars:gas', 'u16_diagram:eq', 'u16_diagram:heat', 'u16_chain:answer'],
      terms: const ['물리 변화', '화학 변화', '질량 보존 법칙', '일정 성분비 법칙', '기체 반응 법칙', '화학 반응식', '발열 반응', '흡열 반응', '원자', '분자'],
      advancedOnly: const ['활성화 에너지', '엔탈피'],
      linksId: 'u16_links:11',
      prereq: g3u16Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g3u16Sources.values, ...g3u16Branches.values].join('\n');
        expect(all.contains('4 : 1'), isTrue, reason: '4 : 1');
        expect(all.contains('3 : 2'), isTrue, reason: '3 : 2');
        expect(all.contains('2 : 1 : 2'), isTrue, reason: '2 : 1 : 2');
        expect(all.contains('질량이 사라진다'), isFalse, reason: '질량이 사라진다');
        expect(all.contains('질량이 줄어든다'), isFalse, reason: '질량이 줄어든다');
      });
    },
  );
}
