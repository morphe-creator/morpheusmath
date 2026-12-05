// 중1 (7) 태양계 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1_u07_solar.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u07_math/g1u07_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u07_math/g1u07_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u07_math/g1u07_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g1u07,
      grade: SciGrade.g1,
      prefix: 'u7',
      sources: g1u07Sources,
      plan: g1u07Plan,
      figureNames: kMidSciG1u07FigureNames,
      doers: const [],
      stills: const ['u7_diagram:planets', 'u7_diagram:sun', 'u7_graph:spot', 'u7_diagram:rotate', 'u7_bars:shift', 'u7_diagram:phase', 'u7_chain:answer'],
      terms: const ['태양계', '행성', '지구형 행성', '목성형 행성', '흑점', '쌀알 무늬', '홍염', '플레어', '코로나', '자전', '공전', '일주 운동', '북극성', '위상', '일식', '월식'],
      advancedOnly: const ['황도 12궁', '연주 시차'],
      linksId: 'u7_links:11',
      prereq: g1u07Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g1u07Sources.values, ...g1u07Branches.values].join('\n');
        expect(all.contains('1시간에 15°'), isTrue, reason: '1시간에 15°');
        expect(all.contains('하루에 약 1°'), isTrue, reason: '하루에 약 1°');
        expect(all.contains('약 11년'), isTrue, reason: '약 11년');
        expect(all.contains('흑점은 온도가 높아'), isFalse, reason: '흑점은 온도가 높아');
        expect(all.contains('별이 스스로 북극성을 돈다'), isFalse, reason: '별이 스스로 북극성을 돈다');
        expect(all.contains('지구 그림자 때문에 달 모양이 바뀐다'), isFalse, reason: '지구 그림자 때문에 달 모양이 바뀐다');
      });
    },
  );
}
