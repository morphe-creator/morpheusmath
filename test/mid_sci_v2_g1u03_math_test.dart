// 중과 (3) 열 · 수학학습소 흐름: 공용 틀(mid_sci_v2_math_kit.dart) + 단원 고유 계산 · 용어 · 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1_u03_heat.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u03_math/g1u03_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u03_math/g1u03_math.dart';

import 'mid_sci_v2_math_kit.dart';

void main() {
  runSciMathUnitSuite(
    SciMathUnitCase(
      unit: g1u03,
      grade: SciGrade.g1,
      prefix: 'u03',
      sources: g1u03Sources,
      plan: g1u03Plan,
      figureNames: kMidSciG1u03FigureNames,
      doers: const [
        ('u03_particles:0,try', '가열하기'), ('u03_eq:try', '맞대기'), ('u03_conduct:0,try', '가열하기'), ('u03_convect:0,try', '켜 보기'),
        ('u03_radiate:0,try', '햇빛 비추기'), ('u03_heatlab:try', '가열하기'), ('u03_breeze:0,try', '바람 보기'), ('u03_ring:0,try', '구슬 가열하기'),
        ('u03_bimetal:0,try', '가열하기'),
      ],
      stills: const [
        'u03_graph', 'u03_graph:mix', 'u03_mix:80,200,20,100', 'u03_insulate', 'u03_bottle', 'u03_heatgraph', 'u03_bars', 'u03_states', 'u03_rail',
        'u03_links:11', 'u03_chain:bimetal', 'u03_contrast:sand', 'u03_whatif:spec',
      ],
      terms: const [
        '온도', '열', '입자 운동', '열평형', '시간-온도 그래프', '잃은 열', '얻은 열',
        '전도', '대류', '복사', '단열', '보온병', '진공', '이중창',
        '비열', 'kcal/(kg·°C)', '열량', '해풍', '육풍', '냉각수', '찜질팩',
        '열팽창', '바이메탈', '레일', '알코올 온도계', '기체 > 액체 > 고체',
        '전자기파', '적외선',
      ],
      advancedOnly: const ['전자기파', '적외선', '열화상', '4200', '4 °C에서 부피가 가장 작'],
      directAnswer: '60',
      linksId: 'u03_links:11',
    ),
    extra: () {
      test('계산: 열평형 온도 · 온도 변화', () {
        expect(u03MixTemp(80, 200, 20, 100), 60);
        expect(u03MixTemp(70, 100, 10, 200), 30);
        expect(u03MixTemp(80, 100, 20, 100), 50);
        expect(u03MixTemp(90, 200, 30, 200), 60);
        expect(u03DeltaT(10, 0.5, 1), 20);
        expect(u03DeltaT(4, 0.2, 2), closeTo(10, 1e-9));
        expect(u03DeltaT(60, 1, 2), 30);
      });
      test('사실 점검: 비열 정의(감사 오류 수정) · 차가움은 이동하지 않음 · 입자 크기 불변', () {
        final all = g1u03Sources.values.join('\n');
        expect(all.contains('어떤 물질 1 kg의 온도를 1 °C 높이는 데 필요한 열량'), isTrue);
        expect(all.contains('비열은 「온도가 변하는 정도」 그 자체가 아니에요'), isTrue);
        expect(all.contains('「차가움」이라는 에너지는 없어요'), isTrue);
        expect(all.contains('입자 하나하나가 커지는 것이 아니에요'), isTrue);
        expect(all.contains('물질이 없는 곳에서도'), isTrue);
      });
    },
  );
}
