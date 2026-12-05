// 중과 (14) 전기와 자기 · 수학학습소 흐름: 공용 틀(mid_sci_v2_math_kit.dart) + 단원 고유 계산 · 용어 · 사실 점검.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2_u14_electricity.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u14_math/g2u14_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u14_math/g2u14_math.dart';

import 'mid_sci_v2_math_kit.dart';

void main() {
  runSciMathUnitSuite(
    SciMathUnitCase(
      unit: g2u14,
      grade: SciGrade.g2,
      prefix: 'u14',
      sources: g2u14Sources,
      plan: g2u14Plan,
      figureNames: kMidSciG2u14FigureNames,
      doers: const [
        ('u14_rub:try', '문지르기'), ('u14_scope:0,try', '가까이 가져가기'), ('u14_water:1,try', '물 흘리기'), ('u14_circuit:3,try', '스위치 닫기'),
        ('u14_series:0,try', '전구 하나 빼기'), ('u14_wire:0,try', '전류 흘리기'), ('u14_swing:0,try', '전류 흘리기'), ('u14_motor:try', '전동기 돌리기'),
      ],
      stills: const ['u14_rub:end', 'u14_circuit:6', 'u14_circuit:3', 'u14_iv', 'u14_energy', 'u14_bars', 'u14_bars:led', 'u14_coil', 'u14_links:11', 'u14_chain:motor', 'u14_contrast:magnetism', 'u14_whatif:power'],
      terms: const [
        '마찰 전기', '대전', '대전체', '전자', '원자핵', '전기력', '인력', '척력', '정전기 유도', '검전기', '금속박',
        '전류', '전압', '저항', '옴의 법칙', '물 흐름 모형', '전류계', '전압계', '회로도', '도체', '부도체', '반도체', '니크롬선', '길이', '굵기',
        '직렬연결', '병렬연결', '소비 전력', '전력량', 'kWh', '열에너지', '빛에너지', '운동 에너지', '소리 에너지', 'LED', '대기 전력',
        '자기장', '나침반', '코일', '전자석', '전동기', '스피커', '자기 부상', '정류자',
        '쿨롱', '합성 저항', '전자기 유도',
      ],
      advancedOnly: const ['쿨롱', '합성 저항', '전자기 유도', '유도 전류', '제곱에 반비례'],
      directAnswer: '600',
      linksId: 'u14_links:11',
    ),
    extra: () {
      test('계산: 옴의 법칙 · 전력량 · 그림 값', () {
        expect(u14CurrentMa(3, 20), 150);
        expect(u14CurrentMa(12, 20), 600);
        expect(u14CurrentMa(6, 30), 200);
        expect(u14Wh(40, 3), 120);
        expect(u14Wh(10, 5) * 30, 1500);
      });
      test('사실 점검: 전동기 = 자기장 속 전류가 받는 힘(전자석과 구분) · 전류 방향 약속', () {
        final all = g2u14Sources.values.join('\n');
        expect(all.contains('전자는 전류와 반대 방향'), isTrue);
        expect(all.contains('자기장 안에 놓인 도선에 전류가 흐르면 도선이 힘을 받아요'), isTrue);
        expect(all.contains('전자석은 전류가 자기장을 「만드는」 것'), isTrue);
      });
    },
  );
}
