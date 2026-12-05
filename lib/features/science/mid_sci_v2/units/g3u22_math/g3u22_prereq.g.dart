// 생성 파일: tool/prereq.py g3u22 로 content/g3u22_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';
import '../g2_u10_light_wave.dart' show g2u10;

/// 단원 들어가기 전 연관 개념 O/X (8문장 · 60 % 이상이면 통과).
final g3u22Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '지진은 땅이 흔들리는 현상이다.', isTrue: true, explain: '땅속의 큰 힘으로 땅이 갈라지거나 움직이며 흔들려요.', conceptId: 'quake'),
    MathPrereqItem(statement: '지진이 나면 승강기를 타고 대피해야 한다.', isTrue: false, explain: '지진이 나면 승강기가 멈출 수 있어서 계단으로 대피해요.', conceptId: 'quake'),
    MathPrereqItem(statement: '지진이 나면 먼저 책상 아래로 들어가 머리를 보호한다.', isTrue: true, explain: '떨어지는 물건으로부터 머리를 보호해야 해요.', conceptId: 'quake'),
    MathPrereqItem(statement: '지진은 어느 나라에서든 일어나지 않는다.', isTrue: false, explain: '우리나라에서도 지진이 일어난 적이 있어요.', conceptId: 'quake'),
    MathPrereqItem(statement: '파동은 에너지를 전달한다.', isTrue: true, explain: '파동은 물질이 아니라 에너지가 전달되는 현상이에요.', conceptId: 'wave'),
    MathPrereqItem(statement: '파동이 지나갈 때 물질이 함께 멀리 이동한다.', isTrue: false, explain: '매질은 제자리에서 진동할 뿐이에요.', conceptId: 'wave'),
    MathPrereqItem(statement: '속력은 이동한 거리를 걸린 시간으로 나눈 값이다.', isTrue: true, explain: '속력 = 거리 ÷ 시간이에요.', conceptId: 'wave'),
    MathPrereqItem(statement: '같은 거리를 가는 데 걸린 시간이 길수록 속력이 빠르다.', isTrue: false, explain: '걸린 시간이 길수록 속력이 느려요.', conceptId: 'wave'),
  ],
  concepts: [
    MathPrereqConcept(id: 'quake', unitLabel: '초4 「화산과 지진」', name: '지진', review: const [
      '초등 4학년 「화산과 지진」을 떠올려 볼게요.',
      '지진은 땅이 흔들리는 현상이고, 지진이 나면 머리를 보호하고 계단으로 대피해요.',
    ]),
    MathPrereqConcept(id: 'wave', unitLabel: '중2 「빛과 파동」', name: '파동의 속력', review: const [
      '중2 「빛과 파동」을 떠올려 볼게요.',
      '파동은 에너지를 전달하고, 속력은 거리를 시간으로 나눈 값이에요.',
    ], linkLabel: '중2 「빛과 파동」 개념정리 전체 보기', linkUnit: () => g2u10),
  ],
);
