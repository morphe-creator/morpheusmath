// 생성 파일: tool/prereq.py g3u21 로 content/g3u21_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';
import '../g1_u02_living.dart' show g1u02;
import '../g2_u13_animals.dart' show g2u13;

/// 단원 들어가기 전 연관 개념 O/X (5문장 · 60 % 이상이면 통과).
final g3u21Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '식물 세포와 동물 세포에는 모두 핵과 세포막이 있다.', isTrue: true, explain: '맞아요. 둘 다 있어요. 세포벽과 엽록체는 식물 세포에만 있어요.', conceptId: 'cell_parts'),
    MathPrereqItem(statement: '동물 세포에도 단단한 세포벽이 있다.', isTrue: false, explain: '세포벽은 식물 세포에만 있어요. 그래서 세포질이 나뉘는 방법이 동물과 식물이 달라요.', conceptId: 'cell_parts'),
    MathPrereqItem(statement: '세포의 핵에는 생명 활동을 조절하는 유전 물질이 들어 있다.', isTrue: true, explain: '맞아요. 이번 단원에서 그 유전 물질이 염색체 · DNA · 유전자라는 것을 배워요.', conceptId: 'nucleus'),
    MathPrereqItem(statement: '현미경의 배율을 높이면 시야에 보이는 세포의 수가 많아진다.', isTrue: false, explain: '배율을 높이면 크게 보이는 대신 보이는 범위가 좁아져 세포 수는 줄어요.', conceptId: 'microscope'),
    MathPrereqItem(statement: '동물의 몸은 세포 → 조직 → 기관 → 기관계 → 개체의 단계로 이루어진다.', isTrue: true, explain: '맞아요. 몸이 자란다는 것은 이 가장 작은 단위, 세포의 수가 늘어난다는 뜻이에요.', conceptId: 'organization'),
  ],
  concepts: [
    MathPrereqConcept(id: 'cell_parts', unitLabel: '중1 「생물의 구성과 다양성」', name: '세포의 구조', review: const [
      '식물 세포와 동물 세포 모두 핵, 세포막, 세포질이 있어요. 식물 세포에는 여기에 세포벽과 엽록체가 더 있어요.',
      '이번 단원에서 동물 세포는 세포막이 조여 나뉘고, 식물 세포는 세포벽 때문에 안쪽에 세포판이 생겨 나뉘는 까닭이 바로 이 차이예요.',
    ], linkLabel: '중1 「생물의 구성과 다양성」 개념정리 전체 보기', linkUnit: () => g1u02),
    MathPrereqConcept(id: 'nucleus', unitLabel: '중1 「생물의 구성과 다양성」', name: '핵과 유전 물질', review: const [
      '핵은 세포의 생명 활동을 조절하고, 그 안에 유전 물질이 들어 있어요.',
      '이번 단원에서는 핵 속 유전 물질이 염색체의 모습으로 뭉쳐 딸세포에 전해지는 과정을 봐요.',
    ], linkLabel: '중1 「생물의 구성과 다양성」 개념정리 전체 보기', linkUnit: () => g1u02),
    MathPrereqConcept(id: 'microscope', unitLabel: '중1 「생물의 구성과 다양성」', name: '현미경 관찰', review: const [
      '배율을 높이면 물체는 크게 보이지만 보이는 범위가 좁아지고 어두워져요. 그래서 보이는 세포 수는 줄어요.',
      '이번 단원의 양파 뿌리 끝 관찰도 낮은 배율로 분열하는 곳을 찾은 뒤 높은 배율로 자세히 봐요.',
    ], linkLabel: '중1 「생물의 구성과 다양성」 개념정리 전체 보기', linkUnit: () => g1u02),
    MathPrereqConcept(id: 'organization', unitLabel: '중2 「동물과 에너지」', name: '몸의 구성 단계', review: const [
      '동물의 몸은 세포가 모여 조직, 조직이 모여 기관, 기관이 모여 기관계, 기관계가 모여 하나의 개체가 돼요.',
      '이번 단원은 그 출발점인 세포가 어떻게 나뉘어 수가 늘고, 생식세포가 어떻게 만들어지는지 배워요.',
    ], linkLabel: '중2 「동물과 에너지」 개념정리 전체 보기', linkUnit: () => g2u13),
  ],
);
