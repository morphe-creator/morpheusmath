// 생성 파일: tool/prereq.py g2u14 로 content/g2u14_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';
import '../g1_u05_force.dart' show g1u05;
import '../g2_u11_atoms_ions.dart' show g2u11;

/// 단원 들어가기 전 연관 개념 O/X (4문장 · 60 % 이상이면 통과).
final g2u14Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '원자는 (+)전하를 띤 원자핵과 (−)전하를 띤 전자로 되어 있고, 원자 전체는 전하를 띠지 않는다.', isTrue: true, explain: '원자핵의 (+)전하량과 전자들의 (−)전하량이 같아서 원자는 전기적으로 중성이에요.', conceptId: 'atom_model'),
    MathPrereqItem(statement: '원자가 전자를 잃으면 (−)전하를 띤 음이온이 된다.', isTrue: false, explain: '전자를 잃으면 (+)전하가 더 많아져 양이온이 되고, 전자를 얻어야 음이온이 돼요.', conceptId: 'ion'),
    MathPrereqItem(statement: '힘은 물체의 모양이나 운동 상태(빠르기 · 방향)를 바꿀 수 있다.', isTrue: true, explain: '힘이 작용하면 물체가 찌그러지거나, 빨라지거나 느려지거나, 방향이 바뀌어요.', conceptId: 'force_effect'),
    MathPrereqItem(statement: '자석의 같은 극끼리는 끌어당기고, 다른 극끼리는 밀어낸다.', isTrue: false, explain: '같은 극끼리는 밀어내고 다른 극끼리는 끌어당겨요. 전하도 같은 종류끼리 밀어내요.', conceptId: 'magnet_pole'),
  ],
  concepts: [
    MathPrereqConcept(id: 'atom_model', unitLabel: '중2 「물질의 구성」', name: '원자 모형', review: const [
      '중2 「물질의 구성」에서 배운 원자 모형을 떠올려 볼게요.',
      '원자 한가운데에는 (+)전하를 띤 원자핵이 있고, 그 둘레를 (−)전하를 띤 전자가 돌아요.',
      '원자핵의 (+)전하량과 전자 전체의 (−)전하량이 같아서 원자는 전하를 띠지 않아요.',
      '원자핵은 무겁고 단단히 묶여 있지만, 전자는 가벼워서 다른 물체로 옮겨 갈 수 있어요. 이번 단원은 이 「전자의 이동」에서 시작해요.',
    ], linkLabel: '중2 「물질의 구성」 개념정리 전체 보기', linkUnit: () => g2u11),
    MathPrereqConcept(id: 'ion', unitLabel: '중2 「물질의 구성」', name: '이온', review: const [
      '중2 「물질의 구성」에서 배운 이온을 다시 볼게요.',
      '원자가 전자를 잃으면 (+)전하가 남아 양이온, 전자를 얻으면 (−)전하가 많아져 음이온이 돼요.',
      '「잃으면 +, 얻으면 −」만 기억해요. 전자 자체가 (−)이니까 (−)를 잃으면 (+) 쪽으로 기울어요.',
      '이번 단원의 마찰 전기도 똑같아요. 전자를 얻은 물체는 (−), 잃은 물체는 (+)를 띠어요.',
    ], linkLabel: '중2 「물질의 구성」 개념정리 전체 보기', linkUnit: () => g2u11),
    MathPrereqConcept(id: 'force_effect', unitLabel: '중1 「힘의 작용」', name: '힘의 작용', review: const [
      '중1 「힘의 작용」에서 배운 힘의 효과를 떠올려 볼게요.',
      '힘은 물체의 모양을 바꾸거나(용수철이 늘어남), 운동 상태를 바꿔요(공이 멈추거나 방향이 바뀜).',
      '서로 닿지 않아도 작용하는 힘도 있었어요. 중력과 자석의 자기력이 그래요.',
      '이번 단원의 전기력과 자기장 속 도선이 받는 힘도 닿지 않고 작용해서 머리카락을 끌어올리고 전동기를 돌려요.',
    ], linkLabel: '중1 「힘의 작용」 개념정리 전체 보기', linkUnit: () => g1u05),
    MathPrereqConcept(id: 'magnet_pole', unitLabel: '초등 3 「자석의 이용」', name: '자석의 극', review: const [
      '초등학교에서 배운 자석을 떠올려 볼게요.',
      '자석에는 N극과 S극이 있고, 같은 극끼리는 밀어내고 다른 극끼리는 끌어당겨요.',
      '나침반 바늘도 작은 자석이라 N극이 북쪽을 가리켜요.',
      '이번 단원의 전기력도 「같은 것끼리 밀고, 다른 것끼리 당긴다」는 규칙이 똑같아요.',
    ]),
  ],
);
