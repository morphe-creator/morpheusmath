// 중과 (18) 수권과 해수의 순환 · 개념 흐름(rest): 공용 틀(mid_sci_v2_rest_concept_kit.dart) + 단원 고유 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u18_ocean.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u18_math/g3u18_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u18_math/g3u18_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u18_math/g3u18_prereq.g.dart';

import 'mid_sci_v2_rest_concept_kit.dart';

void main() {
  runSciConceptUnitSuite(
    SciConceptUnitCase(
      unit: g3u18,
      grade: SciGrade.g3,
      prefix: 'u18',
      sources: g3u18Sources,
      plan: g3u18Plan,
      figureNames: kMidSciG3u18FigureNames,
      doers: const [],
      stills: const ['u18_bars:water', 'u18_diagram:ratio', 'u18_diagram:salt', 'u18_graph:temp', 'u18_diagram:layers', 'u18_diagram:current', 'u18_diagram:curdef', 'u18_diagram:lat', 'u18_chain:answer'],
      terms: const ['수권', '해수', '빙하', '지하수', '염분', '염분비 일정 법칙', '혼합층', '수온 약층', '심해층', '표층 해류', '난류', '한류'],
      advancedOnly: const ['열염 순환', '심층 순환'],
      linksId: 'u18_links:11',
      prereq: g3u18Prereq,
    ),
    extra: () {
      test('사실 점검(원고 속 정확한 표현)', () {
        final all = [...g3u18Sources.values, ...g3u18Branches.values].join('\n');
        expect(all.contains('97 %'), isTrue, reason: '97 %');
        expect(all.contains('35 psu'), isTrue, reason: '35 psu');
        expect(all.contains('4 : 1'), isTrue, reason: '4 : 1');
        expect(all.contains('염류의 비율이 달라진다'), isFalse, reason: '염류의 비율이 달라진다');
        expect(all.contains('수온 약층에서 수온이 일정'), isFalse, reason: '수온 약층에서 수온이 일정');
      });
    },
  );
}
