// 중1 (4) 물질의 상태 변화 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1_u04_states.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u04_math/g1u04_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u04_math/g1u04_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u04_math/g1u04_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g1u04,
      grade: SciGrade.g1,
      prefix: 'u4',
      sources: g1u04Sources,
      plan: g1u04Plan,
      figureNames: kMidSciG1u04FigureNames,
      doers: const [],
      stills: const ['u4_diagram:diffuse', 'u4_diagram:states', 'u4_diagram:cycle', 'u4_graph:melt', 'u4_bars:evap', 'u4_chain:answer'],
      terms: const ['입자', '확산', '증발', '고체', '액체', '기체', '융해', '응고', '기화', '액화', '승화', '녹는점', '어는점', '끓는점', '질량', '부피', '열에너지', '흡수', '방출'],
      advancedOnly: const ['분자 사이의 힘', '수소 결합'],
      linksId: 'u4_links:11',
      prereq: g1u04Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g1u04Sources.values, ...g1u04Branches.values].join('\n');
        expect(all.contains('녹는점과 어는점은 같아'), isTrue, reason: '녹는점과 어는점은 같아');
        expect(all.contains('15 ÷ 5 = 3'), isTrue, reason: '15 ÷ 5 = 3');
        expect(all.contains('질량은 변하지 않아'), isTrue, reason: '질량은 변하지 않아');
        expect(all.contains('기체 입자 하나하나가 커진다'), isFalse, reason: '기체 입자 하나하나가 커진다');
        expect(all.contains('얼음이 녹으면 질량이 줄어든다'), isFalse, reason: '얼음이 녹으면 질량이 줄어든다');
      });
    },
  );
}
