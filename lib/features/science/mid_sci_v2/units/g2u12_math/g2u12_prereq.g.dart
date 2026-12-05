// 생성 파일: tool/prereq.py g2u12 로 content/g2u12_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (7문장 · 60 % 이상이면 통과).
final g2u12Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '뿌리는 물을 흡수하고 식물을 지탱한다.', isTrue: true, explain: '뿌리는 땅속의 물과 양분을 흡수하고 식물이 쓰러지지 않게 붙잡아요.', conceptId: 'plant'),
    MathPrereqItem(statement: '식물은 잎에서 햇빛을 이용해 양분을 만든다.', isTrue: true, explain: '잎에서 광합성이 일어나 양분을 만들어요.', conceptId: 'plant'),
    MathPrereqItem(statement: '잎 뒷면에는 물이 수증기로 나가는 작은 구멍이 있다.', isTrue: true, explain: '이 구멍이 기공이에요. 기공으로 물이 수증기로 빠져나가는 것을 증산 작용이라고 해요.', conceptId: 'plant'),
    MathPrereqItem(statement: '식물은 햇빛이 없어도 광합성으로 양분을 만든다.', isTrue: false, explain: '광합성에는 빛에너지가 꼭 필요해요.', conceptId: 'plant'),
    MathPrereqItem(statement: '엽록체는 식물 세포에만 있는 구조이다.', isTrue: true, explain: '동물 세포에는 엽록체가 없어요.', conceptId: 'cell'),
    MathPrereqItem(statement: '세포벽은 동물 세포와 식물 세포 모두에 있다.', isTrue: false, explain: '세포벽은 식물 세포에만 있어요.', conceptId: 'cell'),
    MathPrereqItem(statement: '엽록체에는 빛을 받아 양분을 만드는 초록색 색소가 들어 있다.', isTrue: true, explain: '이 초록색 색소가 엽록소예요.', conceptId: 'cell'),
  ],
  concepts: [
    MathPrereqConcept(id: 'plant', unitLabel: '초6 「식물의 구조와 기능」', name: '뿌리 · 줄기 · 잎의 기능', review: const [
      '초등 6학년 「식물의 구조와 기능」을 떠올려 볼게요.',
      '뿌리는 물을 흡수하고, 줄기는 물과 양분의 이동 통로이며, 잎은 햇빛으로 양분을 만들고 물을 내보내요.',
    ]),
    MathPrereqConcept(id: 'cell', unitLabel: '중1 「생물의 구성과 다양성」', name: '식물 세포의 구조', review: const [
      '중1 「생물의 구성과 다양성」을 떠올려 볼게요.',
      '식물 세포에는 세포벽과 엽록체가 있고, 엽록체에서 빛을 이용해 양분을 만들어요.',
    ]),
  ],
);
