// 생성 파일: tool/prereq.py g3u18 로 content/g3u18_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (8문장 · 60 % 이상이면 통과).
final g3u18Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '지구의 물은 대부분 바다에 있다.', isTrue: true, explain: '바닷물이 지구 물의 대부분을 차지해요.', conceptId: 'water'),
    MathPrereqItem(statement: '바닷물과 강물의 맛은 똑같다.', isTrue: false, explain: '바닷물은 염류가 많이 녹아 있어서 짜요.', conceptId: 'water'),
    MathPrereqItem(statement: '물은 증발하여 구름이 되고 비로 내려 다시 바다와 땅으로 돌아간다.', isTrue: true, explain: '물은 돌고 도는 순환을 해요.', conceptId: 'water'),
    MathPrereqItem(statement: '지하수는 바닷속에만 있는 물이다.', isTrue: false, explain: '지하수는 땅속의 흙과 암석 사이에 있는 물이에요.', conceptId: 'water'),
    MathPrereqItem(statement: '따뜻한 물과 차가운 물이 만나면 열은 따뜻한 쪽에서 차가운 쪽으로 이동한다.', isTrue: true, explain: '열은 온도가 높은 곳에서 낮은 곳으로 이동해요.', conceptId: 'heat'),
    MathPrereqItem(statement: '바람이 불어도 물의 윗부분과 아랫부분은 절대 섞이지 않는다.', isTrue: false, explain: '바람이 물을 휘저으면 윗부분이 섞여요.', conceptId: 'heat'),
    MathPrereqItem(statement: '햇빛을 받는 물의 윗부분이 아랫부분보다 먼저 따뜻해진다.', isTrue: true, explain: '햇빛은 물의 표면에서 먼저 흡수돼요.', conceptId: 'heat'),
    MathPrereqItem(statement: '물의 온도는 깊이와 상관없이 항상 같다.', isTrue: false, explain: '깊은 곳은 햇빛이 닿지 않아 차가워요.', conceptId: 'heat'),
  ],
  concepts: [
    MathPrereqConcept(id: 'water', unitLabel: '초5 「물의 여행」', name: '지구의 물과 물의 순환', review: const [
      '초등 5학년 「물의 여행」을 떠올려 볼게요.',
      '지구의 물은 대부분 바다에 있고, 물은 증발과 비로 순환해요.',
    ]),
    MathPrereqConcept(id: 'heat', unitLabel: '초4 「열 전달과 우리 생활」', name: '온도와 열의 이동', review: const [
      '초등 4학년 「열 전달과 우리 생활」을 떠올려 볼게요.',
      '열은 따뜻한 쪽에서 차가운 쪽으로 이동하고, 햇빛은 물의 표면을 먼저 데워요.',
    ]),
  ],
);
