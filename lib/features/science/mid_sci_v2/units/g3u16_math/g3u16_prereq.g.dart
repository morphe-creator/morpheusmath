// 생성 파일: tool/prereq.py g3u16 로 content/g3u16_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';
import '../g2_u11_atoms_ions.dart' show g2u11;

/// 단원 들어가기 전 연관 개념 O/X (8문장 · 60 % 이상이면 통과).
final g3u16Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '물질이 타려면 산소가 필요하다.', isTrue: true, explain: '연소에는 탈 물질 · 산소 · 발화점 이상의 온도가 필요해요.', conceptId: 'burn'),
    MathPrereqItem(statement: '물질이 타고 나면 처음의 물질과 성질이 같은 물질만 남는다.', isTrue: false, explain: '타고 나면 이산화 탄소나 재처럼 성질이 다른 새 물질이 생겨요.', conceptId: 'burn'),
    MathPrereqItem(statement: '촛불에 유리컵을 씌우면 산소가 줄어 불이 꺼진다.', isTrue: true, explain: '산소가 부족해지면 불이 꺼져요.', conceptId: 'burn'),
    MathPrereqItem(statement: '얼음이 녹아 물이 되는 것은 물질이 타는 것이다.', isTrue: false, explain: '얼음이 녹는 것은 상태만 바뀌는 변화예요.', conceptId: 'burn'),
    MathPrereqItem(statement: '원자는 물질을 이루는 기본 입자이다.', isTrue: true, explain: '모든 물질은 원자로 이루어져 있어요.', conceptId: 'atom'),
    MathPrereqItem(statement: '물 분자는 수소 원자 2개와 산소 원자 1개로 이루어져 있다.', isTrue: true, explain: '물의 화학식 H₂O가 이를 나타내요.', conceptId: 'atom'),
    MathPrereqItem(statement: '화학 변화가 일어나면 원자가 다른 종류의 원자로 바뀐다.', isTrue: false, explain: '원자의 종류는 그대로이고 결합하는 짝만 바뀌어요.', conceptId: 'atom'),
    MathPrereqItem(statement: '분자는 원자가 결합해서 만들어진 입자이다.', isTrue: true, explain: '산소 분자 O₂는 산소 원자 2개가 결합한 입자예요.', conceptId: 'atom'),
  ],
  concepts: [
    MathPrereqConcept(id: 'burn', unitLabel: '초6 「연소와 소화」', name: '물질이 탈 때 일어나는 일', review: const [
      '초등 6학년 「연소와 소화」를 떠올려 볼게요.',
      '물질이 타려면 산소가 필요하고, 타고 나면 성질이 다른 새 물질이 생겨요.',
    ]),
    MathPrereqConcept(id: 'atom', unitLabel: '중2 「원자와 이온」', name: '원자 · 분자', review: const [
      '중2 「원자와 이온」을 떠올려 볼게요.',
      '물질은 원자로 이루어지고, 원자가 결합한 입자가 분자예요. 원자의 종류는 변하지 않아요.',
    ], linkLabel: '중2 「원자와 이온」 개념정리 전체 보기', linkUnit: () => g2u11),
  ],
);
