// 생성 파일: tool/prereq.py g2u08 로 content/g2u08_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';
import '../g1_u04_states.dart' show g1u04;
import '../g1_u06_gas.dart' show g1u06;

/// 단원 들어가기 전 연관 개념 O/X (5문장 · 60 % 이상이면 통과).
final g2u08Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '물질은 눈에 보이지 않는 아주 작은 입자로 이루어져 있고, 이 입자는 끊임없이 움직인다.', isTrue: true, explain: '맞아요. 향수 냄새가 방 안에 퍼지는 것도 입자가 스스로 움직이기 때문이에요.', conceptId: 'particle'),
    MathPrereqItem(statement: '얼음이 녹아 물이 되면 입자의 수가 늘어나서 질량이 커진다.', isTrue: false, explain: '상태가 변해도 입자의 수와 종류는 그대로라 질량은 변하지 않아요. 입자의 배열만 바뀌어요.', conceptId: 'state_mass'),
    MathPrereqItem(statement: '물이 얼어 얼음이 될 때는 주위에서 열을 흡수한다.', isTrue: false, explain: '얼 때는 열을 내놓아요(방출). 녹을 때와 끓을 때 열을 흡수해요.', conceptId: 'state_heat'),
    MathPrereqItem(statement: '기체 입자는 온도가 높을수록 더 빠르게 움직인다.', isTrue: true, explain: '맞아요. 그래서 데운 기체는 부피가 커지고, 물에 녹아 있던 기체도 쉽게 빠져나가요.', conceptId: 'gas_pressure'),
    MathPrereqItem(statement: '설탕이 물에 다 녹아 보이지 않게 되면 설탕의 무게도 함께 사라진다.', isTrue: false, explain: '눈에 보이지 않게 작아져 퍼졌을 뿐이라 무게는 그대로예요. 물 100 g + 설탕 10 g = 설탕물 110 g이에요.', conceptId: 'dissolve'),
  ],
  concepts: [
    MathPrereqConcept(id: 'particle', unitLabel: '중1 「물질의 상태 변화」', name: '입자와 입자 운동', review: const [
      '물질은 아주 작은 입자로 이루어져 있고, 입자는 가만히 있지 않고 끊임없이 움직여요. 향수 냄새가 퍼지는 확산이 그 증거예요.',
      '이번 단원에서는 입자 하나의 질량과 입자가 모인 빽빽한 정도로 밀도를, 입자를 떼어 내는 일로 녹는 것과 끓는 것을 설명해요.',
    ], linkLabel: '중1 「물질의 상태 변화」 개념정리 전체 보기', linkUnit: () => g1u04),
    MathPrereqConcept(id: 'state_mass', unitLabel: '중1 「물질의 상태 변화」', name: '상태 변화와 질량', review: const [
      '상태가 변할 때 바뀌는 것은 입자의 배열과 입자 사이의 거리예요. 입자의 수와 종류는 그대로라 질량은 변하지 않아요.',
      '그래서 같은 질량이라도 상태가 바뀌면 부피가 달라지고, 이번 단원에서 배울 밀도도 달라져요.',
    ], linkLabel: '중1 「물질의 상태 변화」 개념정리 전체 보기', linkUnit: () => g1u04),
    MathPrereqConcept(id: 'state_heat', unitLabel: '중1 「물질의 상태 변화」', name: '상태 변화와 열', review: const [
      '고체 → 액체(융해), 액체 → 기체(기화)일 때는 열을 흡수하고, 반대 방향일 때는 열을 방출해요.',
      '이번 단원에서는 녹거나 끓는 동안 흡수한 열이 상태를 바꾸는 데 쓰여 온도가 일정하게 머무는 것을 그래프로 봐요.',
    ], linkLabel: '중1 「물질의 상태 변화」 개념정리 전체 보기', linkUnit: () => g1u04),
    MathPrereqConcept(id: 'gas_pressure', unitLabel: '중1 「기체의 성질」', name: '기체의 압력과 온도', review: const [
      '기체 입자는 온도가 높을수록 빠르게 움직여요. 그래서 일정한 압력에서 기체를 데우면 부피가 커져요.',
      '이번 단원에서는 따뜻한 물일수록 기체가 덜 녹는 까닭을 이 입자 운동으로 설명해요.',
    ], linkLabel: '중1 「기체의 성질」 개념정리 전체 보기', linkUnit: () => g1u06),
    MathPrereqConcept(id: 'dissolve', unitLabel: '초등 5 「용해와 용액」', name: '용해', review: const [
      '용해는 한 물질이 다른 물질에 녹아 고르게 섞이는 거예요. 녹은 물질은 아주 작게 나뉘어 퍼져서 보이지 않을 뿐 없어지지 않아요.',
      '그래서 녹기 전과 녹은 뒤의 전체 무게는 같아요. 이번 단원의 용질 · 용매 · 용액이 이 내용에서 이어져요.',
    ]),
  ],
);
