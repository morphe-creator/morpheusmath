// 생성 파일: tool/prereq.py g2u10 로 content/g2u10_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (7문장 · 60 % 이상이면 통과).
final g2u10Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '빛은 곧게 나아가기 때문에 물체 뒤에 그림자가 생긴다.', isTrue: true, explain: '빛이 물체를 돌아가지 못하고 곧게 나아가서 그림자가 생겨요.', conceptId: 'straight'),
    MathPrereqItem(statement: '거울에 비친 물체는 위아래가 바뀌어 보인다.', isTrue: false, explain: '평면거울에서는 좌우가 바뀌어 보여요. 위아래는 그대로예요.', conceptId: 'straight'),
    MathPrereqItem(statement: '햇빛이 프리즘을 지나면 여러 가지 색의 빛으로 나뉜다.', isTrue: true, explain: '햇빛에는 여러 색의 빛이 섞여 있어 프리즘을 지나며 나뉘어요.', conceptId: 'lens'),
    MathPrereqItem(statement: '볼록 렌즈는 햇빛을 퍼뜨려 종이를 태울 수 없다.', isTrue: false, explain: '볼록 렌즈는 햇빛을 한 점에 모아 종이를 태울 수 있어요.', conceptId: 'lens'),
    MathPrereqItem(statement: '빛이 공기에서 물로 비스듬히 들어가면 경계에서 꺾인다.', isTrue: true, explain: '서로 다른 물질의 경계에서 빛이 꺾여 나아가요.', conceptId: 'lens'),
    MathPrereqItem(statement: '소리가 나는 물체는 떨린다.', isTrue: true, explain: '소리굽쇠나 북처럼 소리가 나는 물체는 떨림이 있어요.', conceptId: 'sound'),
    MathPrereqItem(statement: '소리는 기체로만 전달되고 물이나 철로는 전달되지 않는다.', isTrue: false, explain: '소리는 기체 · 액체 · 고체 모두를 통해 전달돼요.', conceptId: 'sound'),
  ],
  concepts: [
    MathPrereqConcept(id: 'straight', unitLabel: '초등 4 「그림자와 거울」', name: '빛의 직진과 거울', review: const [
      '초등 4학년에서 배운 빛의 직진과 거울을 떠올려 볼게요.',
      '빛은 곧게 나아가요. 그래서 빛을 가리면 그림자가 생기고, 그림자 모양은 물체 모양과 닮았어요.',
      '거울에 부딪친 빛은 방향이 바뀌고, 거울에 비친 모습은 좌우가 바뀌어 보여요.',
    ]),
    MathPrereqConcept(id: 'lens', unitLabel: '초등 6 「빛과 렌즈」', name: '빛의 굴절과 볼록 렌즈', review: const [
      '초등 6학년 「빛과 렌즈」를 떠올려 볼게요.',
      '햇빛은 여러 색의 빛이 섞인 것이라 프리즘을 지나면 무지개처럼 나뉘어요.',
      '빛은 공기와 물처럼 다른 물질의 경계에서 꺾이고, 볼록 렌즈는 빛을 모아 한 점을 밝고 뜨겁게 해요.',
    ]),
    MathPrereqConcept(id: 'sound', unitLabel: '초등 3 「소리의 성질」', name: '소리의 발생과 전달', review: const [
      '초등 3학년 「소리의 성질」을 떠올려 볼게요.',
      '소리가 나는 물체는 떨려요. 떨림이 크면 큰 소리, 빠르면 높은 소리예요.',
      '소리는 공기뿐 아니라 물, 철 같은 액체와 고체로도 전달돼요.',
    ]),
  ],
);
