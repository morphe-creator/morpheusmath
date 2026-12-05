// 중2 (13) 동물과 에너지 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2_u13_animals.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u13_math/g2u13_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u13_math/g2u13_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u13_math/g2u13_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g2u13,
      grade: SciGrade.g2,
      prefix: 'u13',
      sources: g2u13Sources,
      plan: g2u13Plan,
      figureNames: kMidSciG2u13FigureNames,
      doers: const [],
      stills: const ['u13_diagram:digest', 'u13_diagram:heart', 'u13_diagram:circ', 'u13_diagram:alveolus', 'u13_diagram:nephron', 'u13_graph:starch', 'u13_chain:answer'],
      terms: const ['영양소', '탄수화물', '단백질', '지방', '소화', '소화 효소', '아밀레이스', '펩신', '쓸개즙', '이자액', '융털', '심장', '심방', '심실', '판막', '동맥', '정맥', '모세 혈관', '적혈구', '백혈구', '혈소판', '혈장', '온몸 순환', '폐순환', '폐포', '가로막', '갈비뼈', '기체 교환', '배설', '콩팥', '요소', '사구체', '보먼주머니', '세뇨관', '여과', '재흡수', '분비', '세포 호흡', '기관계'],
      advancedOnly: const ['변성', '기질 특이성'],
      linksId: 'u13_links:11',
      prereq: g2u13Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g2u13Sources.values, ...g2u13Branches.values].join('\n');
        expect(all.contains('70 × 70 = 4900'), isTrue, reason: '70 × 70 = 4900');
        expect(all.contains('21 − 16 = 5'), isTrue, reason: '21 − 16 = 5');
        expect(all.contains('쓸개즙에는 소화 효소가 없'), isTrue, reason: '쓸개즙에는 소화 효소가 없');
        expect(all.contains('녹말 → 엿당 → 포도당'), isTrue, reason: '녹말 → 엿당 → 포도당');
        expect(all.contains('쓸개즙은 지방을 분해하는 효소'), isFalse, reason: '쓸개즙은 지방을 분해하는 효소');
        expect(all.contains('정맥혈은 파란색'), isFalse, reason: '정맥혈은 파란색');
      });
    },
  );
}
