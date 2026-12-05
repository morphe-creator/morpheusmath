// 생성 파일: tool/prereq.py g1u03 로 content/g1u03_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (4문장 · 60 % 이상이면 통과).
final g1u03Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '온도계로 잰 물체의 차갑고 따뜻한 정도를 온도라고 하고, 단위는 °C(섭씨도)를 쓴다.', isTrue: true, explain: '온도는 물체의 차갑고 따뜻한 정도를 숫자로 나타낸 것이고 °C로 써요.', conceptId: 'temp_measure'),
    MathPrereqItem(statement: '온도가 다른 두 물체가 닿으면 온도가 낮은 물체에서 높은 물체로 열이 이동한다.', isTrue: false, explain: '열은 온도가 높은 물체에서 낮은 물체로 이동해요.', conceptId: 'heat_direction'),
    MathPrereqItem(statement: '고체는 담는 그릇에 따라 모양이 변하지 않지만, 액체와 기체는 담는 그릇에 따라 모양이 변한다.', isTrue: true, explain: '고체는 모양과 부피가 일정하고, 액체는 부피는 일정하지만 모양이 변하며, 기체는 모양과 부피가 모두 변해요.', conceptId: 'solid_liquid_gas'),
    MathPrereqItem(statement: '물질은 눈에 보이지 않는 아주 작은 입자로 이루어져 있고, 이 입자들은 끊임없이 움직인다.', isTrue: true, explain: '향수 냄새가 퍼지는 것처럼 입자는 늘 움직이고 있어요.', conceptId: 'particle_idea'),
  ],
  concepts: [
    MathPrereqConcept(id: 'temp_measure', unitLabel: '초등 4 「온도와 열」', name: '온도 재기', review: const [
      '초등학교에서 배운 온도를 떠올려 볼게요.',
      '손으로 만져 보는 느낌은 사람마다 달라서, 온도계로 재어 숫자로 나타내요.',
      '물이 어는 온도를 0 °C, 끓는 온도를 100 °C로 정한 단위가 °C(섭씨도)예요.',
      '이번 단원에서는 이 온도가 입자 운동의 활발한 정도라는 것을 배워요.',
    ]),
    MathPrereqConcept(id: 'heat_direction', unitLabel: '초등 5 「온도와 열」', name: '열의 이동 방향', review: const [
      '초등학교에서 배운 열의 이동 방향을 다시 볼게요.',
      '뜨거운 국에 넣은 숟가락은 데워지고, 얼음을 쥔 손은 차가워져요.',
      '두 경우 모두 열은 온도가 높은 쪽(국 · 손)에서 낮은 쪽(숟가락 · 얼음)으로 갔어요.',
      '「차가움이 이동한다」는 없어요. 언제나 높은 곳 → 낮은 곳으로 열이 이동해요.',
    ]),
    MathPrereqConcept(id: 'solid_liquid_gas', unitLabel: '초등 3 「물질의 상태」', name: '물질의 세 가지 상태', review: const [
      '초등학교에서 배운 물질의 세 가지 상태를 떠올려 볼게요.',
      '돌 · 나무 같은 고체는 어떤 그릇에 넣어도 모양이 그대로예요.',
      '물 같은 액체는 그릇 모양에 따라 모양이 바뀌고, 공기 같은 기체는 그릇 전체를 가득 채워요.',
      '이번 단원의 전도 · 대류와 열팽창은 이 상태 차이와 이어져요.',
    ]),
    MathPrereqConcept(id: 'particle_idea', unitLabel: '초등 6 「여러 가지 기체」', name: '입자와 입자 운동', review: const [
      '방 한쪽에서 뿌린 향수 냄새가 방 전체에 퍼지는 것을 떠올려 볼게요.',
      '향수를 이루는 아주 작은 입자들이 스스로 움직여 공기 속으로 퍼지기 때문이에요.',
      '모든 물질은 이런 입자로 되어 있고, 입자는 멈추지 않고 움직여요.',
      '이번 단원에서는 이 입자 운동이 활발할수록 온도가 높다는 것을 배워요.',
    ]),
  ],
);
