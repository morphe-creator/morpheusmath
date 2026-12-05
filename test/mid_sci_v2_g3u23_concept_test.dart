// 중과 (23) 과학과 나의 미래 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u23_future.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u23_math/g3u23_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u23_math/g3u23_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u23_math/g3u23_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g3u23,
      grade: SciGrade.g3,
      prefix: 'u23',
      sources: g3u23Sources,
      plan: g3u23Plan,
      figureNames: kMidSciG3u23FigureNames,
      doers: const [],
      stills: const ['u23_diagram:fields', 'u23_diagram:fusion', 'u23_graph:jobs', 'u23_diagram:ethic', 'u23_diagram:steps', 'u23_bars:plan', 'u23_diagram:skills', 'u23_diagram:research', 'u23_chain:answer'],
      terms: const ['진로', '직업', '융합', '인공지능', '빅데이터', '과학적 사고력', '과학기술 윤리', '진로 탐색', '일자리 지수'],
      advancedOnly: const ['디지털 격차', '기술 영향 평가'],
      linksId: 'u23_links:11',
      prereq: g3u23Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g3u23Sources.values, ...g3u23Branches.values].join('\n');
        expect(all.contains('40 %'), isTrue, reason: '40 %');
        expect(all.contains('200분'), isTrue, reason: '200분');
        expect(all.contains('융합'), isTrue, reason: '융합');
        expect(all.contains('과학자만 과학'), isFalse, reason: '과학자만 과학');
        expect(all.contains('윤리는 연구와 상관'), isFalse, reason: '윤리는 연구와 상관');
      });
    },
  );
}
