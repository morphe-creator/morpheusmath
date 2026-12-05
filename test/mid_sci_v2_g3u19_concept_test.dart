// 중3 (19) 운동과 에너지 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u19_motion.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u19_math/g3u19_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u19_math/g3u19_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u19_math/g3u19_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g3u19,
      grade: SciGrade.g3,
      prefix: 'u19',
      sources: g3u19Sources,
      plan: g3u19Plan,
      figureNames: kMidSciG3u19FigureNames,
      doers: const [],
      stills: const ['u19_graph:falld', 'u19_diagram:pendulum', 'u19_bars:brake', 'u19_chain:fall', 'u19_photo:0'],
      terms: const ['속력', '등속 운동', '평균 속력', '자유 낙하', '9.8', '일', '줄', '위치 에너지', '운동 에너지', '역학적 에너지', '기준면', '공기 저항'],
      advancedOnly: const ['½', 'mv²'],
      linksId: 'u19_links:11',
      prereq: g3u19Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g3u19Sources.values, ...g3u19Branches.values].join('\n');
        expect(all.contains('1 m/s = 3.6 km/h'), isTrue, reason: '1 m/s = 3.6 km/h');
        expect(all.contains('1초마다 9.8 m/s'), isTrue, reason: '1초마다 9.8 m/s');
        expect(all.contains('9.8 × 2 × 5 = 98 J'), isTrue, reason: '9.8 × 2 × 5 = 98 J');
        expect(all.contains('3 × 3 = 9배'), isTrue, reason: '3 × 3 = 9배');
        expect(all.contains('9.8 × 500 × 15 = 73500 J'), isTrue, reason: '9.8 × 500 × 15 = 73500 J');
        expect(all.contains('무거운 물체가 더 빨리 떨어진다.'), isFalse, reason: '무거운 물체가 더 빨리 떨어진다.');
        expect(all.contains('에너지가 사라졌어요'), isFalse, reason: '에너지가 사라졌어요');
      });
    },
  );
}
