// 생성 파일: tool/prereq.py g2u15 로 content/g2u15_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';
import '../g1_u07_solar.dart' show g1u07;

/// 단원 들어가기 전 연관 개념 O/X (8문장 · 60 % 이상이면 통과).
final g2u15Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '별은 스스로 빛을 내는 천체이다.', isTrue: true, explain: '태양도 스스로 빛을 내는 별이에요.', conceptId: 'sky'),
    MathPrereqItem(statement: '행성은 스스로 빛을 내는 천체이다.', isTrue: false, explain: '행성은 스스로 빛을 내지 못하고 태양 빛을 반사해서 밝게 보여요.', conceptId: 'sky'),
    MathPrereqItem(statement: '북극성은 방향을 찾는 데 쓰인다.', isTrue: true, explain: '북극성은 거의 같은 자리에 보여 북쪽을 알려 줘요.', conceptId: 'sky'),
    MathPrereqItem(statement: '밤하늘의 별은 모두 지구에서 같은 거리에 있다.', isTrue: false, explain: '별마다 지구에서 떨어진 거리가 매우 달라요.', conceptId: 'sky'),
    MathPrereqItem(statement: '태양계의 중심에는 태양이 있다.', isTrue: true, explain: '행성들은 태양 둘레를 돌아요.', conceptId: 'solar'),
    MathPrereqItem(statement: '지구는 태양 둘레를 1년에 한 바퀴 공전한다.', isTrue: true, explain: '공전 주기가 약 1년이라 계절이 바뀌어요.', conceptId: 'solar'),
    MathPrereqItem(statement: '지구는 하루에 한 바퀴 자전해서 낮과 밤이 생긴다.', isTrue: true, explain: '자전 때문에 낮과 밤이 번갈아 나타나요.', conceptId: 'solar'),
    MathPrereqItem(statement: '태양계 행성 중 태양에서 가장 먼 행성은 수성이다.', isTrue: false, explain: '수성은 태양에서 가장 가까운 행성이에요.', conceptId: 'solar'),
  ],
  concepts: [
    MathPrereqConcept(id: 'sky', unitLabel: '초5 「태양계와 별」', name: '별 · 행성 · 별자리', review: const [
      '초등 5학년 「태양계와 별」을 떠올려 볼게요.',
      '별은 스스로 빛나고 행성은 빛을 반사해요. 별마다 지구에서 떨어진 거리는 달라요.',
    ]),
    MathPrereqConcept(id: 'solar', unitLabel: '중1 「태양계」', name: '태양계의 구성 · 지구의 운동', review: const [
      '중1 「태양계」를 떠올려 볼게요.',
      '지구는 하루에 한 번 자전하고 1년에 한 번 태양을 공전해요. 태양계의 중심은 태양이에요.',
    ], linkLabel: '중1 「태양계」 개념정리 전체 보기', linkUnit: () => g1u07),
  ],
);
