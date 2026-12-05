// 생성 파일: tool/prereq.py g1u07 로 content/g1u07_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (7문장 · 60 % 이상이면 통과).
final g1u07Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '태양계에서 스스로 빛을 내는 천체는 태양이다.', isTrue: true, explain: '행성과 달은 햇빛을 반사해서 밝게 보여요.', conceptId: 'sky'),
    MathPrereqItem(statement: '달은 스스로 빛을 내기 때문에 밤에 밝게 보인다.', isTrue: false, explain: '달은 햇빛을 반사해서 밝게 보여요.', conceptId: 'sky'),
    MathPrereqItem(statement: '북쪽 하늘의 북극성은 북쪽을 찾는 데 쓸 수 있다.', isTrue: true, explain: '북극성은 거의 움직이지 않아 방향을 찾는 기준이 돼요.', conceptId: 'sky'),
    MathPrereqItem(statement: '지구는 하루에 한 바퀴씩 서쪽에서 동쪽으로 자전한다.', isTrue: true, explain: '그래서 태양과 달이 동쪽에서 떠서 서쪽으로 지는 것처럼 보여요.', conceptId: 'earth'),
    MathPrereqItem(statement: '낮과 밤이 생기는 까닭은 지구가 태양 둘레를 공전하기 때문이다.', isTrue: false, explain: '낮과 밤은 지구의 자전 때문에 생겨요.', conceptId: 'earth'),
    MathPrereqItem(statement: '지구는 1년에 한 바퀴 태양 둘레를 공전한다.', isTrue: true, explain: '공전 때문에 계절마다 보이는 별자리가 달라져요.', conceptId: 'earth'),
    MathPrereqItem(statement: '달의 모양은 하루 만에 초승달에서 보름달로 바뀐다.', isTrue: false, explain: '초승달에서 보름달까지는 약 2주가 걸리고, 약 한 달마다 같은 모양이 되풀이돼요.', conceptId: 'earth'),
  ],
  concepts: [
    MathPrereqConcept(id: 'sky', unitLabel: '초등 5 「태양계와 별」', name: '태양계 · 별', review: const [
      '초등 5학년 「태양계와 별」을 떠올려 볼게요.',
      '태양은 스스로 빛을 내고, 행성과 달은 햇빛을 반사해요. 북극성은 북쪽 하늘에서 거의 움직이지 않아요.',
    ]),
    MathPrereqConcept(id: 'earth', unitLabel: '초등 6 「지구와 달의 운동」', name: '자전 · 공전 · 달 모양', review: const [
      '초등 6학년 「지구와 달의 운동」을 떠올려 볼게요.',
      '지구의 자전으로 낮과 밤이, 공전으로 계절별 별자리 변화가 생기고, 달의 모양은 약 한 달을 주기로 바뀌어요.',
    ]),
  ],
);
