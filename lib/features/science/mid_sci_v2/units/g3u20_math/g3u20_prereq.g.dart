// 생성 파일: tool/prereq.py g3u20 로 content/g3u20_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';
import '../g2_u13_animals.dart' show g2u13;

/// 단원 들어가기 전 연관 개념 O/X (8문장 · 60 % 이상이면 통과).
final g3u20Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '눈은 물체의 모양과 색을 보는 감각 기관이다.', isTrue: true, explain: '눈은 빛 자극을 받아들여요.', conceptId: 'organ'),
    MathPrereqItem(statement: '귀는 냄새를 맡는 감각 기관이다.', isTrue: false, explain: '냄새는 코로, 소리는 귀로 느껴요.', conceptId: 'organ'),
    MathPrereqItem(statement: '피부로 차갑고 뜨거운 것을 느낄 수 있다.', isTrue: true, explain: '피부에는 여러 감각을 느끼는 부분이 있어요.', conceptId: 'organ'),
    MathPrereqItem(statement: '뇌는 몸의 움직임과 생각을 조절하는 곳이다.', isTrue: true, explain: '뇌는 몸의 여러 기관을 조절해요.', conceptId: 'organ'),
    MathPrereqItem(statement: '혈액은 영양소와 산소를 온몸으로 운반한다.', isTrue: true, explain: '혈액은 순환하며 필요한 물질을 운반해요.', conceptId: 'blood'),
    MathPrereqItem(statement: '혈액은 몸속에서 아무 물질도 운반하지 않는다.', isTrue: false, explain: '혈액은 산소 · 영양소 · 이산화 탄소 등을 운반해요.', conceptId: 'blood'),
    MathPrereqItem(statement: '소화된 영양소는 소장에서 흡수되어 혈액으로 들어간다.', isTrue: true, explain: '포도당 같은 영양소는 소장에서 흡수돼요.', conceptId: 'blood'),
    MathPrereqItem(statement: '포도당은 혈액에 전혀 들어 있지 않다.', isTrue: false, explain: '혈액에는 포도당이 녹아 있어요.', conceptId: 'blood'),
  ],
  concepts: [
    MathPrereqConcept(id: 'organ', unitLabel: '초6 「우리 몸의 구조와 기능」', name: '감각 기관', review: const [
      '초등 6학년 「우리 몸의 구조와 기능」을 떠올려 볼게요.',
      '눈 · 귀 · 코 · 혀 · 피부는 자극을 받아들이는 감각 기관이에요.',
    ]),
    MathPrereqConcept(id: 'blood', unitLabel: '중2 「동물과 에너지」', name: '혈액의 순환', review: const [
      '중2 「동물과 에너지」를 떠올려 볼게요.',
      '혈액은 영양소 · 산소 등을 온몸으로 운반해요.',
    ], linkLabel: '중2 「동물과 에너지」 개념정리 전체 보기', linkUnit: () => g2u13),
  ],
);
