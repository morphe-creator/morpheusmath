// 생성 파일: tool/prereq.py g1u01 로 content/g1u01_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (7문장 · 60 % 이상이면 통과).
final g1u01Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '실험에서 알아보려는 조건 말고 다른 조건은 같게 해야 한다.', isTrue: true, explain: '그래야 결과가 달라진 까닭을 그 조건 하나로 말할 수 있어요.', conceptId: 'inquiry'),
    MathPrereqItem(statement: '실험 결과는 한 번만 재도 항상 정확하다.', isTrue: false, explain: '측정에는 작은 차이가 생기므로 여러 번 재서 비교해요.', conceptId: 'inquiry'),
    MathPrereqItem(statement: '관찰한 내용을 표나 그래프로 정리하면 규칙을 찾기 쉽다.', isTrue: true, explain: '표와 그래프는 자료의 변화를 한눈에 보여 줘요.', conceptId: 'inquiry'),
    MathPrereqItem(statement: '석유와 석탄은 한번 쓰면 다시 만들어지기 매우 어렵다.', isTrue: true, explain: '화석 연료는 오랜 시간에 걸쳐 만들어져 다시 얻기 어려워요.', conceptId: 'life'),
    MathPrereqItem(statement: '쓰레기를 섞어서 버려도 재활용하는 데 문제가 없다.', isTrue: false, explain: '섞어 버리면 재활용이 어려워 분리배출해야 해요.', conceptId: 'life'),
    MathPrereqItem(statement: '햇빛과 바람으로도 전기를 만들 수 있다.', isTrue: true, explain: '태양광 발전과 풍력 발전이 그 예예요.', conceptId: 'life'),
    MathPrereqItem(statement: '사람의 활동은 환경에 아무 영향을 주지 않는다.', isTrue: false, explain: '쓰레기 · 오염 물질 배출처럼 사람의 활동은 환경에 영향을 줘요.', conceptId: 'life'),
  ],
  concepts: [
    MathPrereqConcept(id: 'inquiry', unitLabel: '초등 3~6 「과학 탐구」', name: '관찰 · 실험 · 공정한 비교', review: const [
      '초등학교 「과학 탐구」를 떠올려 볼게요.',
      '공정하게 비교하려면 알아보려는 조건만 다르게 하고, 여러 번 재서 표와 그래프로 정리해요.',
    ]),
    MathPrereqConcept(id: 'life', unitLabel: '초등 6 「에너지와 생활」 · 「생물과 환경」', name: '에너지 · 환경', review: const [
      '초등 6학년 「에너지와 생활」 · 「생물과 환경」을 떠올려 볼게요.',
      '화석 연료는 다시 얻기 어렵고, 햇빛 · 바람으로도 전기를 만들 수 있어요. 사람의 활동은 환경에 영향을 주므로 분리배출 같은 실천이 필요해요.',
    ]),
  ],
);
