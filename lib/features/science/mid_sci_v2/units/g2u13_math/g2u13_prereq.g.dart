// 생성 파일: tool/prereq.py g2u13 로 content/g2u13_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (7문장 · 60 % 이상이면 통과).
final g2u13Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '음식물은 입 → 식도 → 위 → 작은창자 → 큰창자 순서로 지나간다.', isTrue: true, explain: '소화 기관을 차례로 지나며 잘게 쪼개지고 흡수돼요.', conceptId: 'body'),
    MathPrereqItem(statement: '심장은 혈액을 온몸으로 내보내는 펌프 역할을 한다.', isTrue: true, explain: '심장이 오므라들었다 펴지며 혈액을 순환시켜요.', conceptId: 'body'),
    MathPrereqItem(statement: '콩팥은 숨을 쉴 때 공기를 받아들이는 기관이다.', isTrue: false, explain: '공기를 받아들이는 기관은 폐예요. 콩팥은 혈액 속 노폐물을 걸러 오줌을 만들어요.', conceptId: 'body'),
    MathPrereqItem(statement: '동물의 몸은 세포 → 조직 → 기관 → 기관계 → 개체 순서로 구성된다.', isTrue: true, explain: '비슷한 세포가 모여 조직, 조직이 모여 기관, 관련된 기관이 모여 기관계가 돼요.', conceptId: 'cell'),
    MathPrereqItem(statement: '위나 심장 같은 기관은 세포로 이루어져 있지 않다.', isTrue: false, explain: '모든 기관은 세포가 모인 조직들로 이루어져 있어요.', conceptId: 'cell'),
    MathPrereqItem(statement: '식물도 호흡을 하여 산소를 쓰고 이산화 탄소를 내보낸다.', isTrue: true, explain: '식물은 광합성도 하고, 살아 있는 동안 늘 호흡도 해요.', conceptId: 'plant'),
    MathPrereqItem(statement: '호흡은 낮에 햇빛이 있을 때만 일어난다.', isTrue: false, explain: '호흡은 낮과 밤 모두 일어나요. 햇빛이 필요한 것은 광합성이에요.', conceptId: 'plant'),
  ],
  concepts: [
    MathPrereqConcept(id: 'body', unitLabel: '초등 6 「우리 몸의 구조와 기능」', name: '소화 · 순환 · 호흡 · 배설 기관', review: const [
      '초등 6학년 「우리 몸의 구조와 기능」을 떠올려 볼게요.',
      '소화 기관(입 · 식도 · 위 · 작은창자 · 큰창자)은 음식물을 쪼개 흡수하고, 순환 기관(심장 · 혈관)은 혈액으로 물질을 나르고, 호흡 기관(코 · 기관 · 폐)은 산소를 받아들여요.',
      '배설 기관(콩팥 · 방광)은 혈액 속 노폐물을 걸러 오줌으로 내보내요.',
    ]),
    MathPrereqConcept(id: 'cell', unitLabel: '중1 「생물의 구성과 다양성」', name: '세포 · 조직 · 기관 · 기관계', review: const [
      '중1에서 생물의 몸이 세포로 이루어져 있다고 배웠어요.',
      '세포 → 조직 → 기관 → 기관계 → 개체 순서로 모여 하나의 몸이 돼요.',
    ]),
    MathPrereqConcept(id: 'plant', unitLabel: '중2 「식물과 에너지」', name: '광합성과 호흡', review: const [
      '앞 단원 「식물과 에너지」에서 식물이 광합성으로 양분을 만들고, 호흡으로 그 양분에서 에너지를 얻는다고 배웠어요.',
      '동물은 양분을 스스로 만들지 못해 음식을 먹고, 같은 호흡으로 에너지를 얻어요.',
    ]),
  ],
);
