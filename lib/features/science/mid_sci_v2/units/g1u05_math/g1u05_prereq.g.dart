// 생성 파일: tool/prereq.py g1u05 로 content/g1u05_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (5문장 · 60 % 이상이면 통과).
final g1u05Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '용수철에 무거운 물체를 매달수록 용수철이 더 많이 늘어난다.', isTrue: true, explain: '맞아요. 이 성질로 용수철저울을 만들어요. 이번 단원에서 「비례」로 정확히 배워요.', conceptId: 'weight'),
    MathPrereqItem(statement: '수평 잡기에서 받침점에서 더 먼 쪽에 놓인 물체가 늘 더 무겁다.', isTrue: false, explain: '같은 무게라면 받침점에서 먼 쪽이 더 아래로 기울어요. 거리와 무게를 함께 봐야 해요.', conceptId: 'weight'),
    MathPrereqItem(statement: '같은 시간 동안 더 먼 거리를 이동한 물체가 더 빠르다.', isTrue: true, explain: '맞아요. 같은 시간에 이동한 거리가 속력이에요.', conceptId: 'speed'),
    MathPrereqItem(statement: '물체의 운동은 빠르기만 나타내면 되고, 방향은 상관없다.', isTrue: false, explain: '운동은 빠르기와 방향을 함께 나타내요. 이번 단원에서는 둘 중 하나만 바뀌어도 「운동 상태가 변했다」고 해요.', conceptId: 'speed'),
    MathPrereqItem(statement: '자석은 클립에 닿지 않아도 클립을 끌어당길 수 있다.', isTrue: true, explain: '맞아요. 닿지 않아도 작용하는 힘이 있어요. 이번 단원의 중력도 그래요.', conceptId: 'magnet_force'),
  ],
  concepts: [
    MathPrereqConcept(id: 'weight', unitLabel: '초등 4 「물체의 무게」', name: '무게와 저울', review: const [
      '물체의 무게는 지구가 물체를 끌어당기는 힘의 크기예요. 무거운 물체를 매달수록 용수철이 많이 늘어나서, 늘어난 길이로 무게를 잴 수 있어요.',
      '이번 단원에서는 이 「끌어당기는 힘」을 중력이라 부르고, 늘어난 길이가 힘에 비례한다는 것을 숫자로 확인해요.',
    ]),
    MathPrereqConcept(id: 'speed', unitLabel: '초등 5 「물체의 운동」', name: '속력', review: const [
      '속력은 같은 시간 동안 이동한 거리예요. 같은 시간에 더 멀리 가면 더 빨라요.',
      '운동을 나타낼 때는 빠르기와 함께 어느 쪽으로 가는지, 곧 방향도 말해요. 이번 단원의 「운동 상태」가 바로 빠르기와 방향이에요.',
    ]),
    MathPrereqConcept(id: 'magnet_force', unitLabel: '초등 3 「자석의 이용」', name: '닿지 않아도 작용하는 힘', review: const [
      '자석은 떨어져 있는 클립도 끌어당겨요. 힘 가운데에는 닿지 않아도 작용하는 것이 있어요.',
      '이번 단원의 중력도 지구가 닿지 않은 사과를 당기는 힘이에요.',
    ]),
  ],
);
