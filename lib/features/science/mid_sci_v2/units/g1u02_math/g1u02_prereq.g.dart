// 생성 파일: tool/prereq.py g1u02 로 content/g1u02_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (7문장 · 60 % 이상이면 통과).
final g1u02Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '생물은 매우 작은 세포로 이루어져 있다.', isTrue: true, explain: '양파 표피나 입안 상피를 현미경으로 보면 작은 세포들이 보여요.', conceptId: 'cell'),
    MathPrereqItem(statement: '세포는 맨눈으로도 쉽게 하나하나 볼 수 있다.', isTrue: false, explain: '대부분의 세포는 아주 작아 현미경으로 봐야 해요.', conceptId: 'cell'),
    MathPrereqItem(statement: '식물의 잎에서는 빛을 이용해 양분을 만든다.', isTrue: true, explain: '잎에서 빛 · 물 · 이산화 탄소로 양분을 만드는 것을 광합성이라고 해요.', conceptId: 'cell'),
    MathPrereqItem(statement: '버섯과 곰팡이는 균류에 속한다.', isTrue: true, explain: '균류는 포자로 번식하고 다른 생물에게서 양분을 얻어요.', conceptId: 'group'),
    MathPrereqItem(statement: '생물은 한 가지 기준으로만 분류할 수 있다.', isTrue: false, explain: '생김새 · 사는 곳 · 양분을 얻는 방법 등 여러 기준으로 분류할 수 있어요.', conceptId: 'group'),
    MathPrereqItem(statement: '짚신벌레처럼 현미경으로 봐야 보이는 작은 생물도 있다.', isTrue: true, explain: '짚신벌레 · 해캄 같은 원생생물은 현미경으로 관찰해요.', conceptId: 'group'),
    MathPrereqItem(statement: '세균은 우리 생활에 해로운 일만 한다.', isTrue: false, explain: '김치 · 요구르트를 만드는 등 이로운 세균도 많아요.', conceptId: 'group'),
  ],
  concepts: [
    MathPrereqConcept(id: 'cell', unitLabel: '초등 6 「생물과 환경」 · 「식물의 구조와 기능」', name: '세포 · 현미경', review: const [
      '초등 6학년 「식물의 구조와 기능」을 떠올려 볼게요.',
      '생물은 현미경으로 봐야 할 만큼 작은 세포로 이루어져 있고, 식물의 잎에서는 광합성으로 양분을 만들어요.',
    ]),
    MathPrereqConcept(id: 'group', unitLabel: '초등 5 「다양한 생물과 우리 생활」', name: '생물 무리 짓기', review: const [
      '초등 5학년 「다양한 생물과 우리 생활」을 떠올려 볼게요.',
      '생물은 여러 기준으로 무리 지을 수 있고, 균류 · 원생생물 · 세균처럼 작은 생물도 우리 생활과 관련이 깊어요.',
    ]),
  ],
);
