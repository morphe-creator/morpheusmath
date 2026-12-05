// 생성 파일: tool/prereq.py g1u04 로 content/g1u04_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (7문장 · 60 % 이상이면 통과).
final g1u04Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '고체는 담는 그릇이 바뀌어도 모양과 부피가 변하지 않는다.', isTrue: true, explain: '나무 막대나 돌은 어느 그릇에 넣어도 모양과 부피가 그대로예요.', conceptId: 'state'),
    MathPrereqItem(statement: '액체는 담는 그릇에 따라 부피가 바뀐다.', isTrue: false, explain: '액체는 모양은 그릇에 따라 바뀌지만 부피는 변하지 않아요.', conceptId: 'state'),
    MathPrereqItem(statement: '공기는 눈에 보이지 않지만 공간을 차지한다.', isTrue: true, explain: '기체도 공간을 차지하고, 그릇을 가득 채워요.', conceptId: 'state'),
    MathPrereqItem(statement: '물이 얼어 얼음이 되면 부피가 늘어난다.', isTrue: true, explain: '물이 얼면 부피가 늘어나지만 무게는 그대로예요.', conceptId: 'water'),
    MathPrereqItem(statement: '증발은 물이 끓을 때만 일어난다.', isTrue: false, explain: '증발은 물 표면에서 어느 온도에서나 천천히 일어나요. 끓음은 물 속에서도 기포가 생기며 빠르게 일어나요.', conceptId: 'water'),
    MathPrereqItem(statement: '온도가 다른 두 물체가 닿으면 열은 온도가 높은 쪽에서 낮은 쪽으로 이동한다.', isTrue: true, explain: '열이 이동해 두 물체의 온도가 같아질 때까지 이어져요.', conceptId: 'heat'),
    MathPrereqItem(statement: '열을 받은 물체의 온도는 언제나 올라간다.', isTrue: false, explain: '얼음이 녹는 동안처럼 상태가 바뀌는 동안에는 열을 받아도 온도가 그대로예요. 오늘 그 까닭을 배워요.', conceptId: 'heat'),
  ],
  concepts: [
    MathPrereqConcept(id: 'state', unitLabel: '초등 3 「물질의 상태」', name: '고체 · 액체 · 기체', review: const [
      '초등 3학년 「물질의 상태」를 떠올려 볼게요.',
      '고체는 모양과 부피가 일정하고, 액체는 모양은 바뀌지만 부피는 일정하며, 기체는 모양과 부피가 모두 그릇에 따라 바뀌어요.',
    ]),
    MathPrereqConcept(id: 'water', unitLabel: '초등 4 「물의 상태 변화」', name: '얼음 · 물 · 수증기', review: const [
      '초등 4학년 「물의 상태 변화」를 떠올려 볼게요.',
      '물은 얼음(고체) · 물(액체) · 수증기(기체)로 상태가 바뀌고, 얼면 부피가 늘어나요. 증발과 끓음으로 물이 수증기가 돼요.',
    ]),
    MathPrereqConcept(id: 'heat', unitLabel: '초등 5 「온도와 열」', name: '열의 이동', review: const [
      '초등 5학년 「온도와 열」에서 열은 온도가 높은 곳에서 낮은 곳으로 이동한다고 배웠어요.',
      '열을 받으면 보통 온도가 올라가고, 열을 잃으면 온도가 내려가요.',
    ]),
  ],
);
