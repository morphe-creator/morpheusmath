// 생성 파일: tool/prereq.py g2u09 로 content/g2u09_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';

/// 단원 들어가기 전 연관 개념 O/X (8문장 · 60 % 이상이면 통과).
final g2u09Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '알갱이가 쌓여 굳으면 층이 보이는 암석이 만들어진다.', isTrue: true, explain: '퇴적물이 층층이 쌓이고 굳어 지층과 퇴적암이 돼요.', conceptId: 'strata'),
    MathPrereqItem(statement: '화석은 마그마가 식어 만들어진 암석에서 가장 흔히 발견된다.', isTrue: false, explain: '화석은 주로 퇴적암에서 발견돼요. 마그마가 식을 때는 생물이 남기 어려워요.', conceptId: 'strata'),
    MathPrereqItem(statement: '아래쪽 지층이 위쪽 지층보다 먼저 쌓인 것이다.', isTrue: true, explain: '지층은 아래부터 차례로 쌓여요.', conceptId: 'strata'),
    MathPrereqItem(statement: '지층과 화석을 보면 옛날 환경을 짐작할 수 있다.', isTrue: true, explain: '어떤 생물이 살았는지로 그때의 환경을 알 수 있어요.', conceptId: 'strata'),
    MathPrereqItem(statement: '화산이 폭발하면 용암과 화산재가 나온다.', isTrue: true, explain: '땅속 마그마가 지표로 나오면 용암 · 화산재 · 화산 가스가 나와요.', conceptId: 'quake'),
    MathPrereqItem(statement: '지진은 땅이 흔들리는 현상이다.', isTrue: true, explain: '땅속에서 힘이 갑자기 풀리면서 땅이 흔들려요.', conceptId: 'quake'),
    MathPrereqItem(statement: '지진이 났을 때는 엘리베이터를 타고 빨리 내려가야 한다.', isTrue: false, explain: '엘리베이터는 멈출 수 있어 위험해요. 계단으로 이동해야 해요.', conceptId: 'quake'),
    MathPrereqItem(statement: '화산과 지진은 지구 어디에서나 똑같이 자주 일어난다.', isTrue: false, explain: '일어나는 곳이 정해져 있는 편이에요. 어디에 모이는지는 이 단원에서 배워요.', conceptId: 'quake'),
  ],
  concepts: [
    MathPrereqConcept(id: 'strata', unitLabel: '초5 「지층과 화석」', name: '지층 · 퇴적암 · 화석', review: const [
      '초등 5학년 「지층과 화석」을 떠올려 볼게요.',
      '알갱이가 쌓여 굳은 퇴적암에는 층이 보이고 화석이 남기도 해요. 아래 지층이 먼저 쌓였어요.',
    ]),
    MathPrereqConcept(id: 'quake', unitLabel: '초4 「화산과 지진」', name: '화산 · 지진', review: const [
      '초등 4학년 「화산과 지진」을 떠올려 볼게요.',
      '화산은 땅속 마그마가 나오는 현상, 지진은 땅이 흔들리는 현상이에요. 지진이 나면 계단으로 안전하게 이동해요.',
    ]),
  ],
);
