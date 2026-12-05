// 중과 (22) 재해·재난과 안전 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u22_disaster.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u22_math/g3u22_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u22_math/g3u22_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u22_math/g3u22_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g3u22,
      grade: SciGrade.g3,
      prefix: 'u22',
      sources: g3u22Sources,
      plan: g3u22Plan,
      figureNames: kMidSciG3u22FigureNames,
      doers: const [],
      stills: const ['u22_diagram:type', 'u22_diagram:waves', 'u22_diagram:ps', 'u22_graph:dist', 'u22_graph:river', 'u22_bars:tsu', 'u22_diagram:typh', 'u22_diagram:act', 'u22_chain:answer'],
      terms: const ['재해', '재난', '자연 재난', '사회 재난', '진원', '진앙', 'P파', 'S파', 'PS시', '태풍', '집중 호우', '쓰나미'],
      advancedOnly: const ['재해 지도', '조기 경보 시스템'],
      linksId: 'u22_links:11',
      prereq: g3u22Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g3u22Sources.values, ...g3u22Branches.values].join('\n');
        expect(all.contains('초속 6 km'), isTrue, reason: '초속 6 km');
        expect(all.contains('초속 3 km'), isTrue, reason: '초속 3 km');
        expect(all.contains('초속 200 m'), isTrue, reason: '초속 200 m');
        expect(all.contains('S파가 더 빠르'), isFalse, reason: 'S파가 더 빠르');
        expect(all.contains('쓰나미는 수심이 얕을수록 빠르'), isFalse, reason: '쓰나미는 수심이 얕을수록 빠르');
      });
    },
  );
}
