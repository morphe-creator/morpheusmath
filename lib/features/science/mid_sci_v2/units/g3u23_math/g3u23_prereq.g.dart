// 생성 파일: tool/prereq.py g3u23 로 content/g3u23_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (8문장 · 60 % 이상이면 통과).
final g3u23Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '과학자는 궁금한 점을 관찰과 실험으로 탐구한다.', isTrue: true, explain: '과학자는 탐구 과정으로 문제를 해결해요.', conceptId: 'sci'),
    MathPrereqItem(statement: '과학자는 책상에서만 일하고 밖에서는 일하지 않는다.', isTrue: false, explain: '과학자는 실험실 · 현장 · 우주 등 다양한 곳에서 일해요.', conceptId: 'sci'),
    MathPrereqItem(statement: '탐구 결과는 항상 처음 예상과 같아야 한다.', isTrue: false, explain: '예상과 달라도 사실대로 기록해야 해요.', conceptId: 'sci'),
    MathPrereqItem(statement: '관찰한 내용은 기록으로 남기는 것이 좋다.', isTrue: true, explain: '기록해야 나중에 결과를 비교할 수 있어요.', conceptId: 'sci'),
    MathPrereqItem(statement: '띠그래프는 전체를 100 %로 보고 각 항목의 비율을 나타낸다.', isTrue: true, explain: '각 항목의 비율을 길이로 비교할 수 있어요.', conceptId: 'graph'),
    MathPrereqItem(statement: '항목들의 백분율을 모두 더하면 50 %가 된다.', isTrue: false, explain: '백분율의 합은 100 %예요.', conceptId: 'graph'),
    MathPrereqItem(statement: '비율이 큰 항목은 그래프에서 더 넓은 부분을 차지한다.', isTrue: true, explain: '비율이 클수록 넓게 나타나요.', conceptId: 'graph'),
    MathPrereqItem(statement: '표에서 합계는 각 항목의 수를 더한 값이다.', isTrue: true, explain: '항목의 수를 모두 더한 값이 합계예요.', conceptId: 'graph'),
  ],
  concepts: [
    MathPrereqConcept(id: 'sci', unitLabel: '초3 「과학자처럼 탐구해 볼까요」', name: '과학자가 하는 일', review: const [
      '초등 3학년 「과학자처럼 탐구해 볼까요」를 떠올려 볼게요.',
      '과학자는 궁금한 점을 관찰과 실험으로 탐구하고 결과를 기록해요.',
    ]),
    MathPrereqConcept(id: 'graph', unitLabel: '초6 「띠그래프와 원그래프」', name: '비율과 자료 읽기', review: const [
      '초등 6학년 「띠그래프와 원그래프」를 떠올려 볼게요.',
      '비율그래프는 전체를 100 %로 보고, 백분율의 합은 100 %예요.',
    ]),
  ],
);
