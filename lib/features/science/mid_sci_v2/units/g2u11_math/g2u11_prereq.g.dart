// 생성 파일: tool/prereq.py g2u11 로 content/g2u11_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';
import '../g1_u04_states.dart' show g1u04;
import '../g2_u08_properties.dart' show g2u08;

/// 단원 들어가기 전 연관 개념 O/X (5문장 · 60 % 이상이면 통과).
final g2u11Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '공기는 한 가지 물질로만 이루어진 순물질이다.', isTrue: false, explain: '공기는 질소 · 산소 · 아르곤 등이 섞인 혼합물이에요.', conceptId: 'pure_mix'),
    MathPrereqItem(statement: '혼합물은 섞인 각 물질의 성질이 그대로 남아 있다.', isTrue: true, explain: '맞아요. 섞기만 해서 성질이 그대로라, 밀도나 끓는점 차로 다시 나눌 수 있어요.', conceptId: 'pure_mix'),
    MathPrereqItem(statement: '물이 수증기가 되면 물 입자 하나하나가 커진다.', isTrue: false, explain: '입자의 크기는 그대로이고, 입자 사이의 거리가 멀어져요.', conceptId: 'particle'),
    MathPrereqItem(statement: '전구에 불이 켜지려면 전지, 전선, 전구가 끊기지 않게 하나로 이어져야 한다.', isTrue: true, explain: '맞아요. 끊긴 곳이 없어야 전류가 흘러요. 이번 단원에서는 물속에서도 전류가 흐르는지 봐요.', conceptId: 'circuit'),
    MathPrereqItem(statement: '소금이 물에 다 녹으면 소금은 사라져 없어진다.', isTrue: false, explain: '아주 작게 나뉘어 퍼졌을 뿐 없어지지 않아요. 물을 증발시키면 소금이 다시 나와요.', conceptId: 'dissolve'),
  ],
  concepts: [
    MathPrereqConcept(id: 'pure_mix', unitLabel: '중2 「물질의 특성」', name: '순물질과 혼합물', review: const [
      '한 가지 물질로만 된 것은 순물질(물 · 산소 · 금), 두 가지 이상이 섞인 것은 혼합물(공기 · 바닷물 · 설탕물)이에요.',
      '혼합물은 섞기만 해서 각 물질의 성질이 그대로 남고, 섞는 비율도 마음대로예요. 이번 단원에서는 결합해서 성질이 완전히 바뀌는 화합물과 비교해요.',
    ], linkLabel: '중2 「물질의 특성」 개념정리 전체 보기', linkUnit: () => g2u08),
    MathPrereqConcept(id: 'particle', unitLabel: '중1 「물질의 상태 변화」', name: '입자', review: const [
      '물질은 아주 작은 입자로 되어 있고, 상태가 변할 때 바뀌는 것은 입자의 배열과 거리예요. 입자 자체의 크기나 수는 그대로예요.',
      '이번 단원에서는 그 입자가 원자와 분자이고, 원자 속에 원자핵과 전자가 있다는 것까지 들어가 봐요.',
    ], linkLabel: '중1 「물질의 상태 변화」 개념정리 전체 보기', linkUnit: () => g1u04),
    MathPrereqConcept(id: 'circuit', unitLabel: '초등 6 「전기의 이용」', name: '전기 회로', review: const [
      '전지 · 전선 · 전구를 끊긴 곳 없이 이으면 전류가 흘러 전구에 불이 켜져요. 이렇게 이어진 길을 전기 회로라고 해요.',
      '이번 단원에서는 전선 대신 물속을 지나는 길도 생각해요. 소금물처럼 움직이는 이온이 있으면 물속에서도 전류가 흘러요.',
    ]),
    MathPrereqConcept(id: 'dissolve', unitLabel: '초등 5 「용해와 용액」', name: '용해', review: const [
      '녹은 물질은 아주 작게 나뉘어 물속에 고르게 퍼질 뿐 없어지지 않아요. 물을 증발시키면 다시 얻을 수 있어요.',
      '이번 단원에서는 소금이 물에 녹을 때 Na⁺과 Cl⁻이라는 이온으로 나뉜다는 것을 배워요.',
    ]),
  ],
);
