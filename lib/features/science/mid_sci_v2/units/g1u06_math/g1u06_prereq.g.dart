// 생성 파일: tool/prereq.py g1u06 로 content/g1u06_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (7문장 · 60 % 이상이면 통과).
final g1u06Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '공기는 눈에 보이지 않지만 공간을 차지한다.', isTrue: true, explain: '컵을 거꾸로 물에 넣으면 컵 속 공기 때문에 물이 끝까지 들어오지 못해요.', conceptId: 'air'),
    MathPrereqItem(statement: '기체는 담는 그릇이 바뀌어도 모양과 부피가 일정하다.', isTrue: false, explain: '기체는 그릇을 가득 채우므로 모양과 부피가 그릇에 따라 바뀌어요.', conceptId: 'air'),
    MathPrereqItem(statement: '공기에도 무게가 있다.', isTrue: true, explain: '공기를 넣은 공은 바람 빠진 공보다 조금 더 무거워요.', conceptId: 'air'),
    MathPrereqItem(statement: '물질을 이루는 입자는 스스로 끊임없이 움직인다.', isTrue: true, explain: '그래서 젓지 않아도 향기나 잉크가 퍼져요(확산).', conceptId: 'motion'),
    MathPrereqItem(statement: '온도가 높을수록 입자 운동이 느려진다.', isTrue: false, explain: '온도가 높을수록 입자는 더 활발하게 움직여요.', conceptId: 'motion'),
    MathPrereqItem(statement: '기체는 고체보다 입자 사이의 거리가 멀다.', isTrue: true, explain: '기체 입자는 서로 멀리 떨어져 자유롭게 움직여요.', conceptId: 'motion'),
    MathPrereqItem(statement: '상태가 변하면 입자의 수가 늘거나 줄어든다.', isTrue: false, explain: '상태가 변해도 입자의 종류와 수는 그대로라 질량이 변하지 않아요.', conceptId: 'motion'),
  ],
  concepts: [
    MathPrereqConcept(id: 'air', unitLabel: '초등 3 「물질의 상태」', name: '공기 · 기체', review: const [
      '초등 3학년 「물질의 상태」를 떠올려 볼게요.',
      '기체는 눈에 보이지 않지만 공간을 차지하고 무게가 있으며, 그릇을 가득 채워 모양과 부피가 그릇에 따라 바뀌어요.',
    ]),
    MathPrereqConcept(id: 'motion', unitLabel: '중1 「물질의 상태 변화」', name: '입자의 운동', review: const [
      '중1 「물질의 상태 변화」를 떠올려 볼게요.',
      '입자는 스스로 움직이고, 온도가 높을수록 활발해요. 기체는 입자 사이가 멀어 자유롭게 움직여요.',
    ]),
  ],
);
