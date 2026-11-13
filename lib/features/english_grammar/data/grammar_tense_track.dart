import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-08~10·10B 시제 · B-11 시제 종합
/// (B-07 여러형식인 동사는 grammar_unit1_patterns.dart. 상세 원고: docs/english_grammar/개념정리_수정본/)

// ── B-08 현재 ────────────────────────────────────────────
// 원고: docs/english_grammar/개념정리_수정본/13_시제_현재_내용정리_개정본.docx
// 맵 번호 14 (unitIndex 14) · IDs: E-GR-B-08-T / E-GR-B-08-P
// Word 파일명은 13; 앱 맵은 14 (13은 여러형식인 동사)

const b08Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 시제는 무엇을 표시할까?',
    paragraphs: [
      '시제는 동사의 꼬리표를 외우는 체계라기보다, 화자가 어떤 일을 어느 시간의 틀에 놓아 말하는지 보여 주는 장치입니다.',
      '현재시제(단순 현재)는 “바로 지금 하는 동작”만을 뜻하지 않습니다. 현재를 기준으로 사실이라고 말할 수 있는 내용에 폭넓게 사용됩니다.',
      '먼저 기억하기  현재시제의 핵심은 “지금 이 순간”이 아니라 “현재를 기준으로 성립하는 내용”입니다. 지금 이 순간 진행 중인 동작은 뒤에서 현재진행형으로 따로 배웁니다.',
      '한 줄 정리  현재시제 = 현재를 기준으로 사실처럼 성립하는 일을 말합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 현재의 사실·상태',
    paragraphs: [
      '가장 직관적인 쓰임은 현재 성립하는 사실이나 상태를 말하는 것입니다. 반드시 눈앞에서 움직이고 있는 동작일 필요는 없습니다.',
      '<<She lives in Seoul.>>  →  그녀는 서울에 산다.\n'
          '현재 성립하는 거주지 사실을 말합니다.',
      '<<I like this song.>>  →  나는 이 노래를 좋아한다.\n'
          '지금 성립하는 태도·상태를 말합니다.',
      '<<He has a bicycle.>>  →  그는 자전거를 가지고 있다.\n'
          '현재의 소유 상태를 말합니다.',
      '한 줄 정리  현재의 사실·상태 = 현재를 기준으로 “지금 그렇다”고 말할 수 있는 내용.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 반복되는 습관',
    paragraphs: [
      '습관은 오늘 한 번만 하는 일이 아니라 반복되는 일입니다. 과거에도 했고 앞으로도 할 수 있지만, 현재를 기준으로 “평소에 이렇게 한다”라고 말할 때 현재시제를 사용합니다.',
      '<<He walks to school.>>  →  그는 걸어서 학교에 간다.\n'
          '평소에 반복되는 행동을 나타냅니다.',
      '<<She always drinks tea in the evening.>>  →  그녀는 저녁에 항상 차를 마신다.\n'
          '<<always>>가 반복되는 습관을 알아차리는 단서가 됩니다.',
      '<<We usually get up at seven.>>  →  우리는 보통 7시에 일어난다.\n'
          '<<usually>>가 평소의 반복을 나타냅니다.',
      '자주 만나는 단서  <<always>> · <<usually>> · <<often>> · <<sometimes>> · <<every day>> · <<every morning>> · <<on Mondays>> 등이 보이면 “반복되는 습관인가?”를 먼저 확인합니다. 단서 하나만 보고 시제를 정하지 말고 문장의 의미도 함께 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 일반 사실·진리',
    paragraphs: [
      '시점에 따라 쉽게 바뀌지 않는 일반적인 사실이나 자연 법칙도 현재시제로 말합니다. “어제 한 번 일어난 사건”이 아니라 일반적으로 성립하는 사실로 제시하기 때문입니다.',
      '<<The sun rises in the east.>>  →  태양은 동쪽에서 뜬다.\n'
          '일반적으로 성립하는 자연 사실입니다.',
      '<<Water boils at 100°C.>>  →  물은 100°C에서 끓는다.\n'
          '특정한 한 번의 사건이 아니라 물의 일반적인 성질을 말합니다.',
      '<<The Earth goes around the Sun.>>  →  지구는 태양 주위를 돈다.\n'
          '일반 사실·진리를 현재시제로 표현합니다.',
      '한 줄 정리  일반 사실·진리 = 특정한 한 번의 사건이 아니라, 일반적으로 성립하는 내용을 현재형으로 말합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 미래인데 현재형? — 정해진 일정',
    paragraphs: [
      '미래의 일이어도 시간표·프로그램처럼 미리 정해진 일정은 현재시제로 표현할 수 있습니다. 중요한 것은 “절대 바뀌지 않는다”가 아니라, 개인의 즉석 계획이 아니라 일정표에 정해진 사건처럼 말한다는 점입니다.',
      '<<The train leaves at 8:30 tomorrow.>>  →  기차는 내일 8시 30분에 출발한다.\n'
          '시간표에 정해진 출발 일정입니다.',
      '<<The meeting starts at ten.>>  →  회의는 10시에 시작한다.\n'
          '미리 정해진 일정입니다.',
      '<<School begins next Monday.>>  →  학교는 다음 주 월요일에 시작한다.\n'
          '정해진 학사 일정을 현재시제로 표현합니다.',
      '주의  미래의 일이라고 해서 모두 현재형을 쓰는 것은 아닙니다. 이 단원에서는 시간표·프로그램처럼 미리 정해진 일정을 먼저 익힙니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 현재시제를 알아채는 순서',
    paragraphs: [
      '현재시제를 읽을 때는 특정 단어 하나를 암기해 정답을 고르기보다, 문장의 의미와 단서를 함께 확인합니다.',
      '확인 순서',
      '1. 핵심 의미  —  현재 사실인가? 반복인가? 일반 사실인가? 일정인가?',
      '2. 동사 형태  —  현재형인지 확인',
      '3. 시간·빈도 단서  —  <<always>>, <<often>>, <<every day>>, <<tomorrow>> + 일정 등',
      '4. 최종 판단  —  단서와 문장의 의미가 서로 맞는지 확인',
      '한 줄 정리  단서 → 정답이 아니라, 단서 → 의미 확인 → 현재시제 판단.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 현재형의 모양 — 주어의 수와 연결',
    paragraphs: [
      '현재시제의 의미를 정한 뒤에는 주어에 맞는 동사 형태를 사용합니다. 앞에서 배운 주어의 수 규칙을 그대로 연결하면 됩니다.',
      '<<I walk to school.>>  →  나는 걸어서 학교에 간다.',
      '<<He walks to school.>>  →  그는 걸어서 학교에 간다.\n'
          '<<he>>처럼 3인칭 단수 주어이면 현재형 동사에 -s가 붙습니다.',
      '<<They walk to school.>>  →  그들은 걸어서 학교에 간다.',
      '연결하기  현재시제의 “용도”와 동사에 -s를 붙이는 “형태 규칙”은 다른 문제입니다. 먼저 왜 현재시제인지 판단하고, 그다음 주어에 맞는 형태를 고릅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 알아두기 — 설명·시범에서도 현재형을 씁니다',
    paragraphs: [
      '방법이나 순서를 설명하면서 “일반적으로 이렇게 한다”는 흐름을 보여 줄 때도 현재형이 사용될 수 있습니다. 다만 이 용법은 이번 단원의 핵심 네 가지보다 가볍게 익혀도 충분합니다.',
      '<<You mix the flour and then add the eggs.>>  →  밀가루를 섞은 다음 달걀을 넣습니다.\n'
          '방법·절차를 설명하는 현재형의 예입니다.',
      '이번 단원의 중심  ① 현재의 사실·상태  ② 반복되는 습관  ③ 일반 사실·진리  ④ 미리 정해진 일정',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 원리 이해하기',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b08-a1',
        prompt: '다음 설명은 맞을까요?',
        sentence: '현재시제는 오직 지금 이 순간 진행되는 행동만 나타낸다.',
        correctIsO: false,
        explanation: '단순 현재는 현재의 사실·상태, 습관, 일반 사실, 일정 등에도 사용됩니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b08-a2',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'She always drinks tea. 에서 always는 반복되는 습관인지 확인하게 해 주는 단서이다.',
        correctIsO: true,
        explanation: 'always는 반복되는 습관인지 확인하게 해 주는 대표적인 단서입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b08-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'The Earth goes around the Sun. 은 일반 사실·진리를 현재형으로 말한 것이다.',
        correctIsO: true,
        explanation: '지구의 공전은 일반 사실·진리로 제시됩니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b08-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '미래의 일은 절대로 현재형으로 표현할 수 없다.',
        correctIsO: false,
        explanation: '시간표처럼 미리 정해진 미래 일정은 현재형으로 표현할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b08-a5',
        prompt: 'The train leaves at eight tomorrow. 에서 현재형을 쓴 이유로 가장 알맞은 것은?',
        sentence: 'The train leaves at eight tomorrow.',
        options: ['지금 눈앞에서 출발 중이어서', '시간표에 정해진 일정이어서', '과거에 출발해서', '명령문이어서'],
        correctIndex: 1,
        explanation: '시간표에 정해진 미래 일정이므로 현재형 leaves를 사용했습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 왜 현재형인지 판단하기',
    paragraphs: ['다음 문장이 현재형인 이유를 골라 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b08-b1',
        prompt: '이 문장이 현재형인 이유는?',
        sentence: 'I live near the station.  →  나는 역 근처에 산다.',
        options: ['현재의 사실·상태', '습관', '일반 사실·진리', '정해진 일정'],
        correctIndex: 0,
        explanation: '현재 성립하는 거주지 사실·상태입니다.',
      ),
      GrammarMcProblem(
        id: 'b08-b2',
        prompt: '이 문장이 현재형인 이유는?',
        sentence: 'She practices the piano every day.  →  그녀는 매일 피아노를 연습한다.',
        options: ['현재의 사실·상태', '습관', '일반 사실·진리', '정해진 일정'],
        correctIndex: 1,
        explanation: 'every day가 반복되는 습관을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b08-b3',
        prompt: '이 문장이 현재형인 이유는?',
        sentence: 'Water freezes at 0°C.  →  물은 0°C에서 언다.',
        options: ['현재의 사실·상태', '습관', '일반 사실·진리', '정해진 일정'],
        correctIndex: 2,
        explanation: '물의 일반적인 성질·진리를 현재형으로 말합니다.',
      ),
      GrammarMcProblem(
        id: 'b08-b4',
        prompt: '이 문장이 현재형인 이유는?',
        sentence: 'Class starts at nine.  →  수업은 9시에 시작한다.',
        options: ['현재의 사실·상태', '습관', '일반 사실·진리', '정해진 일정'],
        correctIndex: 3,
        explanation: '미리 정해진 시간표·일정입니다.',
      ),
      GrammarMcProblem(
        id: 'b08-b5',
        prompt: '이 문장이 현재형인 이유는?',
        sentence: 'He often walks to work.  →  그는 자주 걸어서 출근한다.',
        options: ['현재의 사실·상태', '습관', '일반 사실·진리', '정해진 일정'],
        correctIndex: 1,
        explanation: 'often이 반복되는 습관을 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄 정리',
    paragraphs: [
      '핵심  현재시제는 “지금 이 순간”만 나타내는 시제가 아닙니다. 현재를 기준으로 성립하는 사실·상태, 반복되는 습관, 일반 사실·진리, 미리 정해진 일정 등을 나타냅니다.',
      '판단 순서  문장의 의미 확인 → 빈도·시간 단서 확인 → 현재시제인지 판단 → 주어에 맞는 동사 형태 확인',
      '현재시제 = 현재를 기준으로 사실처럼 성립하는 일을 말한다.',
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b08Practice = <GrammarMcProblem>[];

// ── B-08B 현재진행 ───────────────────────────────────────
// 원고: docs/english_grammar/개념정리_수정본/14_현재진행_내용정리_개정본2.docx
// 맵 번호 15 (unitIndex 15) · IDs: E-GR-B-08B-T / E-GR-B-08B-P
// Word 파일명·표기 「14 현재진행」; 앱 맵은 15 (14는 시제 · 현재)

const b08bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '현재진행',
    definition:
        '현재를 중심으로 진행되고 있는 일의 중간 장면을 보여 주는 표현(am/is/are + 동사-ing)입니다. 예: I am reading now. → 나는 지금 책을 읽고 있다.',
  ),
  GrammarGlossaryEntry(
    term: '단순현재',
    definition:
        '습관·사실처럼 현재를 기준으로 성립하는 내용을 나타내는 현재시제입니다. 예: She walks to school every day. → 그녀는 매일 걸어서 학교에 간다.',
  ),
  GrammarGlossaryEntry(
    term: '상태동사',
    definition:
        '생각·감정·바람·소유처럼 현재 성립하는 상태를 나타내며, 기본 의미에서는 단순현재로 쓰는 동사입니다. 예: I know the answer. → 나는 답을 안다.',
  ),
  GrammarGlossaryEntry(
    term: '일시적인 기간',
    definition:
        'this week, these days처럼 현재를 중심으로 한 짧은 기간 — 현재진행을 쓸 수 있습니다. 예: I am staying at a hotel this week. → 나는 이번 주 호텔에 머물고 있다.',
  ),
];

const b08bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 같은 현재라도 모습이 다릅니다',
    paragraphs: [
      '한국어에서는 모두 현재처럼 번역되는 문장도 영어에서는 의미에 따라 다른 모습을 사용합니다.',
      '<<I eat breakfast every day.>>  →  나는 매일 아침을 먹는다.\n'
          '→ 반복되는 습관이므로 단순현재입니다.',
      '<<I am eating breakfast now.>>  →  나는 지금 아침을 먹고 있다.\n'
          '→ 지금 진행되는 장면이므로 현재진행입니다.',
      '두 문장은 모두 현재와 관련 있지만, 영어는 “평소의 일”과 “지금 진행되는 일”을 자주 구분합니다.',
      '한 줄 정리  같은 현재라도 습관·사실과 지금 진행되는 장면은 다르게 표현할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 현재진행은 ‘중간 장면’을 보여 줍니다',
    paragraphs: [
      '현재진행은 어떤 일이 시작되기 전이나 끝난 뒤가 아니라, 일이 진행되고 있는 중간을 보여 주는 표현입니다.',
      '<<She is cooking.>>  →  그녀는 요리하고 있다.\n'
          '→ 카메라가 요리하는 중간 장면을 보고 있습니다.',
      '<<They are waiting outside.>>  →  그들은 밖에서 기다리고 있다.\n'
          '→ 기다리는 일이 지금 진행 중입니다.',
      '“지금 뭐 하고 있어?”라는 질문에 답하는 장면을 떠올리면 이해하기 쉽습니다.',
      '한 줄 정리  현재진행 = 현재를 중심으로 진행되고 있는 일의 중간 장면을 보여 줍니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 습관 현재와 비교해 봅시다',
    paragraphs: [
      '문장 · 뜻 · 느낌',
      '<<She works at a bank.>>  →  그녀는 은행에서 일한다.\n'
          '직업·일반 사실 → 단순현재',
      '<<She is working now.>>  →  그녀는 지금 일하고 있다.\n'
          '지금 진행 중 → 현재진행',
      '<<I stay at this hotel every summer.>>  →  나는 매년 여름 이 호텔에 묵는다.\n'
          '반복되는 습관 → 단순현재',
      '<<I am staying at this hotel this week.>>  →  나는 이번 주 이 호텔에 머물고 있다.\n'
          '일시적으로 이어지는 일 → 현재진행',
      '판단할 때는 한 가지 질문을 먼저 해 봅니다.\n'
          '평소에도 반복되거나 일반적으로 성립하는 일인가?  /  지금 진행되고 있는 장면인가?',
      '한 줄 정리  습관·사실은 단순현재, 지금 진행되는 장면은 현재진행인 경우가 많습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 현재진행의 모양 — am/is/are + 동사-ing',
    paragraphs: [
      '현재진행은 be동사의 현재형과 동사-ing를 함께 사용합니다.',
      '주어 · be동사 · 예문',
      '<<I>> — <<am>> — <<I am reading a book.>>  →  나는 책을 읽고 있다.',
      '<<he / she / it>> — <<is>> — <<She is cooking.>>  →  그녀는 요리하고 있다.',
      '<<you / we / they>> — <<are>> — <<They are waiting.>>  →  그들은 기다리고 있다.',
      'be동사가 주어에 맞는 현재형을 만들고, 동사-ing가 진행 중인 동작을 나타냅니다.',
      '한 줄 정리  현재진행의 기본 형태 = am / is / are + 동사-ing',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 바로 지금이 아니어도 됩니다 — 일시적인 기간',
    paragraphs: [
      '현재진행은 말하는 바로 그 순간만 나타내는 것은 아닙니다. 요즘, 이번 주처럼 현재를 중심으로 한 짧은 기간 동안 이어지는 일에도 사용할 수 있습니다.',
      '<<I am staying at a hotel this week.>>  →  나는 이번 주에 호텔에서 지내고 있다.\n'
          '→ 말하는 순간 방 안에 있지 않더라도, 이번 주라는 일시적인 기간의 상황입니다.',
      '<<She is studying a lot these days.>>  →  그녀는 요즘 공부를 많이 하고 있다.\n'
          '→ 요즘이라는 현재의 기간 동안 이어지는 모습입니다.',
      '한 줄 정리  현재진행은 “바로 지금”뿐 아니라 현재를 중심으로 한 일시적인 기간에도 사용할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 현재진행을 알아채는 단서',
    paragraphs: [
      '다음 표현들은 현재진행을 생각하게 해 주는 좋은 단서입니다. 하지만 단어 하나만 보고 정답을 고르지 않고 문장의 의미를 함께 확인합니다.',
      '단서 · 느낌',
      '<<now>> / <<right now>>  —  바로 지금 진행 중인지 확인',
      '<<at the moment>>  —  현재 이 순간의 장면인지 확인',
      '<<these days>>  —  요즘 일시적으로 이어지는 일인지 확인',
      '<<this week>> / <<this month>>  —  현재의 짧은 기간 동안 이어지는 일인지 확인',
      '반대로 <<every day>>, <<usually>>, <<often>> 등은 반복되는 습관인지 확인하게 해 주는 단서입니다.',
      '한 줄 정리  시간 표현이 있으면 동사의 시제를 예측할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 지금 성립하는 상태는 단순현재인 경우가 많습니다',
    paragraphs: [
      '“지금”과 관련 있다고 해서 모든 동사를 진행형으로 만들지는 않습니다. 생각·감정·바람·소유처럼 현재 성립하는 상태를 나타내는 동사는, 그 상태 자체를 현재의 사실로 말하기 때문에 기본적인 의미에서는 단순현재로 쓰는 경우가 많습니다.',
      '<<I know the answer.>>  →  나는 답을 안다.',
      '<<I like this song.>>  →  나는 이 노래를 좋아한다.',
      '<<I want some water.>>  →  나는 물을 좀 원한다.',
      '아래 동사들은 현재시제에서 자주 만나는 대표적인 상태동사입니다. 지금은 목록 전체를 외우기보다, “현재 성립하는 상태를 말하는가?”를 확인하는 데 활용합니다.',
      '생각·인식  <<know>>, <<understand>>, <<remember>>, <<believe>>  —  알다, 이해하다, 기억하다, 믿다',
      '감정·선호  <<like>>, <<love>>, <<hate>>, <<prefer>>  —  좋아하다, 사랑하다, 싫어하다, 더 좋아하다',
      '바람·필요  <<want>>, <<need>>  —  원하다, 필요로 하다',
      '소유·관계  <<have>>, <<own>>, <<belong>>  —  가지고 있다, 소유하다, ~의 것이다 / 속하다',
      '상태·의미  <<seem>>, <<mean>>, <<matter>>  —  ~처럼 보이다, 의미하다, 중요하다',
      '구성·포함  <<contain>>, <<include>>, <<consist>> (of)  —  포함하다, 포함하다, ~로 구성되다',
      '※ 같은 동사라도 다른 의미로 쓰이면 진행형이 가능해지는 경우가 있습니다. 이 단원에서는 위 동사들의 기본적인 상태 의미만 익힙니다.',
      '한 줄 정리  상태를 나타내는 동사는 그 상태를 현재의 사실로 말하므로 기본적인 의미에서는 단순현재를 쓰는 경우가 많습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 현재와 현재진행을 고르는 순서',
    paragraphs: [
      '① 의미를 먼저 봅니다. 평소의 습관·사실인지, 지금 진행되는 장면인지 생각합니다.',
      '② 시간 표현을 확인합니다. <<every day>>, <<usually>> / <<now>>, <<right now>> 같은 표현을 단서로 활용합니다.',
      '③ 문장의 형태를 만듭니다. 진행 중이면 am/is/are + 동사-ing, 습관·사실이면 단순현재를 사용합니다.',
      '④ 마지막으로 자연스러운 의미인지 확인합니다. 상태를 나타내는 동사라면 단순현재가 더 자연스러운지 살펴봅니다.',
      '한 줄 정리  의미 확인 → 단서 확인 → 형태 선택 → 문장 의미 다시 확인',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 원리 이해하기',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b08b-a1',
        prompt: '다음 설명은 맞을까요?',
        sentence: '현재진행은 평소 반복되는 습관을 나타내는 기본 표현이다.',
        correctIsO: false,
        explanation: '반복되는 습관은 기본적으로 단순현재로 나타냅니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b08b-a2',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'now가 보이면 지금 진행 중인 장면인지 먼저 확인할 수 있다.',
        correctIsO: true,
        explanation: 'now는 지금 진행 중인 장면인지 확인하게 해 주는 단서입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b08b-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'I live in Seoul.은 현재 성립하는 거주 사실을 나타내므로 단순현재가 자연스럽다.',
        correctIsO: true,
        explanation: '거주 사실은 현재의 상태·사실이므로 단순현재가 자연스럽습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b08b-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '현재진행은 말하는 바로 그 순간에만 사용할 수 있다.',
        correctIsO: false,
        explanation: 'this week, these days처럼 현재를 중심으로 한 일시적인 기간에도 사용할 수 있습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b08b-a5',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'I like this song.은 지금 성립하는 감정·태도를 나타내는 기본적인 단순현재 문장이다.',
        correctIsO: true,
        explanation: 'like는 기본적인 감정·태도 의미에서 보통 단순현재로 사용합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 단순현재와 현재진행 가르기',
    paragraphs: ['다음 문장이 단순현재인지 현재진행인지, 어떤 의미인지 골라 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b08b-b1',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence: 'She works at a bank.  →  그녀는 은행에서 일한다.',
        options: ['직업·일반 사실', '지금 진행 중'],
        correctIndex: 0,
        explanation: '직업·일반 사실 → 단순현재',
      ),
      GrammarMcProblem(
        id: 'b08b-b2',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence: 'She is working now.  →  그녀는 지금 일하고 있다.',
        options: ['습관', '지금 진행 중'],
        correctIndex: 1,
        explanation: 'now + 지금 진행 중 → 현재진행',
      ),
      GrammarMcProblem(
        id: 'b08b-b3',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence: 'I eat breakfast every day.  →  나는 매일 아침을 먹는다.',
        options: ['반복되는 습관', '지금 진행 중'],
        correctIndex: 0,
        explanation: 'every day → 반복되는 습관',
      ),
      GrammarMcProblem(
        id: 'b08b-b4',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence: 'I am eating breakfast now.  →  나는 지금 아침을 먹고 있다.',
        options: ['반복되는 습관', '지금 진행 중'],
        correctIndex: 1,
        explanation: '지금 먹는 중간 장면',
      ),
      GrammarMcProblem(
        id: 'b08b-b5',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence:
            'We are staying at a hotel this week.  →  우리는 이번 주에 호텔에서 지내고 있다.',
        options: ['일시적인 현재 상황', '변하지 않는 일반 사실'],
        correctIndex: 0,
        explanation: 'this week라는 일시적인 현재 상황',
      ),
      GrammarMcProblem(
        id: 'b08b-b6',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence: 'I know the answer.  →  나는 답을 안다.',
        options: ['지금 성립하는 상태', '진행 중인 동작'],
        correctIndex: 0,
        explanation: 'know는 지금 성립하는 상태를 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄 정리',
    paragraphs: [
      '현재진행 = 현재를 중심으로 진행되고 있는 일의 중간 장면을 보여 줍니다.',
      '비교  습관·사실은 단순현재, 지금 진행되는 장면은 현재진행.',
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b08bPractice = <GrammarMcProblem>[];

// ── B-09 과거 ────────────────────────────────────────────
// B-08과 같은 흐름: 목적 → 기본 → 확장 용법 → 신호 유추 → 한 줄 → 추가(대조)

const b09Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '과거시제는 일을 이미 지난 자리에 올려 두는 시제입니다. 이 단원에서는 형태를 외우는 일에 그치지 않고, 왜 과거인가를 말할 수 있게 합니다.',
      '끝난 사건, 그때의 상태와 이야기, 과거 구간 속의 습관을 나누어 읽고, 규칙·불규칙 과거형의 기본 모양을 자리로 확인합니다.',
      '과거 습관을 더 분명히 말하는 used to / would는 31-1 조동사2에서 이어서 봅니다. 여기서는 단순 과거형으로 그때의 반복을 읽는 데 집중합니다.',
      '한 줄 정리 : 과거시제 = 이미 지난 자리의 사건·상태·습관을 보여주는 시제입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 시제의 목적 — 과거형이 하는 일',
    paragraphs: [
      '시제는 화자가 일을 어느 시간 틀에 올려 놓을지 표시하는 장치입니다. ',
      '과거시제(단순 과거)는 일을 이미 지난 자리에 올려 둡니다.',
      '“그때 그런 일이 있었다 / 그런 상태였다”를 말합니다. ',
      '끝난 사건뿐 아니라, 그때의 상태·이야기도 과거 틀에 올립니다.',
      '학습 목표는 과거 형태 암기만이 아니라, 왜 과거인가? 를 말하는 것입니다. ',
      '— 끝난 사건인지, 그때 이야기인지, 과거 구간 속 습관인지.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 기본: 끝난 사실·사건',
    paragraphs: [
      '가장 직관적인 쓰임은 이미 끝난 사건·사실입니다.',
      '예) She visited Busan last year. → 작년에 부산을 방문했다. (끝남)',
      '예) I opened the door. → 문을 열었다. (과거 사건)',
      '형식(1~5)과 무관하게, 동사의 시제 선택이 사건의 시간 자리를 과거로 정합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 그때의 상태·이야기',
    paragraphs: [
      '과거 배경 속의 상태나 이야기 흐름도 과거형으로 말합니다. ',
      '“지금”이 아니라 “그때”의 장면을 과거 틀에 올려 둔 것입니다.',
      '예) It was cold that night. → 그날 밤은 추웠다. (그때 상태)',
      '예) She was tired after the trip. → 여행 후 피곤했다.',
      '이야기에서는 과거 사건들이 이어지며 장면을 만듭니다. ',
      '예) He entered the room and sat down.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 과거형의 모양 — 규칙과 불규칙',
    paragraphs: [
      '과거 틀에 올리는 표시는 동사마다 조금 다릅니다. 많은 동사는 뒤에 -ed를 붙입니다. work → worked, play → played, visit → visited.',
      '일부 동사는 모양 자체가 바뀝니다. go → went, see → saw, take → took, leave → left. 이런 동사를 불규칙 과거형이라고 부릅니다.',
      'be는 was / were로 나뉩니다. I / he / she / it was, you / we / they were. 주어의 수와 인칭에 따라 과거 표시가 달라지는 대표적인 경우입니다.',
      '형태를 모두 한 번에 외우려 하지 말고, 문장에서 “이미 지난 자리의 표시인가?”를 먼저 확인합니다. 자주 만나는 불규칙 동사는 쓰이며 익힙니다.',
      '한 줄 정리 : -ed 또는 불규칙 형태는 일을 과거 틀에 올려 두었다는 표시입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 과거 습관 — 그때 구간 속 반복',
    paragraphs: [
      '과거 배경 안에서 반복·습관을 말할 때도 과거형을 씁니다. ',
      '“매번 그렇게 했다”는 틀을 과거 구간에 올려 둔 것입니다.',
      '예) When I was young, I walked to school every day. ',
      '→ 어릴 때 매일 걸어 다녔다.',
      'B-08의 현재 습관(always + 현재)과 달리, ',
      '지금은 하지 않거나 그때 구간에 묶인 반복입니다. ',
      '같은 every day 라도 when I was… 같은 과거 구간 신호가 있으면 과거를 먼저 검토합니다.',
      '신호: when I was … / in those days / long ago / as a child 등.',
      '이 반복을 “예전에 하곤 했다”는 느낌으로 더 분명히 말할 때는 used to + 원형도 씁니다. would + 원형은 과거 구간의 반복 행동에 가깝습니다. 이 조동사 표현은 31-1 조동사2에서 이어서 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 신호로 유추 · 한 줄 기억',
    paragraphs: [
      '읽기 순서: ① 핵심(주어·동사) ② 시제 형태 ③ 시간 신호 ④ 용법(끝난 일/그때 상태/과거 습관).',
      'yesterday / last week / last year / … ago / in 2019 / when I was … 등이 있으면 → 과거 후보를 먼저 검토.',
      '예) They arrived an hour ago. → ago 가 과거 단서.',
      'often·every day 만 있고 과거 신호가 없으면 → 현재 습관(B-08)을 먼저 검토.',
      '한 줄: 과거시제 = 끝난 일·그때의 일(상태·습관)을 이미 지난 자리에 올리는 시제.',
      '※ have + p.p.(현재완료: 경험·결과 등)는 후속 단원에서 다룹니다. 이 레벨은 단순 과거에 집중합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 추가 학습 · 현재와 가른다',
    paragraphs: [
      '같은 “반복”이라도 시간 틀이 다릅니다.',
      '· 지금도 하는 습관 → 현재: She walks to school every morning.',
      '· 그때(어릴 때 등)의 습관 → 과거: When she was little, she walked to school every morning.',
      '· 어제 한 번 끝남 → 과거: She walked to school yesterday.',
      '신호와 “지금도인가 / 그때인가 / 한 번 끝인가”를 함께 보면 현재·과거가 갈립니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 왜 과거인가',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b09-a1',
        prompt: '이 문장에서 과거형이 하는 일로 가장 알맞은 것은?',
        sentence: 'She visited Busan last year.',
        options: [
          '지금도 반복되는 습관',
          '이미 끝난 과거 사건',
          '지금 진행 중인 장면',
          '앞으로의 계획',
        ],
        correctIndex: 1,
        explanation: 'last year이 과거 구간을 보여 주며, visited는 이미 끝난 사건을 과거 틀에 올려 둡니다.',
      ),
      GrammarMcProblem(
        id: 'b09-a2',
        prompt: 'It was cold that night.의 읽기로 알맞은 것은?',
        sentence: 'It was cold that night.',
        options: [
          '지금 춥다는 현재 상태',
          '그때의 상태를 과거 틀에 올려 둔다',
          '앞으로 추울 것이라는 예측',
          '습관적으로 매일 춥다는 현재의 반복',
        ],
        correctIndex: 1,
        explanation: 'that night은 그때를 가리키므로, was는 그때의 상태를 과거 틀에 올려 둡니다.',
      ),
      GrammarMcProblem(
        id: 'b09-a3',
        prompt: 'When I was young, I walked to school every day.에서 every day가 있어도 과거인 이유는?',
        sentence: 'When I was young, I walked to school every day.',
        options: [
          'every day가 있으면 언제나 현재이므로 잘못이다',
          'when I was young이 전체 상황을 과거 구간에 놓기 때문이다',
          'walked가 불규칙 동사라서이다',
          'school 앞에 to가 있어서이다',
        ],
        correctIndex: 1,
        explanation: 'every day는 반복의 신호이고, when I was young이 그 반복을 과거 구간에 묶어 둡니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b09-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '과거형은 끝난 사건만 나타내고, 그때의 상태는 나타내지 않는다.',
        correctIsO: false,
        explanation: '끝난 사건뿐 아니라 그때의 상태와 이야기도 과거 틀에 올립니다.',
      ),
      GrammarMcProblem(
        id: 'b09-a5',
        prompt: '빈칸에 알맞은 과거 형태는?',
        sentence: 'They _____ an hour ago. (arrive)',
        options: ['arrive', 'arrives', 'arrived', 'arriving'],
        correctIndex: 2,
        explanation: 'ago는 강한 과거 단서이고, arrive의 규칙 과거형은 arrived입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 형태와 현재·과거 가르기',
    paragraphs: ['형태와 시간 틀을 함께 가려 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b09-b1',
        prompt: 'go의 과거형으로 알맞은 것은?',
        sentence: 'She _____ home early.',
        options: ['goed', 'went', 'gone', 'going'],
        correctIndex: 1,
        explanation: 'go는 불규칙 동사로 과거형이 went입니다. goed는 쓰지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b09-b2',
        prompt: 'be의 과거형 짝으로 알맞은 것은?',
        sentence: 'I _____ tired. They _____ late.',
        options: [
          'was / was',
          'were / were',
          'was / were',
          'were / was',
        ],
        correctIndex: 2,
        explanation: 'I was, they were처럼 be의 과거는 주어에 따라 was / were로 나뉩니다.',
      ),
      GrammarMcProblem(
        id: 'b09-b3',
        prompt: '지금도 하는 습관에 더 자연스러운 것은?',
        sentence: '학교에 가는 습관',
        options: [
          'When she was little, she walked to school every morning.',
          'She walks to school every morning.',
          'She walked to school yesterday.',
          'She was walking to school then.',
        ],
        correctIndex: 1,
        explanation: '지금도 하는 습관은 단순현재가 자연스럽습니다. when she was little은 과거 구간입니다.',
      ),
      GrammarMcProblem(
        id: 'b09-b4',
        prompt: '어제 한 번 끝난 일에 자연스러운 것은?',
        sentence: '어제 학교에 걸어갔다.',
        options: [
          'She walks to school every morning.',
          'She is walking to school now.',
          'She walked to school yesterday.',
          'She will walk to school tomorrow.',
        ],
        correctIndex: 2,
        explanation: 'yesterday는 한 번 끝난 과거 사건의 신호이므로 walked가 자연스럽습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b09-b5',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'used to / would로 과거 습관을 더 분명히 말하는 방법은 31-1 조동사2에서 이어서 본다.',
        correctIsO: true,
        explanation: '이 단원은 단순 과거형으로 그때의 반복을 읽고, used to / would는 31-1 조동사2에서 이어서 봅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄 정리',
    paragraphs: [
      '과거시제는 이미 지난 자리의 사건·상태·습관을 보여 줍니다. 형태는 -ed 또는 불규칙 과거형, be는 was / were입니다.',
      '읽기 순서: 핵심을 찾고, 과거 형태와 시간 신호를 확인한 뒤, 끝난 일인지 그때의 상태·습관인지를 말합니다.',
      '현재의 습관과 과거의 습관은 시간 틀이 다릅니다. used to / would는 31-1 조동사2에서 이어서 봅니다.',
    ],
  ),
];

const b09Practice = <GrammarMcProblem>[
  GrammarMcProblem(
    id: 'b09-1',
    prompt: '과거형의 용법에 가장 가까운 것은?',
    sentence: 'She finished the report yesterday.',
    options: ['지금 습관', '끝난 과거 사건', '불변 진리', '임박 미래'],
    correctIndex: 1,
    explanation: 'yesterday + finished → 끝난 과거 사건.',
  ),
  GrammarMcProblem(
    id: 'b09-2',
    prompt: '과거형의 용법에 가장 가까운 것은?',
    sentence: 'When he was a child, he often played outside.',
    options: ['현재 습관만', '과거 구간 속 습관', '미래 계획', '4형식'],
    correctIndex: 1,
    explanation: 'when he was… + often played → 과거 구간 습관.',
  ),
  GrammarMcProblem(
    id: 'b09-3',
    prompt: '과거형의 용법에 가장 가까운 것은?',
    sentence: 'It was cold that night.',
    options: ['불변 진리 현재', '그때의 상태', '임박 미래', '시간표 현재'],
    correctIndex: 1,
    explanation: 'that night + was → 그때 상태.',
  ),
  GrammarMcProblem(
    id: 'b09-4',
    prompt: '과거 유추에 가장 도움이 되는 신호는?',
    sentence: 'They left _____.',
    options: ['every day', 'often', 'two hours ago', 'always'],
    correctIndex: 2,
    explanation: 'ago = 대표적 과거 신호.',
  ),
  GrammarMcProblem(
    id: 'b09-5',
    prompt: '빈칸에 자연스러운 것은?',
    sentence: 'He _____ the email last night.',
    options: ['sends', 'sent', 'will send', 'is about to send'],
    correctIndex: 1,
    explanation: 'last night → sent.',
  ),
  GrammarMcProblem(
    id: 'b09-6',
    prompt: '이 문장이 과거형인 이유로 가장 알맞은 것은?',
    sentence: 'I met her in 2018.',
    options: [
      'always 습관 때문에',
      '2018에 지난 사건을 과거 틀에 올리기 위해',
      '불변 진리라서',
      'be going to 계획이라서',
    ],
    correctIndex: 1,
    explanation: 'in 2018 = 지난 시점 + 끝난 만남.',
  ),
  GrammarMcProblem(
    id: 'b09-7',
    prompt: '지금도 하는 습관(every morning)에 자연스러운 것은?',
    sentence: 'every morning (현재 습관, B-08)',
    options: [
      'She walked to school every morning. (지금도라면 어색할 수 있음)',
      'She walks to school every morning.',
      'She will walked every morning.',
      'She about to walk every morning.',
    ],
    correctIndex: 1,
    explanation: '현재 습관 → walks (B-08).',
  ),
  GrammarMcProblem(
    id: 'b09-8',
    prompt: '어릴 때 매일 걷던 습관에 자연스러운 것은?',
    sentence: 'When she was little, … every morning',
    options: [
      'she walks to school every morning. (지금 습관 느낌)',
      'she walked to school every morning.',
      'she will walk to school yesterday.',
      'she is about to walk last year.',
    ],
    correctIndex: 1,
    explanation: 'when she was little → 과거 구간 습관 walked.',
  ),
  GrammarMcProblem(
    id: 'b09-9',
    prompt: '상황: 어제 문을 연 일. 알맞은 문장은?',
    sentence: '어제 문을 열었다',
    options: [
      'She opens the door yesterday.',
      'She opened the door yesterday.',
      'She will open the door yesterday.',
      'She is a door yesterday.',
    ],
    correctIndex: 1,
    explanation: 'yesterday → opened.',
  ),
  GrammarMcProblem(
    id: 'b09-10',
    prompt: '설명으로 옳지 않은 것은?',
    sentence: '과거시제',
    options: [
      '끝난 사건에도 쓸 수 있다.',
      '그때의 상태·습관에도 쓸 수 있다.',
      'always 가 있으면 반드시 과거만 쓴다.',
      'yesterday / ago 등이 과거 후보 신호다.',
    ],
    correctIndex: 2,
    explanation: 'always 는 현재 습관 신호인 경우가 많음 (B-08).',
  ),
];

// ── B-10 미래 ────────────────────────────────────────────
// 원고: docs/english_grammar/개념정리_수정본/16_시제_미래_내용정리_개정본.docx
// 맵 번호 17 (unitIndex 17) · IDs: E-GR-B-10-T / E-GR-B-10-P
// Word 파일명·표기 「16 시제 · 미래」; 앱 맵은 17 (16은 시제 · 과거)

const b10Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: 'will',
    definition:
        '말하는 순간의 결정·의지·약속·화자의 예측으로 미래를 나타내는 대표 표현(will + 동사원형)입니다. 예: The phone is ringing. I will answer it. → 전화가 울리네. 내가 받을게.',
  ),
  GrammarGlossaryEntry(
    term: 'be going to',
    definition:
        '이미 세운 계획이나 현재 보이는 근거에 따른 예측으로 미래를 말하는 표현(am/is/are going to + 동사원형)입니다. 예: I am going to study tonight. → 나는 오늘 밤 공부할 예정이다.',
  ),
  GrammarGlossaryEntry(
    term: 'be about to',
    definition:
        '어떤 일이 바로 일어나기 직전임을 나타내는 표현(am/is/are about to + 동사원형)입니다. 예: The movie is about to start. → 영화가 곧 시작하려 한다.',
  ),
  GrammarGlossaryEntry(
    term: 'be to',
    definition:
        '공식적으로 정해진 예정·지시·의무의 느낌을 주는 표현(am/is/are to + 동사원형)입니다. 예: The president is to visit the city next week. → 대통령은 다음 주 그 도시를 방문할 예정이다.',
  ),
  GrammarGlossaryEntry(
    term: '시간표 현재',
    definition:
        '기차·회의·프로그램처럼 미리 정해진 스케줄을 단순현재로 말하는 쓰임입니다. 예: The train leaves at 8:30 tomorrow. → 기차는 내일 8시 30분에 출발한다.',
  ),
];

const b10Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 미래를 말하는 방법은 하나가 아닙니다',
    paragraphs: [
      '과거시제가 일을 이미 지나간 시간에 놓았다면, 미래 표현은 아직 오지 않은 일을 앞쪽 시간에 놓고 말합니다. 그런데 영어는 미래의 일을 한 가지 형태로만 표현하지 않습니다.',
      '말하는 사람이 지금 결정하는지, 이미 계획한 일인지, 눈앞의 근거로 예상하는지, 곧 일어나기 직전인지, 공식적으로 정해진 일정인지에 따라 자주 쓰이는 표현이 달라집니다.',
      '<<I will call you tonight.>>  →  나는 오늘 밤 너에게 전화할게.\n'
          '지금의 의지·약속을 나타내는 대표적인 will',
      '<<I am going to visit my grandmother this weekend.>>  →  나는 이번 주말에 할머니를 방문할 예정이다.\n'
          '미리 세운 계획을 나타내는 대표적인 be going to',
      '<<The movie is about to start.>>  →  영화가 곧 시작하려 한다.\n'
          '바로 시작되기 직전의 상황',
      '한 줄 정리  미래 표현은 “언제 일어나는가”뿐 아니라 “그 미래를 어떤 태도로 말하는가”도 보여 줍니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. will — 그 자리의 결정·의지·약속·예측',
    paragraphs: [
      'will은 미래를 말할 때 매우 자주 쓰입니다. 특히 말하는 순간의 결정, 의지나 약속, 그리고 화자의 판단에 따른 예측에서 대표적으로 만납니다.',
      '① 말하는 순간의 결정',
      '<<The phone is ringing. I will answer it.>>  →  전화가 울리고 있다. 내가 받을게.\n'
          '상황을 보고 지금 결정',
      '② 의지·약속',
      '<<I will help you.>>  →  내가 너를 도와줄게.\n'
          '도와주겠다는 의지·약속',
      '③ 화자의 예측',
      '<<I think it will rain tomorrow.>>  →  내 생각에는 내일 비가 올 것이다.\n'
          '화자의 판단에 따른 예측',
      'will은 이 네 가지 의미로만 쓰인다는 뜻이 아닙니다. 이 단원에서는 초급 단계에서 가장 자주 만나는 대표적인 쓰임을 먼저 익힙니다.',
      '한 줄 정리  will은 미래의 일을 나타내는데 나중에 할 일에 대한 결정·의지·약속·예측을 말할 때 자주 사용합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. be going to — 이미 가진 계획·눈앞의 조짐',
    paragraphs: [
      'be going to는 미래의 일을 말하지만, will과 달리 이미 생각해 둔 계획이나 현재 보이는 근거를 바탕으로 한 예측에서 특히 자주 쓰입니다.',
      '① 이미 세운 계획',
      '<<I am going to study tonight.>>  →  나는 오늘 밤 공부할 예정이다.\n'
          '말하기 전에 이미 생각해 둔 계획',
      '② 지금 보이는 근거가 있는 예측',
      '<<Look at those dark clouds. It is going to rain.>>  →  저 먹구름을 봐. 비가 오려고 한다.\n'
          '현재 보이는 먹구름이 예측의 근거',
      '실제 영어에서는 will과 be going to가 겹쳐 쓰일 수 있는 경우도 있습니다. 처음에는 “지금 결정·약속·판단 → will”, “이미 가진 계획·눈앞의 근거 → be going to”라는 대표적인 차이부터 익힙니다.',
      '한 줄 정리  be going to는 미리 가진 계획이나 현재의 근거에서 이어지는 미래를 말할 때 자주 사용합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. be about to — 바로 일어나기 직전',
    paragraphs: [
      'be about to는 미래 중에서도 매우 가까운 순간을 보여 줍니다. 어떤 일이 막 시작되거나 일어나기 직전이라는 느낌이 강합니다.',
      '<<The movie is about to start.>>  →  영화가 곧 시작하려 한다.\n'
          '시작 직전',
      '<<I am about to leave.>>  →  나는 막 떠나려 한다.\n'
          '떠나기 직전',
      '그래서 be about to 자체에 “곧, 막 ~하려는” 느낌이 이미 들어 있습니다.',
      '한 줄 정리  be about to = 바로 일어나기 직전의 미래.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. be to — 공식적으로 정해진 예정·지시를 가볍게 익힙니다',
    paragraphs: [
      'be to + 동사원형은 일상적인 미래 표현의 중심은 아니지만, 공식적인 발표나 정해진 예정, 지시·의무처럼 개인의 즉석 선택보다 바깥에서 정해진 느낌을 줄 때 만날 수 있습니다.',
      '<<The president is to visit the city next week.>>  →  대통령은 다음 주에 그 도시를 방문할 예정이다.\n'
          '공식적으로 예정된 일정',
      '<<You are to remain here.>>  →  당신은 여기에 있어야 합니다.\n'
          '공식적인 지시·의무의 느낌',
      '이 단원에서는 be to를 자유롭게 영작하는 것보다, 문장에서 만났을 때 “공식적으로 정해진 예정이나 지시의 느낌이구나”라고 알아보는 것을 우선합니다.',
      '한 줄 정리  be to는 공식적으로 정해진 예정·지시를 나타내는 표현으로 가볍게 알아둡니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 시간 표현은 미래를 예측하게 해 주는 단서입니다',
    paragraphs: [
      'tomorrow, next week, soon, in two days 같은 표현은 아직 오지 않은 시간을 가리키므로 미래 표현을 예상하게 해 주는 강한 단서입니다. 하지만 단서만 보고 will을 자동으로 고르면 안 됩니다.',
      '<<tomorrow>>  —  내일  —  미래 표현을 먼저 검토',
      '<<next week>> / <<next year>>  —  다음 주 / 내년  —  미래 표현을 먼저 검토',
      '<<soon>>  —  곧  —  가까운 미래인지 확인',
      '<<in two days>>  —  이틀 후에  —  지금부터 이틀 뒤의 미래',
      '예를 들어 tomorrow가 있어도 이미 계획한 일이라면 be going to를 쓸 수 있고, 시간표에 정해진 일정이라면 단순현재를 쓸 수도 있습니다. 따라서 시간 표현은 정답이 아니라 힌트입니다.',
      '한 줄 정리  시간 표현을 보면 미래를 예측할 수 있지만, 최종 형태는 문장의 의미와 상황을 보고 고릅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 시간표 현재와 미래 표현을 가릅니다',
    paragraphs: [
      '미래의 일이라고 해서 항상 will이나 be going to를 쓰는 것은 아닙니다. 시간표·프로그램·공식 일정처럼 미리 정해진 스케줄은 단순현재로 표현하는 경우가 많습니다.',
      '<<The train leaves at 8:30 tomorrow.>>  →  기차는 내일 8시 30분에 출발한다.\n'
          '시간표에 정해진 일정 → 단순현재',
      '<<I am going to take the 8:30 train tomorrow.>>  →  나는 내일 8시 30분 기차를 탈 예정이다.\n'
          '내가 이미 세운 계획 → be going to',
      '<<I will take the next train.>>  →  나는 다음 기차를 탈게.\n'
          '지금 내린 결정 → will',
      '세 문장 모두 미래와 관련 있지만 초점이 다릅니다. “기차 자체의 시간표”는 단순현재, “내가 이미 가진 계획”은 be going to, “지금 결정한 선택”은 will로 보는 것이 기본입니다.',
      '<<The meeting starts at 10 tomorrow.>>  →  회의는 내일 10시에 시작한다.\n'
          '정해진 프로그램',
      '<<We are going to meet at 10 tomorrow.>>  →  우리는 내일 10시에 만날 예정이다.\n'
          '우리가 세운 계획',
      '한 줄 정리  시간표·프로그램 자체의 일정은 단순현재, 사람의 의지·계획·예측은 문맥에 따라 will이나 be going to 등을 사용합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 미래 표현을 고르는 순서',
    paragraphs: [
      '1. 의미를 먼저 봅니다.  —  지금 결정인가, 이미 세운 계획인가, 예측인가, 바로 직전인가, 공식 예정인가?',
      '2. 시간 단서를 확인합니다.  —  tomorrow, next week, soon 같은 말이 있는가?',
      '3. 일정의 주체를 봅니다.  —  시간표·프로그램 자체인가, 사람의 계획·결정인가?',
      '4. 알맞은 형태를 선택합니다.  —  will / be going to / be about to / be to / 시간표 단순현재',
      '5. 문장을 다시 읽고 의미가 자연스러운지 확인합니다.',
      '판단 순서  의미 → 시간 단서 → 시간표인지 사람의 태도인지 확인 → 미래 형태 선택 → 의미 확인',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 원리 이해하기',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b10-a1',
        prompt: '다음 설명은 맞을까요?',
        sentence: '미래의 일은 언제나 will로만 표현한다.',
        correctIsO: false,
        explanation:
            '미래의 일은 will뿐 아니라 be going to, be about to, be to, 시간표 단순현재 등으로도 말할 수 있습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b10-a2',
        prompt: '다음 설명은 맞을까요?',
        sentence: '이미 세운 계획을 말할 때 be going to를 사용할 수 있다.',
        correctIsO: true,
        explanation: '이미 세운 계획은 be going to의 대표적인 쓰임입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b10-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'be about to는 어떤 일이 바로 일어나기 직전이라는 느낌을 줄 수 있다.',
        correctIsO: true,
        explanation: 'be about to는 바로 일어나기 직전의 미래를 나타냅니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b10-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'tomorrow가 있으면 반드시 will을 써야 한다.',
        correctIsO: false,
        explanation: 'tomorrow는 미래의 단서이지만 will을 자동으로 결정하지는 않습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b10-a5',
        prompt: '다음 설명은 맞을까요?',
        sentence: '시간표에 정해진 미래 일정은 단순현재로 표현할 수 있다.',
        correctIsO: true,
        explanation: '시간표·프로그램처럼 정해진 미래 일정은 단순현재로 표현할 수 있습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b10-a6',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'be to는 일상 대화에서 모든 미래 표현을 대신할 수 있다.',
        correctIsO: false,
        explanation: 'be to는 공식적인 예정·지시 등을 나타낼 때 쓰이며, 모든 미래 표현을 대신하지는 않습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 어떤 미래 표현일까요?',
    paragraphs: ['다음 문장이 어떤 미래 표현(또는 시간표 현재)인지 골라 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b10-b1',
        prompt: '이 문장의 미래 표현은?',
        sentence:
            'The phone is ringing. I will answer it.  →  전화가 울리고 있다. 내가 받을게.',
        options: ['지금의 결정', '미리 세운 계획', '시간표 일정'],
        correctIndex: 0,
        explanation: '전화가 울리는 상황에서 지금 “내가 받을게”라고 결정합니다.',
      ),
      GrammarMcProblem(
        id: 'b10-b2',
        prompt: '이 문장의 미래 표현은?',
        sentence:
            'I am going to visit my grandmother this weekend.  →  나는 이번 주말에 할머니를 방문할 예정이다.',
        options: ['이미 세운 계획', '바로 직전', '시간표 일정'],
        correctIndex: 0,
        explanation: '이미 세운 방문 계획입니다.',
      ),
      GrammarMcProblem(
        id: 'b10-b3',
        prompt: '이 문장의 미래 표현은?',
        sentence:
            'Look at those clouds. It is going to rain.  →  저 구름을 봐. 비가 오려고 한다.',
        options: [
          '현재의 근거로 미래를 예측하는 표현',
          '과거의 습관을 나타내는 표현',
          '공식 지시나 명령을 나타내는 표현',
        ],
        correctIndex: 0,
        explanation: '현재 보이는 먹구름이 미래 예측의 근거입니다.',
      ),
      GrammarMcProblem(
        id: 'b10-b4',
        prompt: '이 문장의 미래 표현은?',
        sentence: 'The movie is about to start.  →  영화가 곧 시작하려 한다.',
        options: ['바로 일어나기 직전', '매일 반복되는 일정', '과거 사건'],
        correctIndex: 0,
        explanation: '영화가 시작되기 바로 직전입니다.',
      ),
      GrammarMcProblem(
        id: 'b10-b5',
        prompt: '이 문장의 표현은?',
        sentence: 'The train leaves at 8:30 tomorrow.  →  기차는 내일 8시 30분에 출발한다.',
        options: ['시간표의 단순현재', '즉흥적인 will', '임박한 be about to'],
        correctIndex: 0,
        explanation: '기차 자체의 시간표를 말하므로 단순현재입니다.',
      ),
      GrammarMcProblem(
        id: 'b10-b6',
        prompt: '이 문장의 미래 표현은?',
        sentence:
            'I am going to take the 8:30 train tomorrow.  →  나는 내일 8시 30분 기차를 탈 예정이다.',
        options: ['나의 계획', '기차의 시간표 자체', '과거의 사실'],
        correctIndex: 0,
        explanation: '기차 시간표가 아니라 화자의 개인 계획을 말합니다.',
      ),
      GrammarMcProblem(
        id: 'b10-b7',
        prompt: '이 문장의 미래 표현은?',
        sentence:
            'The president is to visit the city next week.  →  대통령은 다음 주에 그 도시를 방문할 예정이다.',
        options: [
          '공식적으로 정해진 예정이라는 표현',
          '현재 반복되는 습관이라는 표현',
          '과거에 진행 중이던 상황이라는 표현',
        ],
        correctIndex: 0,
        explanation: '공식적으로 예정된 방문을 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄 정리',
    paragraphs: [
      '미래 표현을 고를 때는 시간만 보지 말고, 지금의 결정인지·이미 가진 계획인지·근거가 있는 예측인지·임박했는지·시간표인지까지 함께 봅니다.',
      '한 줄 정리  미래는 아직 오지 않은 일을 말하지만, 어떤 형태를 고르느냐에 따라 의지·계획·예측·임박·공식 예정 같은 느낌이 달라집니다.',
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b10Practice = <GrammarMcProblem>[];

// ── B-10B 미래진행 ───────────────────────────────────────
// 원고: docs/english_grammar/개념정리_수정본/17_시제_미래진행_내용정리_개정본.docx
// 맵 번호 18 (unitIndex 18) · IDs: E-GR-B-10B-T / E-GR-B-10B-P
// Word 파일명·표기 「17 시제 · 미래진행」; 앱 맵은 18 (17은 시제 · 미래)

const b10bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '미래진행',
    definition:
        '미래의 특정 시각에 가 보았을 때 이미 진행 중인 장면을 보여 주는 표현(will be + 동사-ing)입니다. 예: I will be studying at ten. → 나는 열 시에 공부하고 있을 것이다.',
  ),
  GrammarGlossaryEntry(
    term: 'will be + -ing',
    definition:
        '주어와 관계없이 will be 뒤에 동사-ing를 두는 미래진행의 기본 형태입니다. 예: She will be waiting at the station. → 그녀는 역에서 기다리고 있을 것이다.',
  ),
  GrammarGlossaryEntry(
    term: '단순미래',
    definition:
        'will + 동사원형으로 앞으로 할 행동이나 일어날 일을 말하는 표현입니다. 예: I will call you at ten. → 나는 열 시에 너에게 전화할 것이다.',
  ),
  GrammarGlossaryEntry(
    term: '미래 시점 표현',
    definition:
        'at ten, this time tomorrow, when you arrive처럼 미래의 특정 시각·상황을 알려 주는 단서입니다. 예: At ten, I will be studying. → 열 시에 나는 공부하고 있을 것이다.',
  ),
  GrammarGlossaryEntry(
    term: '미래 상태',
    definition:
        'know, want처럼 상태를 나타내는 동사로 미래의 사실을 말할 때, 기본은 단순 미래 형태가 자연스러운 경우입니다. 예: I will know the result tomorrow. → 나는 내일 결과를 알게 될 것이다.',
  ),
];

const b10bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 현재의 카메라를 미래로 옮겨 봅니다',
    paragraphs: [
      '현재진행에서는 지금 이 순간에 카메라를 놓고 진행 중인 장면을 보았습니다. 미래진행은 같은 카메라를 미래의 특정 시각으로 옮깁니다.',
      '<<I am studying now.>>  →  나는 지금 공부하고 있다.\n'
          '지금 카메라를 놓으면 공부하는 장면이 보입니다.',
      '<<I will be studying at ten.>>  →  나는 열 시에 공부하고 있을 것이다.\n'
          '열 시에 카메라를 놓으면 공부하는 장면이 이미 진행 중입니다.',
      '두 문장은 시간만 다를 뿐, “진행 중인 장면을 보여 준다”는 생각은 같습니다.',
      '한 줄 정리  현재진행은 지금의 장면, 미래진행은 미래 시각의 장면입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 미래진행의 핵심 — 그 시각에 이미 진행 중',
    paragraphs: [
      '미래진행은 어떤 일이 미래에 일어난다는 사실만 말하지 않습니다. 미래의 한 시각을 찍었을 때 그 일이 이미 진행 중이라는 모습을 보여 줍니다.',
      '<<I will be sleeping at ten.>>  →  나는 열 시에 자고 있을 것이다.\n'
          '열 시에 잠자기 시작한다는 뜻이 아니라, 열 시에 가 보면 이미 자는 중이라는 그림입니다.',
      '<<She will be cooking at eight.>>  →  그녀는 여덟 시에 요리하고 있을 것이다.\n'
          '여덟 시라는 시점에 요리 장면이 펼쳐져 있습니다.',
      '<<This time tomorrow, we will be flying to Jeju.>>  →  내일 이 시각 우리는 제주도로 날아가고 있을 것이다.\n'
          '내일 같은 시각을 보았을 때 비행 중인 장면입니다.',
      '한 줄 정리  미래진행 = 미래 시각에 이미 열려 있는 중간 장면.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. will과 미래진행을 상황으로 가릅니다',
    paragraphs: [
      '둘 다 미래를 말하지만, 보고 싶은 장면이 다릅니다. 단순미래는 앞으로 할 행동이나 일어날 일을 말할 수 있고, 미래진행은 미래의 특정 시각에 그 행동이 진행 중인 모습을 보여 줍니다.',
      '<<I will call you at ten.>>  →  나는 열 시에 너에게 전화할 것이다.\n'
          '열 시에 “전화한다”는 앞일을 말합니다.',
      '<<I will be working at ten.>>  →  나는 열 시에 일하고 있을 것이다.\n'
          '열 시에 가 보면 이미 일하는 중입니다.',
      '<<She will start dinner at six.>>  →  그녀는 여섯 시에 저녁 식사를 시작할 것이다.\n'
          '여섯 시에 시작하는 행동에 초점이 있습니다.',
      '<<She will be eating dinner at six.>>  →  그녀는 여섯 시에 저녁을 먹고 있을 것이다.\n'
          '여섯 시에 식사 장면이 진행 중이라는 데 초점이 있습니다.',
      '중요한 것은 “will은 이것, 미래진행은 저것”이라는 용법 이름을 외우는 것이 아닙니다. 문장을 보고 미래의 그 시각에 행동이 시작되는지, 아니면 이미 진행 중인지 생각합니다.',
      '한 줄 정리  “그때 할 것”보다 “그때 하고 있을 것”을 보여 주면 미래진행을 먼저 생각합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 모양 — will be + 동사-ing',
    paragraphs: [
      '미래진행은 이미 배운 두 요소를 겹쳐 만든 모습입니다.',
      'will + be + 동사-ing',
      '<<She will be waiting.>>  →  그녀는 기다리고 있을 것이다.',
      '<<We will be driving.>>  →  우리는 운전하고 있을 것이다.',
      '<<Tom will be studying.>>  →  Tom은 공부하고 있을 것이다.',
      '주어가 바뀌어도 will 뒤에서는 be가 그대로 옵니다. 따라서 am/is/are를 고르는 현재진행과 달리 미래진행은 will be로 시작합니다.',
      '한 줄 정리  미래진행의 형태는 주어와 관계없이 will be + -ing입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 미래 시점을 알려 주는 표현은 강한 단서입니다',
    paragraphs: [
      '미래진행은 “어느 미래 시각에 진행 중인가?”를 보여 주는 경우가 많아서 미래 시점을 나타내는 표현과 잘 어울립니다.',
      '<<At nine, I will be studying.>>  →  아홉 시에 나는 공부하고 있을 것이다.',
      '<<This time tomorrow, she will be traveling.>>  →  내일 이 시각 그녀는 여행하고 있을 것이다.',
      '<<When you arrive, we will be eating dinner.>>  →  네가 도착할 때 우리는 저녁을 먹고 있을 것이다.',
      'at nine, this time tomorrow, when you arrive 같은 표현은 미래 시점을 찾게 해 주는 단서입니다. 하지만 단서가 있다고 해서 미래진행이 자동으로 정답이 되는 것은 아닙니다.',
      '<<I will call you at nine.>>  →  나는 아홉 시에 너에게 전화할 것이다.\n'
          'at nine이 있어도 “그 시각에 전화한다”는 행동이라 단순미래가 자연스럽습니다.',
      '한 줄 정리  미래 시점 표현을 보면 “그때 무엇이 진행 중일까?”를 먼저 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 미래진행은 꼭 긴 동작만 뜻하지 않습니다',
    paragraphs: [
      '미래진행을 “아주 오래 하는 동작”으로 외울 필요는 없습니다. 중요한 것은 동작의 길이가 아니라, 선택한 미래 시각에 그 동작의 중간을 보고 있다는 점입니다.',
      '<<At 8:05, the bus will be crossing the bridge.>>  →  8시 5분에 버스는 다리를 건너고 있을 것이다.',
      '다리를 건너는 일이 오래 지속되지 않더라도 8시 5분이라는 시점이 그 과정 안에 있다면 미래진행으로 표현할 수 있습니다.',
      '한 줄 정리  길고 짧음보다 “그 시각이 과정의 중간인가?”를 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 상태를 말할 때는 먼저 단순한 미래 사실인지 봅니다',
    paragraphs: [
      '현재진행에서 배운 것처럼, know, like, want처럼 상태를 나타내는 동사는 기본적인 상태 의미에서는 진행형보다 단순한 형태가 자연스러운 경우가 많습니다. 미래에서도 같은 원리를 먼저 적용합니다.',
      '<<I will know the result tomorrow.>>  →  나는 내일 결과를 알게 될 것이다.',
      '<<She will want some rest after the trip.>>  →  그녀는 여행 후에 휴식을 원할 것이다.',
      '이 단원에서는 상태동사의 세부 예외를 늘리지 않습니다. “진행 중인 동작 장면인가, 미래의 상태인가?”를 먼저 구분하면 됩니다.',
      '한 줄 정리  미래의 상태라면 무조건 will be + -ing로 만들지 않습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 미래진행을 고르는 순서',
    paragraphs: [
      '1. 먼저 미래의 특정 시각이나 상황이 있는지 봅니다.',
      '2. 그 시각에 행동이 새로 일어나는지, 이미 진행 중인지 생각합니다.',
      '3. 미래 시점 표현(at ten, this time tomorrow 등)은 단서로 활용합니다.',
      '4. 단순미래가 자연스러운지, will be + -ing가 자연스러운지 비교합니다.',
      '5. 완성한 문장을 다시 읽고 “그 시각의 장면”이라는 뜻이 살아 있는지 확인합니다.',
      '판단 순서  미래 시각 찾기 → 그때 이미 진행 중인가? → 형태 선택 → 의미 확인',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 이런 상황이라면 무엇이 자연스러울까요?',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b10b-a1',
        prompt: '가장 자연스러운 문장은?',
        sentence: '친구가 “오늘 밤 10시에 뭐 하고 있을 거야?”라고 묻습니다. 그 시각에는 이미 공부 중일 예정입니다.',
        options: [
          'I will study at ten.',
          'I will be studying at ten.',
          'I study at ten.',
        ],
        correctIndex: 1,
        explanation: '열 시에 가 보면 공부가 이미 진행 중인 장면입니다.',
      ),
      GrammarMcProblem(
        id: 'b10b-a2',
        prompt: '가장 자연스러운 문장은?',
        sentence: '“내가 10시에 전화할게.”처럼 10시에 할 행동을 약속하려고 합니다.',
        options: [
          'I will call you at ten.',
          'I will be calling you at ten.',
          'I am calling you every day.',
        ],
        correctIndex: 0,
        explanation: '열 시에 할 행동을 약속하는 말입니다. 그 시각의 진행 장면을 강조하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b10b-a3',
        prompt: '가장 자연스러운 문장은?',
        sentence: '내일 이 시각에는 비행기 안에서 이동 중일 예정입니다.',
        options: [
          'I will be flying this time tomorrow.',
          'I will fly at this time tomorrow.',
          'I flew at this time yesterday.',
        ],
        correctIndex: 0,
        explanation: '내일 이 시각이라는 미래 시점에 비행 중인 장면을 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'b10b-a4',
        prompt: '가장 자연스러운 문장은?',
        sentence: '친구가 8시에 집에 오면, 그때 가족은 이미 저녁 식사 중일 예정입니다.',
        options: [
          'We will eat dinner when you arrive.',
          'We will be eating dinner when you arrive.',
          'We ate dinner when you arrive.',
        ],
        correctIndex: 1,
        explanation: '네가 도착하는 시각에 저녁 식사가 이미 진행 중입니다.',
      ),
      GrammarMcProblem(
        id: 'b10b-a5',
        prompt: '가장 자연스러운 문장은?',
        sentence: '“나는 내일 그 답을 알게 될 거야.”처럼 미래의 상태를 말합니다.',
        options: [
          'I will know the answer tomorrow.',
          'I will be knowing the answer tomorrow.',
          'I am know the answer tomorrow.',
        ],
        correctIndex: 0,
        explanation: 'know는 기본적으로 상태를 나타내므로 여기서는 미래 상태를 단순하게 말합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 단순미래와 미래진행을 가릅니다',
    paragraphs: ['다음 문장이 단순미래인지 미래진행인지, 어떤 의미인지 골라 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b10b-b1',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence: 'I will start work at nine. / 나는 아홉 시에 일을 시작할 것이다.',
        options: ['아홉 시에 행동이 시작됨', '아홉 시에 이미 진행 중인 장면'],
        correctIndex: 0,
        explanation: 'start는 아홉 시에 시작할 행동에 초점이 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b10b-b2',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence: 'I will be working at nine. / 나는 아홉 시에 일하고 있을 것이다.',
        options: ['아홉 시에 행동이 시작됨', '아홉 시에 이미 진행 중인 장면'],
        correctIndex: 1,
        explanation: '아홉 시에 가 보면 일이 이미 진행 중입니다.',
      ),
      GrammarMcProblem(
        id: 'b10b-b3',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence: 'She will call Tom at eight. / 그녀는 여덟 시에 Tom에게 전화할 것이다.',
        options: ['그 시각에 할 행동', '그 시각에 이미 진행 중인 배경 장면'],
        correctIndex: 0,
        explanation: '여덟 시에 전화한다는 미래 행동입니다.',
      ),
      GrammarMcProblem(
        id: 'b10b-b4',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence:
            'She will be talking to Tom at eight. / 그녀는 여덟 시에 Tom과 이야기하고 있을 것이다.',
        options: ['그 시각에 하려는 행동을 나타내는 의미', '그 시각에 이미 진행 중인 장면을 나타내는 의미'],
        correctIndex: 1,
        explanation: '여덟 시에 대화가 진행 중인 장면입니다.',
      ),
      GrammarMcProblem(
        id: 'b10b-b5',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence:
            'This time next week, we will be staying in Busan. / 다음 주 이 시각 우리는 부산에 머물고 있을 것이다.',
        options: ['미래 시각에 펼쳐질 장면', '과거에 끝난 사건'],
        correctIndex: 0,
        explanation: '다음 주 이 시각이라는 미래 시점의 배경 장면입니다.',
      ),
      GrammarMcProblem(
        id: 'b10b-b6',
        prompt: '이 문장의 의미로 알맞은 것은?',
        sentence: 'I will know the result tomorrow. / 나는 내일 결과를 알게 될 것이다.',
        options: ['미래의 상태', '진행 중인 동작 장면'],
        correctIndex: 0,
        explanation: '결과를 아는 미래 상태를 말합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄 정리',
    paragraphs: [
      '미래진행 = 미래의 특정 시각에 가 보았을 때 이미 진행 중인 장면을 보여 주는 표현.',
      '판단 질문  “그때 무엇을 할까?”가 아니라 “그때 무엇을 하고 있을까?”를 보고 있는가?',
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b10bPractice = <GrammarMcProblem>[];

// ── B-11 시제 종합 ───────────────────────────────────────
// 원고: docs/english_grammar/개념정리_수정본/18_시제_종합_내용정리_최종본.docx
// 맵 번호 19 (unitIndex 19) · IDs: E-GR-B-11-T / E-GR-B-11-P
// Word 표기 「18 시제 종합」; 앱 맵은 19 (18은 시제 · 미래진행)

const b11Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '시제',
    definition:
        '일을 어느 시간에 놓고, 그 시간 속 모습을 어떤 형태로 보여 줄지 고르는 것입니다. 예: I study every day. → 나는 매일 공부한다.',
  ),
  GrammarGlossaryEntry(
    term: '현재',
    definition:
        '현재 성립하는 사실·상태, 반복 습관, 일반 사실, 시간표 일정을 말하는 틀입니다. 예: Water boils at 100°C. → 물은 100°C에서 끓는다.',
  ),
  GrammarGlossaryEntry(
    term: '현재진행',
    definition:
        '지금 또는 현재의 한시적인 기간에 진행 중인 장면을 보여 주는 표현(be + -ing)입니다. 예: She is studying these days. → 그녀는 요즘 공부하고 있다.',
  ),
  GrammarGlossaryEntry(
    term: '과거',
    definition:
        '이미 지나간 시간의 사건·상태·반복을 말하는 틀입니다. 예: I visited Busan last year. → 나는 지난해 부산을 방문했다.',
  ),
  GrammarGlossaryEntry(
    term: '미래',
    definition:
        '아직 오지 않은 일을 will / be going to / about to / be to / 시간표 현재 등으로 상황에 맞게 말하는 표현입니다. 예: I am going to visit my grandmother this weekend. → 나는 이번 주말에 할머니를 방문할 예정이다.',
  ),
  GrammarGlossaryEntry(
    term: '미래진행',
    definition:
        '미래의 특정 시각에 이미 진행 중일 장면을 보여 주는 표현(will be + -ing)입니다. 예: This time tomorrow, we will be flying to Jeju. → 내일 이 시각 우리는 제주도로 날아가고 있을 것이다.',
  ),
];

const b11Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 시제를 고를 때 동사 모양부터 보지 않습니다',
    paragraphs: [
      '시제 종합에서는 “이 단어가 있으면 현재, 저 단어가 있으면 과거”처럼 기계적으로 고르지 않습니다. 먼저 문장이 어느 시간에 놓여 있는지 보고, 그 시간 안에서 어떤 장면을 보여 주는지 확인합니다.',
      '판단의 큰 순서',
      '① 언제의 이야기인가? — 현재 / 과거 / 미래',
      '② 그 시간 속 모습은 무엇인가? — 사실·습관 / 진행 / 지나간 사건·상태 / 계획·임박·일정 / 미래 진행',
      '③ 시간 표현은 어떤 힌트를 주는가?',
      '④ 알맞은 동사 형태를 고른다.',
      '⑤ 완성한 문장의 의미가 상황과 맞는지 다시 확인한다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 같은 행동도 시간과 장면이 달라지면 형태가 달라집니다',
    paragraphs: [
      '<<She drinks tea every day.>>  →  그녀는 매일 차를 마신다.\n'
          '→ 현재의 반복되는 습관',
      '<<She is drinking tea now.>>  →  그녀는 지금 차를 마시고 있다.\n'
          '→ 현재 진행 중인 장면',
      '<<She drank tea yesterday.>>  →  그녀는 어제 차를 마셨다.\n'
          '→ 이미 지난 사건',
      '<<She will drink tea tomorrow.>>  →  그녀는 내일 차를 마실 것이다.\n'
          '→ 앞으로의 일',
      '<<She will be drinking tea at ten tomorrow.>>  →  그녀는 내일 열 시에 차를 마시고 있을 것이다.\n'
          '→ 미래의 특정 시각에 진행 중인 장면',
      '같은 drink라도 시제가 바뀌면 “언제”와 “어떤 모습”을 보여 주는지가 달라집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 현재와 현재진행 — 지금의 사실·습관인가, 지금 펼쳐지는 장면인가?',
    paragraphs: [
      '<<I live in Seoul.>>  →  나는 서울에 산다.\n'
          '→ 현재 성립하는 사실·상태',
      '<<He usually walks to school.>>  →  그는 보통 학교에 걸어간다.\n'
          '→ 현재의 습관',
      '<<She is reading a book now.>>  →  그녀는 지금 책을 읽고 있다.\n'
          '→ 지금 진행 중인 장면',
      '현재라고 해서 모두 진행형은 아닙니다. 현재 성립하는 사실·상태나 반복되는 습관은 단순현재로, 지금 펼쳐지는 동작 장면은 현재진행으로 표현하는 경우가 많습니다.',
      '구분 질문',
      '“평소에도 그런가?” → 현재 습관 후보',
      '“지금 그 장면이 진행 중인가?” → 현재진행 후보',
      'know, like, want 같은 상태동사는 기본 상태 의미에서 단순현재가 자연스러운 경우가 많다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 과거 — 이미 지나간 시간의 이야기',
    paragraphs: [
      '<<He left an hour ago.>>  →  그는 한 시간 전에 떠났다.\n'
          '→ 지나간 사건',
      '<<She was tired then.>>  →  그녀는 그때 피곤했다.\n'
          '→ 그때의 상태',
      '<<When I was young, I walked to school every day.>>  →  나는 어렸을 때 매일 학교에 걸어갔다.\n'
          '→ 과거의 특정 시기 안에서 반복된 습관',
      '과거의 상태라고 해서 지금은 반드시 그렇지 않다는 뜻은 아닙니다. 또한 과거의 습관이라고 해서 지금은 반드시 하지 않는다는 뜻도 아닙니다. 중요한 것은 그 이야기를 과거의 시간 틀에 놓았다는 점입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 미래 — 아직 오지 않은 일을 어떤 상황으로 말하는가?',
    paragraphs: [
      "<<I'll help you.>>  →  내가 도와줄게.\n"
          '→ 지금 말하면서 결정하거나 약속하는 장면',
      "<<I'm going to visit Busan this weekend.>>  →  나는 이번 주말에 부산을 방문할 예정이다.\n"
          '→ 이미 생각해 둔 계획',
      "<<Look at those clouds. It's going to rain.>>  →  저 구름을 봐. 비가 오겠다.\n"
          '→ 지금 보이는 근거에서 이어지는 예상',
      '<<The train is about to leave.>>  →  기차가 막 출발하려 한다.\n'
          '→ 바로 직전의 임박한 상황',
      '<<The students are to meet the principal at ten.>>  →  학생들은 열 시에 교장 선생님을 만나기로 되어 있다.\n'
          '→ 공식적으로 정해진 예정',
      '<<The train leaves at eight tomorrow.>>  →  기차는 내일 8시에 출발한다.\n'
          '→ 시간표·스케줄로 정해진 일정이므로 단순현재 가능',
      '미래 표현은 “will=미래”처럼 하나로 끝나지 않습니다. 상황을 먼저 보고 어떤 미래 표현이 가장 자연스러운지 고릅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 미래와 미래진행 — 그때 할 일인가, 그때 이미 하고 있을 일인가?',
    paragraphs: [
      '<<I will call you at ten.>>  →  나는 열 시에 너에게 전화할 것이다.\n'
          '→ 열 시에 할 행동',
      '<<I will be working at ten.>>  →  나는 열 시에 일하고 있을 것이다.\n'
          '→ 열 시에 가 보면 이미 진행 중인 장면',
      '<<This time tomorrow, we will be flying to Jeju.>>  →  내일 이 시각 우리는 제주도로 날아가고 있을 것이다.\n'
          '→ 미래 시각에 이미 비행 중인 장면',
      '구분 질문',
      '“그때 무엇을 할까?” → 단순미래 후보',
      '“그때 무엇을 하고 있을까?” → 미래진행 후보',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 시간 표현은 시제를 예측하게 해 주는 단서입니다',
    paragraphs: [
      '자주 만나는 단서',
      'every day / usually / often → 현재의 습관인지 확인',
      'now / right now → 지금 진행 중인지 확인',
      'yesterday / ago / last ... / in 2019 → 과거인지 확인',
      'tomorrow / next ... / soon → 미래인지 확인',
      'this time tomorrow / at ten tomorrow → 미래진행인지 확인',
      '단서가 있다고 해서 자동으로 정답이 되는 것은 아닙니다. 항상 문장의 의미를 함께 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 지금까지 배운 시제 지도',
    paragraphs: [
      '현재',
      '현재 성립하는 사실·상태 / 반복되는 습관 / 일반 사실 / 시간표 일정',
      '예: <<I live in Seoul.>> / 나는 서울에 산다.',
      '현재진행',
      '지금 또는 현재의 한시적인 기간에 진행 중인 장면',
      '예: <<I am studying now.>> / 나는 지금 공부하고 있다.',
      '과거',
      '이미 지나간 시간의 사건·상태·반복',
      '예: <<I studied yesterday.>> / 나는 어제 공부했다.',
      '미래',
      '아직 오지 않은 일을 상황에 맞는 표현으로 말함',
      '예: <<I will study tomorrow.>> / 나는 내일 공부할 것이다.',
      '미래진행',
      '미래의 특정 시각에 이미 진행 중일 장면',
      '예: <<I will be studying at ten.>> / 나는 열 시에 공부하고 있을 것이다.',
      '이 지도는 지금까지 배운 단순 시제와 진행을 한자리에 모아 본 것입니다. have + p.p.로 기준 시점과 연결하는 완료 시제는 바로 다음 단원부터 이어서 봅니다. 지금은 “어느 시간에 어떤 장면인가?”를 먼저 말할 수 있으면 충분합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 시간과 장면을 판단합니다',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11-a1',
        prompt: '이 문장에서 현재진행이 표현하려는 의미로 가장 알맞은 것은?',
        sentence: 'She is cooking now.',
        options: [
          '그녀는 평소에 요리하는 습관이 있다.',
          '그녀는 지금 요리하는 중이다.',
          '그녀는 이미 요리를 끝냈다.',
          '그녀는 나중에 요리할 예정이다.',
        ],
        correctIndex: 1,
        explanation: '현재진행은 ‘지금 요리하는 중’이라는 장면을 전달합니다. 습관이라면 보통 단순현재가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-a2',
        prompt: '이 문장에서 과거시제가 표현하려는 의미로 가장 알맞은 것은?',
        sentence: 'When I was young, I played here every day.',
        options: [
          '나는 지금도 매일 여기서 노는 현재의 반복 습관을 말한다는 뜻이다.',
          '나는 어렸을 때라는 과거 구간 안에서 반복해서 놀았다는 뜻이다.',
          '나는 지금 이 자리에서 한창 놀고 있는 진행 중이라는 뜻이다.',
          '나는 앞으로 이곳에서 매일 놀겠다는 미래 계획이라는 뜻이다.',
        ],
        correctIndex: 1,
        explanation:
            'every day가 있어도 when I was young이 전체 상황을 과거 구간에 놓으므로 ‘그때 반복되던 습관’으로 읽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-a3',
        prompt: '이 문장에서 단순현재가 표현하려는 의미로 가장 알맞은 것은?',
        sentence: 'I like this song.',
        options: [
          '지금 성립하는 나의 감정·태도를 사실처럼 말한다.',
          '지금 노래를 좋아하는 행동이 진행 중이라는 뜻이다.',
          '과거에는 좋아했지만 지금은 좋아하지 않는다는 뜻이다.',
          '앞으로 좋아하게 될 것이라는 예측이다.',
        ],
        correctIndex: 0,
        explanation:
            'like는 기본적인 감정·상태 의미에서 ‘지금 성립하는 태도’를 단순현재로 말하는 것이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-a4',
        prompt: '미래의 일인데 단순현재를 썼을 때 문장에서 전달하고 싶은 내용은?',
        sentence: 'The train leaves at eight tomorrow.',
        options: [
          '기차가 지금 막 출발하고 있다는 장면',
          '개인의 즉석 결정이 아니라 시간표에 정해진 일정이라는 느낌',
          '기차가 어제 이미 출발했다는 사실',
          '기차가 내일 8시에 출발할지 아직 모른다는 예측',
        ],
        correctIndex: 1,
        explanation: '내일의 일이지만, 화자는 개인의 결정이 아니라 이미 정해진 시간표 자체를 전달하고 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-a5',
        prompt: '이 문장에서 be going to가 전달하는 느낌으로 가장 알맞은 것은?',
        sentence: "Look at those dark clouds. It's going to rain.",
        options: [
          '지금 보이는 먹구름을 근거로 곧 비가 올 것이라고 예상한다.',
          '지금 대화하면서 비가 오기로 그 자리에서 즉석으로 결정한다.',
          '미리 정해진 시간표에 따라 비가 온다고 일정처럼 말한다.',
          '과거에 비가 내리던 장면을 머릿속으로 회상하고 있다.',
        ],
        correctIndex: 0,
        explanation: 'be going to는 여기서 먹구름이라는 현재의 근거에서 이어질 미래를 예상하는 느낌을 전달합니다.',
      ),
      GrammarMcProblem(
        id: 'b11-a6',
        prompt: '이 문장에서 미래진행이 표현하려는 의미로 가장 알맞은 것은?',
        sentence: 'I will be working at ten tomorrow.',
        options: [
          '내일 열 시에 일을 시작하겠다는 결정',
          '내일 열 시에 가 보면 일이 이미 진행 중일 것이라는 장면',
          '내일 열 시 전에 일을 모두 끝낼 것이라는 완료',
          '지금 이 순간 일을 하고 있다는 장면',
        ],
        correctIndex: 1,
        explanation: '미래진행은 내일 열 시에 가 보면 일이 이미 진행 중이라는 장면을 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'b11-a7',
        prompt: '이 문장에서 과거시제가 분명히 전달하는 내용은?',
        sentence: 'She was tired then.',
        options: [
          '그녀는 지금은 절대로 피곤하지 않다.',
          '그녀는 그때 피곤한 상태였다.',
          '그녀는 내일 피곤할 예정이다.',
          '그녀는 언제나 피곤한 사람이다.',
        ],
        correctIndex: 1,
        explanation:
            '과거형 was가 확실히 말해 주는 것은 ‘그때 피곤했다’는 상태입니다. 지금 상태까지 자동으로 결정하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-a8',
        prompt: '이 미래표현이 전달하는 느낌은?',
        sentence: '대화 중 상대가 힘들어 보여 그 자리에서 “I will help you.”라고 말했습니다.',
        options: [
          '평소에 반복해서 도와 주는 습관을 말하는 것이다.',
          '지금 말하면서 앞으로 도와주겠다고 결정·약속한다.',
          '이미 정해 둔 시간표의 일정을 알려 주는 것이다.',
          '과거에 이미 도와준 일을 떠올려 회상하는 것이다.',
        ],
        correctIndex: 1,
        explanation: '말하는 순간 앞으로 도와주겠다고 정하거나 약속하는 상황이라 will이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-a9',
        prompt: '이 문장에서 미래진행이 표현하려는 의미는?',
        sentence: 'This time tomorrow, we will be flying to Jeju.',
        options: [
          '내일 이 시각에는 제주도로 이동하는 과정이 이미 진행 중일 것이다.',
          '내일 이 시각에 비행을 시작하겠다고 지금 이 자리에서 말하며 결정한다.',
          '어제 이미 제주도로 가던 비행을 모두 마쳤다는 뜻이다.',
          '매일 같은 시각마다 제주도로 비행하는 반복되는 습관이다.',
        ],
        correctIndex: 0,
        explanation:
            'this time tomorrow가 미래의 기준 시각을 만들고, 그 시각에 비행 과정이 이미 진행 중입니다.',
      ),
      GrammarMcProblem(
        id: 'b11-a10',
        prompt: '시제를 판단할 때 시간 표현을 가장 알맞게 사용하는 방법은?',
        sentence: '시간 표현의 역할',
        options: [
          '시간 표현 하나만 보고 다른 상황은 보지 않고 시제를 바로 확정한다.',
          '시간 표현으로 가능한 시제를 좁힌 뒤 문장의 상황과 의미로 확인한다.',
          '시간 표현은 시제를 판단하는 일에 거의 도움이 되지 않는다고 본다.',
          '시간 표현은 현재시제인지 아닌지만 가려 내는 용도로 사용한다.',
        ],
        correctIndex: 1,
        explanation: '시간 표현은 좋은 힌트지만 정답표가 아닙니다. 먼저 후보를 좁히고 문맥과 의미로 최종 확인합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 비슷한 문장과 형태를 가릅니다',
    paragraphs: ['가장 자연스러운 문장을 골라 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11-b1',
        prompt: '평소 매일 저녁 7시에 공부하는 습관을 말하고 싶습니다. 가장 자연스러운 문장은?',
        sentence: '습관 장면',
        options: [
          'I study at seven every evening.',
          'I am studying at seven every evening.',
          'I studied at seven every evening.',
          'I will study at seven every evening.',
        ],
        correctIndex: 0,
        explanation: 'every evening은 반복되는 습관을 말하므로 단순현재가 가장 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-b2',
        prompt: '친구가 지금 전화로 “뭐 해?”라고 물었고, 실제로 책을 읽는 중입니다. 가장 자연스러운 문장은?',
        sentence: '지금 장면',
        options: [
          'I read a book now.',
          'I am reading a book now.',
          'I read a book every evening.',
          'I will read a book soon.',
        ],
        correctIndex: 1,
        explanation: '‘지금 실제로 읽는 중’이라는 장면이므로 현재진행이 필요합니다.',
      ),
      GrammarMcProblem(
        id: 'b11-b3',
        prompt: '‘한 시간 전에 이미 떠났다’는 뜻을 가장 자연스럽게 전달하는 문장은?',
        sentence: '과거 장면',
        options: [
          'He leaves an hour ago.',
          'He left an hour ago.',
          'He is leaving now.',
          'He will leave in an hour.',
        ],
        correctIndex: 1,
        explanation: 'an hour ago가 이미 지난 시점을 가리키므로 left가 맞습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-b4',
        prompt: '지금 대화 중 “그럼 내가 10시에 전화할게.”라고 바로 결정했습니다. 가장 자연스러운 문장은?',
        sentence: '즉석 결정',
        options: [
          'I call you at ten.',
          'I will call you at ten.',
          'I am going to call you at ten.',
          'I will be calling you at ten.',
        ],
        correctIndex: 1,
        explanation:
            '그 자리에서 바로 정한 약속이므로 will call이 가장 알맞습니다. going to는 미리 세운 계획의 느낌이 더 강합니다.',
      ),
      GrammarMcProblem(
        id: 'b11-b5',
        prompt: '이미 며칠 전부터 이번 주말 부산 여행을 계획해 두었습니다. 그 계획을 말할 때 가장 자연스러운 문장은?',
        sentence: '이미 세운 계획',
        options: [
          "I'm going to visit Busan this weekend.",
          'I will visit Busan this weekend.',
          'I visit Busan this weekend.',
          'I visited Busan this weekend.',
        ],
        correctIndex: 0,
        explanation: '며칠 전부터 세워 둔 계획을 말하므로 be going to가 가장 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-b6',
        prompt:
            '기차의 공식 시간표가 내일 8시 출발로 정해져 있습니다. ‘시간표상 출발 시각’을 가장 자연스럽게 전달하는 문장은?',
        sentence: '시간표',
        options: [
          'The train leaves at eight tomorrow.',
          'The train will leave at eight tomorrow.',
          'The train is going to leave at eight tomorrow.',
          'The train will be leaving at eight tomorrow.',
        ],
        correctIndex: 0,
        explanation:
            '‘공식 시간표상 8시 출발’이라는 정보를 전달하므로 단순현재 leaves가 가장 적절합니다. 다른 미래형도 문맥에 따라 가능하지만 초점이 달라집니다.',
      ),
      GrammarMcProblem(
        id: 'b11-b7',
        prompt: '내일 10시에 누군가 사무실을 보면, 나는 이미 일을 하는 중일 예정입니다. 가장 자연스러운 문장은?',
        sentence: '미래 진행 장면',
        options: [
          'I will work at ten tomorrow.',
          'I will be working at ten tomorrow.',
          'I work at ten tomorrow.',
          'I am working at ten tomorrow.',
        ],
        correctIndex: 1,
        explanation: '내일 10시에 가 보면 일이 이미 진행 중이라는 상황이므로 미래진행이 가장 정확합니다.',
      ),
      GrammarMcProblem(
        id: 'b11-b8',
        prompt: '기차가 플랫폼에서 이미 움직일 준비를 끝냈고 몇 초 뒤 출발하려 합니다. 가장 자연스러운 문장은?',
        sentence: '임박',
        options: [
          'The train is about to leave.',
          'The train leaves soon.',
          'The train will leave.',
          'The train is going to leave.',
        ],
        correctIndex: 0,
        explanation:
            '‘몇 초 뒤 바로 출발 직전’이라는 임박성을 가장 직접적으로 나타내는 것은 be about to입니다.',
      ),
      GrammarMcProblem(
        id: 'b11-b9',
        prompt: '‘어렸을 때는 매일 그 공원에서 놀았다’는 과거의 반복을 가장 자연스럽게 표현한 문장은?',
        sentence: '과거 습관',
        options: [
          'I play in the park every day when I was young.',
          'I played in the park every day when I was young.',
          'I am playing in the park every day when I was young.',
          'I will play in the park every day when I was young.',
        ],
        correctIndex: 1,
        explanation:
            'when I was young이 과거 구간을 만들고 every day가 그 안의 반복을 나타내므로 played가 맞습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-b10',
        prompt: '현재의 거주 사실로 ‘나는 서울에 산다’라고 말할 때 가장 자연스러운 문장은?',
        sentence: '현재 사실',
        options: [
          'I am living in Seoul now.',
          'I live in Seoul.',
          'I lived in Seoul.',
          'I will live in Seoul.',
        ],
        correctIndex: 1,
        explanation: '현재의 일반적인 거주 사실을 말하므로 단순현재 live가 가장 기본적이고 자연스럽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '종합 적용 C · 문맥을 읽고 가장 자연스러운 시제를 고릅니다',
    paragraphs: ['문맥을 읽고 알맞은 형태를 고릅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11-c1',
        prompt: '빈칸에 가장 알맞은 것은?',
        sentence:
            'A: Why can’t you meet me at 8 tonight? B: ____ at that time. / A: 오늘 밤 8시에 왜 못 만나? / B: 그때는 이미 일을 하고 있는 중일 거야.',
        options: [
          'I work',
          'I will work',
          'I will be working',
          'I am going to work',
        ],
        correctIndex: 2,
        explanation: '8시라는 미래 시각에 ‘일하는 중’인 장면이므로 will be working이 가장 정확합니다.',
      ),
      GrammarMcProblem(
        id: 'b11-c2',
        prompt: '빈칸에 가장 알맞은 것은?',
        sentence:
            'You hear the doorbell and decide at that moment to answer it. “____ it.” / 초인종이 울린 바로 그 순간 ‘내가 받을게’라고 결정했습니다.',
        options: ["I'll get", "I'm going to get", "I'm getting", 'I get'],
        correctIndex: 0,
        explanation: '초인종을 들은 바로 그 순간 내린 결정이므로 I’ll get이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-c3',
        prompt: '빈칸에 가장 알맞은 것은?',
        sentence:
            'You planned the trip three days ago. “We ____ Jeju next weekend.” / 3일 전에 이미 제주도 여행 계획을 세워 두었습니다.',
        options: [
          'will visit',
          'visit',
          'are going to visit',
          'will be visiting',
        ],
        correctIndex: 2,
        explanation: '이미 3일 전에 세워 둔 계획이므로 are going to visit가 가장 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-c4',
        prompt: '빈칸에 가장 알맞은 것은?',
        sentence:
            'Look at the child losing balance near the puddle. “He ____ into the water.” / 아이의 현재 모습을 보고 바로 이어질 일을 예상합니다.',
        options: ['will fall', 'is going to fall', 'falls', 'will be falling'],
        correctIndex: 1,
        explanation:
            '지금 보이는 아이의 균형 상태를 근거로 바로 이어질 미래를 예상하므로 is going to fall이 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-c5',
        prompt: '빈칸에 가장 알맞은 것은?',
        sentence:
            'The museum timetable says it opens at 9 tomorrow. “The museum ____ at 9 tomorrow.” / 개인의 계획이 아니라 박물관의 공식 운영 시간을 말합니다.',
        options: ['will open', 'opens', 'is going to open', 'will be opening'],
        correctIndex: 1,
        explanation: '공식 운영 시간표 자체를 전달하므로 단순현재 opens가 가장 적절합니다.',
      ),
      GrammarMcProblem(
        id: 'b11-c6',
        prompt: '빈칸에 가장 알맞은 것은?',
        sentence:
            'A: What are you doing right now? B: “I ____ dinner.” / 질문은 바로 지금 진행 중인 장면을 묻고 있습니다.',
        options: ['cook', 'am cooking', 'cooked', 'will cook'],
        correctIndex: 1,
        explanation: 'right now의 실제 진행 장면이므로 am cooking이 맞습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-c7',
        prompt: '빈칸에 가장 알맞은 것은?',
        sentence:
            '“When I was in elementary school, I ____ the bus every morning.” / 초등학생이던 과거 구간 안에서 반복된 습관을 말합니다.',
        options: ['take', 'am taking', 'took', 'will take'],
        correctIndex: 2,
        explanation: '초등학생이던 과거 구간의 반복 습관이므로 took가 맞습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-c8',
        prompt: '빈칸에 가장 알맞은 것은?',
        sentence:
            '“At 3 tomorrow afternoon, the bus ____ the bridge.” The speaker imagines the bus in the middle of crossing at 3. / 내일 3시라는 미래 시각이 다리를 건너는 과정의 중간에 있습니다.',
        options: [
          'crosses',
          'is going to cross',
          'will cross',
          'will be crossing',
        ],
        correctIndex: 3,
        explanation:
            '내일 3시가 다리를 건너는 과정의 중간이라는 설정이므로 will be crossing이 가장 정확합니다.',
      ),
      GrammarMcProblem(
        id: 'b11-c9',
        prompt: '미래의 ‘알고 있는 상태’를 자연스럽게 표현한 것은?',
        sentence: '“I ____ the answer tomorrow.” know는 기본적인 상태 의미로 사용됩니다.',
        options: [
          'will know',
          'will be knowing',
          'am going to knowing',
          'know yesterday',
        ],
        correctIndex: 0,
        explanation: 'know는 기본적인 상태 의미이므로 미래의 상태는 will know로 표현하는 것이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11-c10',
        prompt: '공식 안내문에서 정해진 예정·지시를 나타내려 합니다. 빈칸에 가장 알맞은 것은?',
        sentence:
            'The notice says: “All applicants ____ at the main office at 9 a.m.” / 개인의 즉석 결정이 아니라 공식적으로 정해진 예정이라는 상황입니다.',
        options: [
          'are to report',
          'will be reporting',
          'reported',
          'are reporting every day',
        ],
        correctIndex: 0,
        explanation:
            'be to는 공식적으로 정해진 예정·지시를 나타낼 수 있습니다. 안내문에서 ‘9시에 본부에 보고해야 한다’는 뜻에 가장 잘 맞습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄 정리',
    paragraphs: [
      '시제 = 일을 어느 시간에 놓고, 그 시간 속 모습을 어떤 형태로 보여 줄지 고르는 것.',
      '언제의 이야기인가? → 그때 어떤 모습인가? → 단서 확인 → 형태 선택 → 의미 확인',
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b11Practice = <GrammarMcProblem>[];

// ── B-11B 현재완료 ───────────────────────────────────────
// 원고: docs/english_grammar/개념정리_수정본/21_시제_현재완료_내용정리_개정본.docx
// 맵 번호 20 (unitIndex 20) · IDs: E-GR-B-11B-T / E-GR-B-11B-P
// Word 파일명·표기 「21 시제 · 현재완료」; 앱 맵은 20 (19는 시제 종합)

const b11bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '현재완료',
    definition:
        '과거의 일을 현재 기준점과 연결해서 보는 표현(have/has + p.p.)입니다. 예: I have finished my homework. → 나는 숙제를 끝냈다. (지금 끝난 상태)',
  ),
  GrammarGlossaryEntry(
    term: 'have/has + p.p.',
    definition:
        '현재완료의 기본 형태. have/has가 현재 기준점을 만들고, 뒤의 과거분사가 그 이전의 일을 연결합니다. 예: She has visited London. → 그녀는 런던에 가 본 적이 있다.',
  ),
  GrammarGlossaryEntry(
    term: '단순과거',
    definition:
        '이미 지나간 시간의 한 시점·구간에 초점을 두고 사건·상태를 말하는 표현입니다. 예: I finished my homework yesterday. → 나는 어제 숙제를 끝냈다.',
  ),
  GrammarGlossaryEntry(
    term: 'for / since',
    definition:
        '과거부터 지금까지 이어진 시간을 보여 주는 단서. for는 기간, since는 시작점입니다. 예: I have lived here for five years. / I have lived here since 2021. → 나는 5년 동안 / 2021년부터 여기에 살고 있다.',
  ),
  GrammarGlossaryEntry(
    term: '경험·완료·결과·계속',
    definition:
        '현재완료가 보여 주는 네 가지 대표 이미지. 서로 다른 규칙이 아니라 같은 원리에서 나오는 모습입니다. 예: I have been to Japan. (경험) / I have just finished. (완료) / I have lost my key. (결과) / I have lived here for five years. (계속)',
  ),
];

const b11bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 먼저 이미 아는 현재와 과거부터 봅니다',
    paragraphs: [
      '현재시제는 지금 성립하는 사실·상태나 반복되는 일을 말합니다. 과거시제는 이미 지나간 시간의 일을 말합니다. 현재완료는 이 둘과 달리, 과거의 일과 현재를 하나의 시간 흐름 안에서 연결해서 봅니다.',
      '<<I live in Seoul.>>  →  나는 서울에 산다.\n'
          '→ 현재를 기준으로 지금 성립하는 사실을 말합니다.',
      '<<I lived in Busan five years ago.>>  →  나는 5년 전에 부산에 살았다.\n'
          '→ 5년 전이라는 지나간 시간의 이야기를 합니다.',
      '<<I have lived here for five years.>>  →  나는 이곳에서 5년 동안 살아왔다.\n'
          '→ 5년 전부터 지금까지 이어진 시간을 함께 봅니다.',
      '현재와 과거는 “지금인가, 그때인가?”를 묻는 느낌이 강합니다. 완료는 여기에 한 가지 질문을 더합니다. “그 기준 시점까지 시간이 어떻게 이어져 왔는가?”를 보는 것입니다.',
      '한 줄 정리  현재는 “지금”, 과거는 “그때”, 현재완료는 “과거에서 지금까지”의 시간 흐름을 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 현재완료는 한국어에서 조금 낯선 표현입니다',
    paragraphs: [
      '한국어에도 완료·경험·계속 같은 의미는 있지만, 영어의 have/has + p.p.와 정확히 일대일로 대응하는 하나의 형태는 없습니다. 그래서 한국어 번역만 보면 서로 다른 표현처럼 느껴지는 문장들이 영어에서는 모두 현재완료가 될 수 있습니다.',
      '<<I have been to Jeju.>>  →  나는 제주도에 가 본 적이 있다.',
      '<<I have finished my homework.>>  →  나는 숙제를 다 했다.',
      '<<I have lost my key.>>  →  나는 열쇠를 잃어버렸다.',
      '<<I have lived here for three years.>>  →  나는 이곳에서 3년 동안 살아왔다.',
      '한국어에서는 “가 본 적이 있다 / 다 했다 / 잃어버렸다 / 살아왔다”처럼 표현이 달라집니다. 영어에서는 네 문장 모두 과거의 어느 한 점만 말하는 것이 아니라, 과거의 일이 지금과 연결되어 있다는 공통 이미지로 볼 수 있습니다.',
      '한 줄 정리  현재완료는 한국어 뜻 하나로 외우기보다 “과거와 지금의 연결”이라는 이미지로 이해합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 과거는 “그때”, 현재완료는 “지금까지”',
    paragraphs: [
      '현재완료를 가장 쉽게 이해하는 방법은 같은 내용의 단순과거와 나란히 비교하는 것입니다.',
      '<<I saw the movie yesterday.>>  →  나는 어제 그 영화를 봤다.\n'
          '→ 관심은 “어제”라는 끝난 과거 시점에 있습니다.',
      '<<I have seen the movie.>>  →  나는 그 영화를 본 적이 있다.\n'
          '→ 정확히 언제 봤는지보다 지금까지의 경험 안에 그 일이 있다는 점이 중요합니다.',
      '시간 이미지를 단순하게 그리면 다음과 같습니다.',
      '단순과거 : 과거 ● ───────── 지금\n'
          '→ 과거의 한 지점에 초점을 둡니다.',
      '현재완료 : 과거 ─────────▶ 지금\n'
          '→ 과거에서 지금까지 이어지는 시간 범위를 함께 봅니다.',
      '여기서 “기간”은 반드시 어떤 행동이 계속되고 있다는 뜻만은 아닙니다. 그 기간 안에 경험이 있었을 수도 있고, 일이 끝났을 수도 있고, 과거의 결과가 지금까지 남아 있을 수도 있습니다.',
      '한 줄 정리  단순과거는 과거의 한 점을 보고, 현재완료는 지금까지의 시간 범위를 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 왜 이름이 “현재”완료일까요?',
    paragraphs: [
      '현재완료의 일이 실제로는 과거에 일어났더라도, 이 표현이 바라보는 기준점은 현재입니다. 그래서 이름에 “현재”가 들어갑니다.',
      '<<I have finished my homework.>>  →  나는 숙제를 다 했다.\n'
          '→ 숙제를 끝낸 순간은 과거지만, 지금 보니 숙제가 끝난 상태라는 점을 말합니다.',
      '<<I have lost my key.>>  →  나는 열쇠를 잃어버렸다.\n'
          '→ 열쇠를 잃은 일은 과거지만, 보통 지금 열쇠가 없는 상황과 연결해서 말합니다.',
      '따라서 현재완료의 “현재”는 행동이 지금 일어났다는 뜻이 아닙니다. 과거의 일을 현재라는 기준점에서 바라보고 있다는 뜻입니다.',
      '한 줄 정리  현재완료의 “현재”는 행동의 시간이 아니라 바라보는 기준점입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 모양 — have/has + 과거분사(p.p.)',
    paragraphs: [
      '현재완료의 기본 형태는 have/has + 과거분사(p.p.)입니다. have/has가 현재의 기준점을 만들고, 뒤의 p.p.가 그 이전의 일을 연결하는 형태로 먼저 익힙니다.',
      '<<I have finished my homework.>>  →  나는 숙제를 다 했다.',
      '<<We have seen the movie.>>  →  우리는 그 영화를 본 적이 있다.',
      '<<She has lost her key.>>  →  그녀는 열쇠를 잃어버렸다.',
      '<<Tom has lived here for five years.>>  →  Tom은 이곳에서 5년 동안 살아왔다.',
      '주어에 따라 have와 has가 달라집니다.',
      'I / you / we / they → have',
      'he / she / it 또는 하나의 사람·사물 → has',
      '뒤의 동사는 과거형이 아니라 과거분사(p.p.)를 사용합니다. 규칙동사는 과거형과 같은 모습인 경우가 많지만, 불규칙동사는 별도의 p.p. 형태가 있습니다.',
      '대표 p.p. : finish → finished / visit → visited / see → seen / go → gone / be → been / eat → eaten / write → written',
      '한 줄 정리  현재완료 = have/has + p.p.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 과거와 지금이 연결되는 네 가지 대표 이미지',
    paragraphs: [
      '문법책에서는 현재완료를 경험·완료·결과·계속으로 나누어 설명합니다. 네 가지 이름을 먼저 외우기보다, 모두 “과거에서 지금까지”라는 같은 시간 범위 안에서 어떤 이미지가 보이는지 먼저 확인합니다.',
      '① 지금까지 해 본 일이 있습니다 — 경험',
      '<<I have been to Japan twice.>>  →  나는 일본에 두 번 가 본 적이 있다.\n'
          '→ 지금까지 살아온 시간 안에 일본에 간 경험이 두 번 있습니다.\n'
          '→ 문법책에서는 이런 이미지를 “경험”이라고 부릅니다.',
      '② 지금까지 하던 일이 끝났습니다 — 완료',
      '<<I have finished my homework.>>  →  나는 숙제를 다 했다.\n'
          '→ 지금까지 하던 숙제가 현재 기준으로 끝나 있습니다.\n'
          '→ 문법책에서는 이런 이미지를 “완료”라고 부릅니다.',
      '③ 과거의 일이 지금 상태에 영향을 남겼습니다 — 결과',
      '<<I have lost my key.>>  →  나는 열쇠를 잃어버렸다.\n'
          '→ 과거의 사건이 지금 열쇠가 없는 상황과 연결됩니다.\n'
          '→ 문법책에서는 이런 이미지를 “결과”라고 부릅니다.',
      '④ 과거부터 지금까지 이어지고 있습니다 — 계속',
      '<<I have lived here for five years.>>  →  나는 이곳에서 5년 동안 살아왔다.\n'
          '→ 5년 전에 시작된 상태가 지금까지 이어지고 있습니다.\n'
          '→ 문법책에서는 이런 이미지를 “계속”이라고 부릅니다.',
      '네 가지는 서로 완전히 다른 문법이 아닙니다. 모두 과거의 일을 현재라는 기준점과 연결해서 바라본다는 공통 원리에서 나옵니다.',
      '한 줄 정리  경험·완료·결과·계속은 모두 “과거 ─────▶ 지금”이라는 하나의 원리에서 나옵니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 단순과거와 현재완료를 가릅니다',
    paragraphs: [
      '두 표현을 가를 때 가장 먼저 “과거의 정확한 시점 자체가 중요한가, 아니면 지금까지의 연결이 중요한가?”를 봅니다.',
      '<<I visited Jeju last year.>>  →  나는 작년에 제주도를 방문했다.\n'
          '→ last year라는 끝난 과거 시간이 중요하므로 단순과거가 자연스럽습니다.',
      '<<I have been to Jeju.>>  →  나는 제주도에 가 본 적이 있다.\n'
          '→ 정확히 언제였는지보다 지금까지의 경험이 중요하므로 현재완료가 자연스럽습니다.',
      '<<She lost her key yesterday.>>  →  그녀는 어제 열쇠를 잃어버렸다.\n'
          '→ 어제 있었던 사건을 말합니다.',
      '<<She has lost her key.>>  →  그녀는 열쇠를 잃어버렸다.\n'
          '→ 과거의 사건이 지금 상황과 연결된 이미지를 보여 줍니다.',
      '판단 질문',
      '• “그때 언제 무슨 일이 있었나?”가 중요한가? → 단순과거를 먼저 생각합니다.',
      '• “지금까지 어떤 일이 있었고 지금과 어떻게 연결되는가?”가 중요한가? → 현재완료를 먼저 생각합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 끝난 과거 시간을 딱 찍으면 보통 단순과거를 씁니다',
    paragraphs: [
      '현재완료는 지금까지의 시간 범위를 바라보기 때문에, 이미 끝난 과거 시간을 정확히 지정하는 표현과는 기본적으로 잘 어울리지 않습니다.',
      '<<I saw Tom yesterday.>>  →  나는 어제 Tom을 봤다.\n'
          '→ yesterday는 끝난 과거 시간을 가리키므로 단순과거가 자연스럽습니다.',
      '기초 단계에서는 다음과 같은 표현이 나오면 끝난 과거 구간인지 먼저 확인합니다.',
      'yesterday / last week / last year',
      'two days ago / an hour ago',
      'in 2020 / when I was young',
      '반대로 현재완료는 지금까지의 시간과 연결되는 표현과 자주 만납니다.',
      'ever / never — 지금까지의 경험',
      'already / just / yet — 지금을 기준으로 완료 여부',
      'so far — 지금까지',
      'for / since — 과거부터 지금까지 이어진 시간',
      '다만 이런 표현은 자동 정답표가 아닙니다. 시간 표현에서 힌트를 얻고, 마지막에는 문장이 말하려는 시간 이미지를 확인합니다.',
      '한 줄 정리  끝난 과거 시점을 말하면 단순과거, 지금까지의 시간을 보면 현재완료를 먼저 검토합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. for와 since — 지금까지 얼마나 이어졌는가',
    paragraphs: [
      '계속의 이미지에서는 for와 since를 자주 만납니다. 둘 다 과거와 지금을 연결하지만, 바라보는 부분이 다릅니다.',
      'for + 기간',
      '<<I have lived here for five years.>>  →  나는 이곳에서 5년 동안 살아왔다.\n'
          '→ 얼마 동안 이어졌는지를 보여 줍니다.',
      '<<She has studied English for three years.>>  →  그녀는 3년 동안 영어를 공부해 왔다.',
      'since + 시작점',
      '<<I have lived here since 2021.>>  →  나는 2021년부터 이곳에서 살아왔다.\n'
          '→ 언제부터 이어졌는지를 보여 줍니다.',
      '<<She has known Tom since middle school.>>  →  그녀는 중학교 때부터 Tom을 알고 지냈다.',
      '시간 이미지',
      'for five years : [ 5년 동안의 기간 ] ─────▶ 지금',
      'since 2021 : 2021년(시작점) ─────────────▶ 지금',
      '한 줄 정리  for는 이어진 기간, since는 이어지기 시작한 시점을 보여 줍니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '10. 현재완료를 고르는 순서',
    paragraphs: [
      '1. 먼저 문장이 과거의 한 시점을 말하는지, 현재와 연결된 시간을 말하는지 봅니다.',
      '2. 과거 사건 하나만 말하는지, 과거에서 지금까지의 시간 범위를 함께 보는지 생각합니다.',
      '3. yesterday / ago처럼 끝난 과거 시점이 있는지 확인합니다.',
      '4. for / since / ever / already 같은 표현은 판단의 힌트로 활용합니다.',
      '5. 현재완료라면 have/has + p.p. 형태가 맞는지 확인합니다.',
      '6. 마지막으로 문장을 다시 읽고 “지금까지”의 이미지가 살아 있는지 확인합니다.',
      '판단 순서  시간 확인 → 과거 한 점인가? 지금까지인가? → 단서 확인 → 형태 선택 → 의미 확인',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 과거와 현재완료의 시간 이미지를 가릅니다',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11b-a1',
        prompt: '이 시제가 표현하려는 의미는?',
        sentence: 'I visited Busan last year. / 나는 작년에 부산을 방문했다.',
        options: [
          '지금까지 부산에 간 경험이 있다는 것',
          '작년이라는 과거 시점에 부산을 방문했다는 것',
          '지금 부산을 방문하고 있다는 것',
          '앞으로 부산을 방문할 예정이라는 것',
        ],
        correctIndex: 1,
        explanation:
            'last year는 끝난 과거 시점을 가리킵니다. 지금까지의 경험보다 작년에 있었던 사건 자체에 초점이 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-a2',
        prompt: '현재완료를 사용해 전달하려는 내용은?',
        sentence: 'I have been to Busan. / 나는 부산에 가 본 적이 있다.',
        options: [
          '정확히 어제 부산을 방문했다',
          '지금까지의 경험 안에 부산 방문이 있다',
          '지금 부산을 방문하고 있다',
          '부산에서 계속 살고 있다',
        ],
        correctIndex: 1,
        explanation: '현재완료는 정확한 과거 시점보다 지금까지의 경험 안에 그 일이 있다는 점을 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-a3',
        prompt: '현재완료가 전달하는 이미지로 가장 자연스러운 것은?',
        sentence: 'She has lost her key. / 그녀는 열쇠를 잃어버렸다.',
        options: [
          '열쇠를 잃은 정확한 과거 시각이 중요하다',
          '과거에 열쇠를 잃은 일이 지금 상황과 연결되어 있다',
          '앞으로 열쇠를 잃을 예정이다',
          '지금 열쇠를 잃어버리는 중이다',
        ],
        correctIndex: 1,
        explanation: '열쇠를 잃은 일은 과거지만, 보통 그 결과가 지금 상황과 연결되어 있음을 말합니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-a4',
        prompt: '이 문장의 시간 이미지는?',
        sentence: 'I have lived here for five years. / 나는 이곳에서 5년 동안 살아왔다.',
        options: [
          '5년 전에 살았지만 지금은 살지 않는다',
          '5년 전부터 지금까지 이어져 있다',
          '정확히 5년 뒤에 살 예정이다',
          '지금 막 이사 왔다',
        ],
        correctIndex: 1,
        explanation: 'for five years는 5년 전부터 지금까지 이어진 기간을 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-a5',
        prompt: '현재완료라는 이름의 “현재”가 뜻하는 것은?',
        sentence: '현재완료의 “현재”는 무엇을 가리킬까요?',
        options: [
          '행동이 반드시 지금 일어나고 있다는 뜻',
          '바라보는 기준점이 현재라는 뜻',
          '현재진행과 같은 뜻',
          '과거와 관계가 없다는 뜻',
        ],
        correctIndex: 1,
        explanation:
            '현재완료의 “현재”는 행동이 지금 일어난다는 뜻이 아니라, 현재를 기준점으로 과거를 바라본다는 뜻입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 단순과거와 현재완료를 고릅니다',
    paragraphs: ['다음 상황에서 가장 자연스러운 문장을 골라 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11b-b1',
        prompt: '“나는 어제 그 영화를 봤다.”에 가장 자연스러운 문장은?',
        sentence: '어제라는 끝난 과거 시점을 말합니다.',
        options: [
          'I saw the movie yesterday.',
          'I have seen the movie yesterday.',
          'I see the movie yesterday.',
          'I have seeing the movie yesterday.',
        ],
        correctIndex: 0,
        explanation: 'yesterday는 끝난 과거 시점을 지정하므로 단순과거가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-b2',
        prompt: '“나는 그 영화를 본 적이 있다.”에 가장 자연스러운 문장은?',
        sentence: '정확한 시점보다 지금까지의 경험을 말합니다.',
        options: [
          'I saw the movie last night.',
          'I have seen the movie.',
          'I am seeing the movie.',
          'I will see the movie.',
        ],
        correctIndex: 1,
        explanation: '정확한 시점보다 지금까지의 경험을 말합니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-b3',
        prompt: '“Tom은 2020년에 서울로 이사했다.”에 가장 자연스러운 문장은?',
        sentence: 'in 2020이라는 끝난 과거 시점을 말합니다.',
        options: [
          'Tom has moved to Seoul in 2020.',
          'Tom moved to Seoul in 2020.',
          'Tom moves to Seoul in 2020.',
          'Tom has moving to Seoul in 2020.',
        ],
        correctIndex: 1,
        explanation: 'in 2020은 끝난 과거 시점을 지정하므로 단순과거를 씁니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-b4',
        prompt: '“나는 이곳에서 3년 동안 살아왔다.”에 가장 자연스러운 문장은?',
        sentence: '과거부터 지금까지 이어진 기간을 말합니다.',
        options: [
          'I lived here three years ago.',
          'I have lived here for three years.',
          'I am living here yesterday.',
          'I have live here for three years.',
        ],
        correctIndex: 1,
        explanation: '과거에 시작되어 지금까지 이어지는 기간을 말합니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-b5',
        prompt: '다음 중 지금까지의 경험을 말하는 문장은?',
        sentence: '경험의 이미지를 고르세요.',
        options: [
          'I went to Japan in 2024.',
          'I have been to Japan twice.',
          'I am going to Japan now.',
          'I will go to Japan next year.',
        ],
        correctIndex: 1,
        explanation: 'twice는 지금까지의 경험 횟수를 나타내며, 특정한 끝난 과거 시점을 지정하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-b6',
        prompt: '다음 중 끝난 과거 시간을 말하므로 단순과거가 가장 자연스러운 문장은?',
        sentence: '끝난 과거 구간에 놓인 문장을 고르세요.',
        options: [
          'I have met him before.',
          'I met him yesterday.',
          'I have known him for years.',
          'I have just met him.',
        ],
        correctIndex: 1,
        explanation:
            'yesterday가 사건을 끝난 과거 구간에 놓습니다. 다른 선택지는 지금까지의 경험·계속·방금 완료된 일과 연결됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 지금과의 연결을 확인합니다',
    paragraphs: ['단순과거와 현재완료의 연결 이미지, for/since를 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11b-c1',
        prompt: '두 문장의 가장 중요한 차이는?',
        sentence:
            'I lost my key yesterday. / I have lost my key.\n나는 어제 열쇠를 잃어버렸다. / 나는 열쇠를 잃어버렸다.',
        options: [
          '첫째만 과거를 말하고 둘째는 현재이다',
          '첫째는 끝난 과거, 둘째는 지금과 연결된 과거',
          '첫째는 현재이고 둘째는 미래이다',
          '두 문장의 시간 이미지는 같다',
        ],
        correctIndex: 1,
        explanation:
            '첫 문장은 yesterday라는 과거 시점의 사건에 초점을 두고, 둘째는 과거의 사건을 현재 상황과 연결해 봅니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-c2',
        prompt: 'for와 since의 설명으로 가장 알맞은 것은?',
        sentence: 'for / since를 고를 때',
        options: [
          'for는 시작점, since는 기간',
          'for는 기간, since는 시작점',
          '둘 다 과거의 정확한 종료 시점',
          '둘 다 미래 시간을 나타낸다',
        ],
        correctIndex: 1,
        explanation: 'for는 얼마나 오래 이어졌는지 기간을, since는 언제부터 이어졌는지 시작점을 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-c3',
        prompt: '다음 중 현재완료가 가장 자연스럽게 필요한 상황은?',
        sentence: '상황을 보고 고르세요.',
        options: [
          '작년 3월에 있었던 사건의 날짜를 말함',
          '어제 있었던 일을 시간 순서대로 이야기함',
          '지금까지 해 본 경험을 말함',
          '내일 할 일을 약속함',
        ],
        correctIndex: 2,
        explanation:
            '지금까지 해 본 경험은 과거의 한 시점보다 현재까지의 시간 범위를 보는 대표적인 현재완료 이미지입니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-c4',
        prompt: '“I have lived here since 2021.”에서 since 2021이 알려 주는 것은?',
        sentence: 'I have lived here since 2021.',
        options: [
          '2021년에 끝났다는 것',
          '2021년부터 지금까지 이어지는 시작점',
          '앞으로 2021년 동안 계속된다는 것',
          '정확히 2021년 동안 살았다는 것',
        ],
        correctIndex: 1,
        explanation: 'since 2021은 2021년을 시작점으로 하여 지금까지 이어지는 시간을 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'b11b-c5',
        prompt: '다음 중 설명이 가장 알맞은 것은?',
        sentence: '현재완료의 이미지',
        options: [
          '현재완료는 언제나 계속되는 행동 하나만 나타낼 수 있는 시제다',
          '현재완료는 과거와 지금이 연결되는 여러 이미지를 나타낼 수 있다',
          '현재완료는 yesterday라는 말과 반드시 함께 써야만 하는 시제다',
          '현재완료는 과거의 정확한 한 시점만을 강조해서 말하는 시제다',
        ],
        correctIndex: 1,
        explanation: '경험·완료·결과·계속은 서로 다른 암기 규칙이 아니라 과거와 지금이 연결되는 대표적인 이미지들입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄 정리',
    paragraphs: [
      '현재완료 = 과거의 한 점만 말하는 것이 아니라, 과거에서 지금까지의 시간을 연결해서 보는 표현.',
      '판단 질문  “그때 무슨 일이 있었나?”를 말하는가, 아니면 “지금까지 어떻게 이어져 왔나?”를 말하는가?',
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b11bPractice = <GrammarMcProblem>[];

// ── B-11C 과거완료 ───────────────────────────────────────
// 원고: docs/english_grammar/개념정리_수정본/22_시제_과거완료_내용정리_최종본.docx
// 맵 번호 21 (unitIndex 21) · IDs: E-GR-B-11C-T / E-GR-B-11C-P
// Word 파일명·표기 「22 시제 · 과거완료」; 앱 맵은 21 (20은 현재완료)

const b11cGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '과거완료',
    definition:
        '과거의 한 시점을 기준으로 보았을 때, 그보다 먼저 있었던 일을 연결해서 바라보는 표현(had + p.p.)입니다. 예: Mina had left before I arrived. → 내가 도착하기 전에 미나는 떠났었다.',
  ),
  GrammarGlossaryEntry(
    term: 'had + p.p.',
    definition:
        '과거완료의 기본 형태. 주어와 관계없이 had를 쓰고, 뒤의 과거분사가 기준점보다 앞선 일을 나타냅니다. 예: They had eaten dinner when I called. → 내가 전화했을 때 그들은 저녁을 먹은 뒤였다.',
  ),
  GrammarGlossaryEntry(
    term: '과거 기준점',
    definition:
        '과거완료가 바라보는 과거의 한 시점. 같은 문장에 나타날 수도 있고 앞 문맥에서 제시될 수도 있습니다. 예: When I arrived, the movie had started. → 내가 도착했을 때가 과거 기준점이다.',
  ),
  GrammarGlossaryEntry(
    term: '단순과거',
    definition:
        '지나간 사건·상태를 말하는 표현. 별도의 과거 기준점이 없으면 먼저 단순과거를 생각합니다. 예: I visited Busan last summer. → 나는 지난여름 부산을 방문했다.',
  ),
  GrammarGlossaryEntry(
    term: 'before / after / already / by the time',
    definition:
        '시간 순서를 읽는 힌트. 과거완료를 자동으로 결정하는 정답 규칙은 아니다. 예: By the time I arrived, the class had started. → 내가 도착했을 때 수업은 이미 시작한 뒤였다.',
  ),
];

const b11cTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 현재완료의 기준점을 과거로 옮겨 봅니다',
    paragraphs: [
      '현재완료에서는 “지금”을 기준으로 과거에서 현재까지의 연결을 보았습니다. 과거완료도 기본 생각은 같습니다. 다만 바라보는 기준점이 지금이 아니라 과거의 한 시점으로 이동합니다.',
      '현재완료 : 과거 ─────────▶ 지금\n'
          '→ 지금을 기준으로 그 이전을 봅니다.',
      '과거완료 : 더 이전 ─────▶ 과거 기준점 ─────▶ 지금\n'
          '→ 과거의 한 시점을 기준으로 그보다 앞선 일을 봅니다.',
      '<<I have finished my homework.>>  →  나는 숙제를 다 했다.\n'
          '→ 지금을 기준으로 보니 숙제가 끝나 있습니다.',
      '<<I had finished my homework before Mom came home.>>  →  엄마가 집에 오기 전에 나는 숙제를 다 끝낸 상태였다.\n'
          '→ 엄마가 집에 온 과거 시점을 기준으로 보니 숙제는 그보다 먼저 끝나 있었습니다.',
      '한 줄 정리  현재완료는 “지금까지”, 과거완료는 “그 과거 시점까지”를 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 별도의 과거 기준점이 없다면 단순과거를 먼저 생각합니다',
    paragraphs: [
      '과거완료는 과거 문장이라고 해서 무조건 쓰는 형태가 아닙니다. 문장이나 앞뒤 문맥에 기준이 되는 과거 시점이 따로 없다면, 지나간 사건은 먼저 단순과거로 말하는 것이 자연스럽습니다.',
      '<<I arrived at the station at nine.>>  →  나는 아홉 시에 역에 도착했다.\n'
          '→ 지나간 사건 하나를 말하므로 단순과거입니다.',
      '<<The train left at eight fifty.>>  →  기차는 8시 50분에 떠났다.\n'
          '→ 이것도 혼자 놓고 보면 단순과거면 충분합니다.',
      '과거완료가 필요한 이유는 “과거이기 때문”이 아니라, 과거의 기준점을 잡고 그보다 앞선 일을 따로 연결해서 보여 주고 싶기 때문입니다. 그 기준점은 같은 문장에 나타날 수도 있고, 앞 문맥에서 이미 제시될 수도 있습니다.',
      '한 줄 정리  별도의 과거 기준점이 보이지 않으면 먼저 단순과거를 생각합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 과거의 기준점과 더 이른 일이 있으면 시간 순서를 봅니다',
    paragraphs: [
      '이제 과거의 기준점과 그보다 먼저 있었던 일을 한 문장 안에 놓아 봅니다.',
      '<<When I arrived at the station, the train had already left.>>  →  내가 역에 도착했을 때 기차는 이미 떠난 뒤였다.',
      '시간 순서는 다음과 같습니다.\n'
          '① 기차가 떠남 → ② 내가 역에 도착함 → ③ 지금',
      '내가 역에 도착한 일이 과거의 기준점이고, 기차가 떠난 일은 그보다 먼저입니다. 영어는 이 “더 먼저 있었던 과거”를 had left로 한 단계 더 뒤에 놓을 수 있습니다.',
      'had left → arrived → 지금',
      '한 줄 정리  과거 기준점이 보이면 “그보다 먼저 있었던 일이 있는가?”를 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 과거완료의 모양 — had + 과거분사(p.p.)',
    paragraphs: [
      '과거완료의 기본 형태는 had + 과거분사(p.p.)입니다.',
      '<<I had finished.>>  →  나는 끝낸 상태였다.',
      '<<She had left.>>  →  그녀는 이미 떠난 상태였다.',
      '<<They had eaten dinner.>>  →  그들은 저녁을 먹은 뒤였다.',
      '현재완료에서는 주어에 따라 have / has를 골랐지만, 과거완료에서는 주어가 누구든 had를 그대로 사용합니다.',
      '<<I had seen it.>> / <<She had seen it.>> / <<They had seen it.>>  →  나는 / 그녀는 / 그들은 그것을 이미 본 상태였다.',
      '대표 형태\n'
          'finish → had finished\n'
          'leave → had left\n'
          'eat → had eaten\n'
          'see → had seen\n'
          'go → had gone\n'
          'write → had written',
      '한 줄 정리  과거완료의 형태는 주어와 관계없이 had + p.p.입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 단순과거와 과거완료의 차이 — 같은 과거라도 이미지가 다릅니다',
    paragraphs: [
      '두 문장을 비교해 봅니다.',
      '<<When I arrived, Tom left.>>  →  내가 도착했을 때 Tom이 떠났다.\n'
          '→ 내가 도착한 때와 이어져 Tom이 떠난 일을 말합니다. “내가 도착했을 때/도착하자 Tom이 떠났다”에 가까운 이미지입니다.',
      '<<When I arrived, Tom had left.>>  →  내가 도착했을 때 Tom은 이미 떠난 뒤였다.\n'
          '→ 내가 도착하기 전에 Tom이 먼저 떠났다는 시간 순서를 분명히 보여 줍니다.',
      '과거완료의 핵심은 “더 오래된 과거”라는 날짜 자체가 아닙니다. 과거의 한 기준점을 잡고, 그 기준점보다 앞선 일을 바라본다는 데 있습니다.',
      '한 줄 정리  단순과거는 과거 사건을 말하고, 과거완료는 과거 기준점보다 앞선 일을 따로 보여 줍니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 한국어에서는 과거완료가 어떻게 보일까요?',
    paragraphs: [
      '한국어에는 영어의 had + p.p.와 정확히 일대일로 대응하는 하나의 형태가 없습니다. 한국어에서는 시간 순서와 문맥으로 “이미 ~했다”, “~한 뒤였다”, “~해 둔 상태였다”처럼 자연스럽게 표현하는 경우가 많습니다.',
      '<<When I got home, my family had already eaten dinner.>>  →  내가 집에 왔을 때 가족은 이미 저녁을 먹은 뒤였다.',
      '<<By the time we arrived, the movie had started.>>  →  우리가 도착했을 무렵 영화는 이미 시작한 뒤였다.',
      '한국어 해석에서 “이미”라는 말이 없더라도 영어 문장이 과거 기준점보다 앞선 일을 분명히 보여 주면 과거완료를 사용할 수 있습니다.',
      '한 줄 정리  한국어 뜻 하나를 외우기보다 “과거 기준점보다 먼저”라는 시간 이미지를 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. already · by the time — 먼저 끝난 일을 알아보게 하는 힌트',
    paragraphs: [
      '과거완료는 이미 일어난 일을 과거 기준점에서 바라볼 때 자주 쓰이므로 already, by the time 같은 표현과 잘 어울립니다.',
      '<<When I called her, she had already left.>>  →  내가 그녀에게 전화했을 때 그녀는 이미 떠난 뒤였다.',
      '<<By the time the teacher came in, the students had finished the test.>>  →  선생님이 들어왔을 무렵 학생들은 시험을 이미 끝낸 뒤였다.',
      '하지만 already나 by the time이 있다고 해서 형태를 자동으로 결정하지 않습니다. 먼저 문장의 시간 순서를 확인합니다.',
      '한 줄 정리  시간 표현은 “먼저 있었던 일”을 찾게 해 주는 힌트이고, 최종 판단은 시간 순서로 합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. before / after가 있으면 무조건 과거완료일까요?',
    paragraphs: [
      '아닙니다. before와 after 자체가 어느 일이 먼저인지 분명하게 알려 주는 경우에는 두 사건을 모두 단순과거로 말해도 자연스럽습니다.',
      '<<After I finished dinner, I went for a walk.>>  →  나는 저녁을 다 먹은 뒤 산책하러 나갔다.\n'
          '→ after가 순서를 이미 분명하게 보여 줍니다.',
      '<<After I had finished dinner, I went for a walk.>>  →  나는 저녁을 다 먹은 뒤 산책하러 나갔다.\n'
          '→ had finished를 사용해 먼저 끝난 일을 더 분명하게 바라볼 수도 있습니다.',
      '<<Before she went to bed, she checked the door.>>  →  그녀는 잠자리에 들기 전에 문을 확인했다.\n'
          '→ before가 시간 순서를 충분히 보여 줍니다.',
      '따라서 “먼저 일어난 일에는 무조건 had + p.p.”라는 규칙으로 외우지 않습니다. 문맥에서 순서가 이미 분명한지, 과거 기준점보다 앞선 일을 따로 강조할 필요가 있는지 봅니다.',
      '한 줄 정리  before / after는 순서를 알려 주는 강한 힌트지만 과거완료를 강제하지는 않습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 앞선 일이 뒤의 과거 상태의 이유가 되기도 합니다',
    paragraphs: [
      '과거완료는 두 사건을 시간 순서대로 나열할 때뿐 아니라, 과거의 상태나 결과가 왜 생겼는지 앞선 일을 설명할 때도 자연스럽게 사용됩니다.',
      '<<Tom was tired because he had slept only three hours.>>  →  Tom은 세 시간밖에 자지 못했기 때문에 피곤했다.\n'
          '→ 세 시간만 잔 일이 먼저, 피곤했던 상태가 그 뒤입니다.',
      '<<She was nervous because she had never flown before.>>  →  그녀는 이전에 비행기를 타 본 적이 없어서 긴장했다.\n'
          '→ 비행 경험이 없었던 시간이 먼저 있고, 그 결과 과거의 어느 순간 긴장했습니다.',
      '이것을 별도의 용법으로 외우기보다 “과거 상태보다 먼저 있었던 일이 무엇인가?”를 찾으면 됩니다.',
      '한 줄 정리  과거의 결과·상태보다 먼저 있었던 원인을 보여 줄 때도 같은 시간 순서를 사용합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '10. 과거완료를 고르는 순서',
    paragraphs: [
      '1. 문장이나 앞뒤 문맥에 기준이 되는 과거 시점이 있는지 봅니다.',
      '2. 그 과거 시점이 무엇을 기준으로 삼는지 확인합니다.',
      '3. 그 기준점보다 먼저 있었던 일이 있는지 확인합니다.',
      '4. before / after처럼 순서를 이미 분명하게 보여 주는 표현이 있는지도 봅니다.',
      '5. 먼저 있었던 일을 과거 기준점에서 따로 보여 줄 필요가 있으면 had + p.p.를 검토합니다.',
      '6. 완성한 문장을 읽고 실제 시간 순서와 의미가 맞는지 확인합니다.',
      '판단 순서  과거 기준점 찾기 → 먼저 있었던 일 찾기 → 순서가 이미 분명한지 확인 → had + p.p. 검토 → 의미 확인',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 어느 일이 먼저인지 시간 순서를 읽습니다',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11c-a1',
        prompt: '시간 순서로 가장 알맞은 것은?',
        sentence:
            'When I arrived home, my brother had already eaten dinner. / 내가 집에 도착했을 때 남동생은 이미 저녁을 먹은 뒤였다.',
        options: [
          '내가 도착함 → 남동생이 먹음',
          '남동생이 먹음 → 내가 도착함',
          '두 일이 지금 일어남',
          '순서를 알 수 없음',
        ],
        correctIndex: 1,
        explanation: '남동생이 저녁을 먹은 일이 먼저이고, 내가 집에 도착한 일이 과거의 기준점입니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-a2',
        prompt: '과거완료가 표현하는 이미지로 가장 알맞은 것은?',
        sentence:
            'When she entered the classroom, the class had started. / 그녀가 교실에 들어갔을 때 수업은 이미 시작한 뒤였다.',
        options: [
          '그녀가 교실에 들어온 뒤에야 수업이 시작됨',
          '그녀가 들어왔을 때 이미 수업이 시작된 상태',
          '지금 이 순간에 수업이 막 시작되는 중이다',
          '앞으로 수업이 시작될 예정으로 바라보는 상태',
        ],
        correctIndex: 1,
        explanation: '교실에 들어온 시점에서 보니 수업은 이미 시작된 상태였습니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-a3',
        prompt: '과거의 기준점은 무엇인가?',
        sentence:
            'By the time we arrived, the movie had started. / 우리가 도착했을 무렵 영화는 이미 시작한 뒤였다.',
        options: ['영화가 시작한 일', '우리가 도착한 일', '지금', '내일'],
        correctIndex: 1,
        explanation: '“우리가 도착한 때”가 과거의 기준점이고, 영화 시작은 그보다 앞섭니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-a4',
        prompt: '먼저 있었던 일은?',
        sentence:
            'Tom was tired because he had slept only three hours. / Tom은 세 시간밖에 자지 못했기 때문에 피곤했다.',
        options: ['Tom이 피곤함', 'Tom이 세 시간만 잠', '둘이 동시에 일어남', '알 수 없음'],
        correctIndex: 1,
        explanation: '세 시간만 잔 일이 먼저 있었고, 그 결과 과거의 어느 시점에 Tom이 피곤했습니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-a5',
        prompt: '문장에서 had finished가 나타내는 것은?',
        sentence:
            'I had finished the work before the meeting started. / 회의가 시작되기 전에 나는 일을 끝낸 상태였다.',
        options: ['회의 시작보다 먼저 끝난 일', '회의가 끝난 뒤의 일', '지금 진행 중인 일', '미래에 할 일'],
        correctIndex: 0,
        explanation: 'had finished는 회의가 시작된 과거 시점보다 먼저 일이 끝났음을 보여 줍니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 단순과거와 과거완료를 가릅니다',
    paragraphs: ['다음 상황에서 가장 자연스러운 문장을 골라 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11c-b1',
        prompt: '친구 집에 도착했지만 Tom은 이미 밖으로 나간 뒤였습니다. 가장 자연스러운 문장은?',
        sentence: '도착 시점보다 Tom이 먼저 나간 상황입니다.',
        options: [
          'When I arrived, Tom left.',
          'When I arrived, Tom had left.',
          'When I arrived, Tom leaves.',
          'When I arrived, Tom will leave.',
        ],
        correctIndex: 1,
        explanation:
            'When I arrived, Tom had left. 도착한 시점보다 Tom이 떠난 일이 먼저입니다. When I arrived, Tom left.는 도착 시점과 이어져 떠나는 다른 이미지를 만들 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-b2',
        prompt: '내가 전화를 걸었을 때 그녀는 이미 잠든 뒤였습니다. 가장 자연스러운 문장은?',
        sentence: '전화 시점보다 잠든 일이 먼저입니다.',
        options: [
          'When I called, she fell asleep.',
          'When I called, she had fallen asleep.',
          'When I call, she had slept.',
          'When I called, she will sleep.',
        ],
        correctIndex: 1,
        explanation:
            'When I called, she had fallen asleep. 전화를 건 시점보다 잠든 일이 먼저입니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-b3',
        prompt: '어제 나는 아홉 시에 역에 도착했습니다. 사건 하나만 말하고 있습니다. 가장 자연스러운 문장은?',
        sentence: '과거 사건 하나를 명확한 과거 시점과 함께 말합니다.',
        options: [
          'I had arrived at the station at nine yesterday.',
          'I arrived at the station at nine yesterday.',
          'I have arrived at the station yesterday.',
          'I arrive at the station yesterday.',
        ],
        correctIndex: 1,
        explanation:
            'I arrived at the station at nine yesterday. 과거 사건 하나를 명확한 과거 시점과 함께 말하므로 단순과거가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-b4',
        prompt: 'When I arrived, Tom left.가 가장 자연스럽게 전달하는 의미는?',
        sentence: 'When I arrived, Tom left.',
        options: [
          '내가 도착하기 전에 Tom은 이미 떠나 있었다.',
          '내가 도착한 때와 이어져 Tom이 떠났다.',
          'Tom은 앞으로 떠날 것이다.',
          'Tom이 지금 떠나는 중이다.',
        ],
        correctIndex: 1,
        explanation:
            '내가 도착한 때와 이어져 Tom이 떠난 일을 말합니다. 이미 도착 전에 떠난 상태를 나타내려면 had left가 필요합니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-b5',
        prompt: 'When I arrived, Tom had left.가 가장 자연스럽게 전달하는 의미는?',
        sentence: 'When I arrived, Tom had left.',
        options: [
          '내가 도착하고 난 뒤에 Tom이 그때 떠났다는 뜻이다.',
          '내가 도착했을 때 Tom은 이미 떠난 뒤였다.',
          'Tom이 지금 이 순간에 막 떠나는 중이라는 뜻이다.',
          '두 일 중 어느 쪽이 먼저였는지 알 수 없다는 뜻이다.',
        ],
        correctIndex: 1,
        explanation: 'had left는 내가 도착한 과거 시점보다 Tom이 먼저 떠났음을 보여 줍니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 시간 표현까지 함께 판단합니다',
    paragraphs: ['before / after / already와 시간 순서를 함께 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11c-c1',
        prompt: '다음 두 문장에 대한 설명으로 가장 알맞은 것은?',
        sentence:
            'A. After I finished dinner, I went for a walk.\nB. After I had finished dinner, I went for a walk.',
        options: ['A만 자연스럽다.', 'B만 자연스럽다.', '둘 다 자연스러울 수 있다.', '둘 다 틀리다.'],
        correctIndex: 2,
        explanation:
            'after가 시간 순서를 이미 분명히 보여 주므로 단순과거도 자연스럽고, had finished로 먼저 끝난 일을 더 분명하게 나타낼 수도 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-c2',
        prompt: '1번에서 두 문장이 모두 가능할 수 있는 이유는?',
        sentence: 'After + finished / had finished',
        options: [
          'after가 이미 시간 순서를 분명하게 보여 줄 수 있기 때문',
          'finish라는 동사는 과거완료 형태를 결코 만들 수 없기 때문',
          'went라는 형태가 어떤 문장에서나 과거완료이기 때문',
          'after라는 말 자체가 오직 미래 시점만 가리키기 때문',
        ],
        correctIndex: 0,
        explanation: 'after 자체가 “먼저 끝난 일 → 그 뒤의 일”이라는 순서를 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-c3',
        prompt: '다음 중 “내가 도착했을 때 기차는 이미 떠난 뒤였다.”에 가장 알맞은 문장은?',
        sentence: '도착하기 전에 기차가 떠난 시간 순서입니다.',
        options: [
          'When I arrived, the train had left.',
          'When I had arrived, the train left tomorrow.',
          'When I arrive, the train had left.',
          'When I arrived, the train will leave.',
        ],
        correctIndex: 0,
        explanation:
            'When I arrived, the train had left. 도착하기 전에 기차가 떠난 시간 순서를 정확하게 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-c4',
        prompt: '다음 문장에서 already의 역할에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'When I called her, she had already left.',
        options: [
          'already만 있으면 과거완료로 무조건 정해지는 규칙',
          '기준 시점보다 먼저 일이 끝났음을 알아보게 하는 힌트',
          'already가 앞으로 올 미래 시점을 가리켜 주는 말',
          'already가 현재진행형을 만들어 주는 문법 표지',
        ],
        correctIndex: 1,
        explanation:
            'already는 기준점보다 앞서 일이 끝났음을 알아보게 하는 힌트입니다. 형태를 자동으로 결정하는 규칙은 아닙니다.',
      ),
      GrammarMcProblem(
        id: 'b11c-c5',
        prompt: '“먼저 일어난 일에는 언제나 had + p.p.를 쓴다.”라는 설명이 적절하지 않은 가장 큰 이유는?',
        sentence: 'before / after와 과거완료',
        options: [
          '과거완료라는 시제 자체가 영어에 존재하지 않기 때문',
          '순서를 보여 주는 말 옆에서는 단순과거도 되기 때문',
          'had는 현재 장면에서만 쓰는 조동사이기 때문',
          'p.p.는 미래 문장 안에서만 쓸 수 있기 때문',
        ],
        correctIndex: 1,
        explanation:
            '시간 순서가 before / after 등으로 충분히 분명하면 두 사건을 단순과거로 표현하는 것도 자연스러울 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄 정리',
    paragraphs: [
      '과거완료 = 과거의 한 시점을 기준으로 보았을 때, 그보다 먼저 있었던 일을 연결해서 바라보는 표현.',
      '판단 질문  “기준이 되는 과거 시점은 어디인가?” → “그 시점보다 먼저 있었던 일이 있는가?”',
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b11cPractice = <GrammarMcProblem>[];

// ── B-11D 미래완료 ───────────────────────────────────────
// 원고: docs/english_grammar/개념정리_수정본/23_시제_미래완료_내용정리_개정본.docx
// 맵 번호 22 (unitIndex 22) · IDs: E-GR-B-11D-T / E-GR-B-11D-P
// Word 파일명·표기 「23 시제 · 미래완료」; 앱 맵은 22 (21은 과거완료)

const b11dGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '미래완료',
    definition:
        '미래의 한 시점을 기준으로, 그때까지 어떤 일이 이루어져 있을지를 바라보는 표현(will have + p.p.)입니다. 예: I will have finished the work by Friday. → 나는 금요일까지 그 일을 끝내 놓을 것이다.',
  ),
  GrammarGlossaryEntry(
    term: 'will have + p.p.',
    definition:
        '미래완료의 기본 형태. 주어와 관계없이 will have를 쓰고, 뒤의 과거분사가 미래 기준점까지 이루어져 있을 일을 나타냅니다. 예: She will have arrived by noon. → 그녀는 정오까지 도착해 있을 것이다.',
  ),
  GrammarGlossaryEntry(
    term: '미래 기준점',
    definition:
        '미래완료가 바라보는 미래의 한 시점. by / by the time / before 등으로 나타날 수 있습니다. 예: By next month, I will have moved to a new house. → 다음 달이면 나는 새집으로 이사해 있을 것이다.',
  ),
  GrammarGlossaryEntry(
    term: '단순미래',
    definition:
        '미래에 일어날 행동이나 상태를 말하는 표현. “그때 무엇을 할까?”에 가깝습니다. 예: I will finish the work tomorrow. → 나는 내일 그 일을 끝낼 것이다.',
  ),
  GrammarGlossaryEntry(
    term: 'by / by the time / before',
    definition:
        '미래의 기한·기준점을 찾는 힌트. 미래완료를 자동으로 결정하는 정답 규칙은 아니다. 예: By the time you arrive, we will have eaten dinner. → 네가 도착할 때쯤 우리는 저녁을 먹어 놓았을 것이다.',
  ),
];

const b11dTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 완료의 기준점을 미래로 옮겨 봅니다',
    paragraphs: [
      '완료에서 가장 중요한 것은 “어느 시점을 기준으로 그 이전의 시간을 바라보는가?”였습니다. 현재완료와 과거완료에서 배운 기준점을 이번에는 미래로 옮겨 봅니다.',
      '현재완료 : 과거 ─────────▶ 지금\n'
          '→ 지금까지를 봅니다.',
      '과거완료 : 더 이전 ─────▶ 과거 기준점 ─────▶ 지금\n'
          '→ 그 과거 시점까지를 봅니다.',
      '미래완료 : 지금 ─────────▶ 미래 기준점\n'
          '→ 그 미래 시점까지를 봅니다.',
      '<<I have finished my homework.>>  →  나는 숙제를 다 했다.\n'
          '→ 지금을 기준으로 보니 숙제가 끝나 있습니다.',
      '<<I had finished my homework before Mom came home.>>  →  엄마가 집에 오기 전에 나는 숙제를 다 끝낸 상태였다.\n'
          '→ 엄마가 집에 온 과거 시점을 기준으로 보니 그보다 먼저 끝나 있었습니다.',
      '<<I will have finished my homework by ten.>>  →  나는 열 시까지는 숙제를 다 끝내 놓았을 것이다.\n'
          '→ 열 시라는 미래 시점을 기준으로 보면 그때까지 숙제가 끝나 있을 것으로 봅니다.',
      '한 줄 정리  현재완료는 “지금까지”, 과거완료는 “그 과거 시점까지”, 미래완료는 “그 미래 시점까지”를 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 단순미래는 “할 일”, 미래완료는 “그때까지 이루어진 상태”를 봅니다',
    paragraphs: [
      '둘 다 미래의 이야기지만 질문이 다릅니다. 단순미래는 미래에 일어날 행동이나 상태를 말하고, 미래완료는 미래의 기준점에서 그때까지 무엇이 이루어져 있을지를 바라봅니다.',
      '<<I will finish my homework tonight.>>  →  나는 오늘 밤 숙제를 끝낼 것이다.\n'
          '→ 오늘 밤 일어날 미래 행동을 말합니다.',
      '<<I will have finished my homework by ten.>>  →  나는 열 시까지는 숙제를 다 끝내 놓았을 것이다.\n'
          '→ 열 시가 되었을 때 이미 숙제가 끝나 있을 것으로 바라봅니다.',
      '판단할 때는 “미래인가?”에서 멈추지 않습니다. “그때 무엇을 할까?”를 말하는지, “그때가 되었을 때 무엇이 이미 이루어져 있을까?”를 말하는지 확인합니다.',
      '한 줄 정리  단순미래는 미래의 일을 말하고, 미래완료는 미래의 기준점에서 “그때까지”를 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 미래완료의 핵심 이미지 — 미래의 기준점 + 그때까지',
    paragraphs: [
      '<<By next Friday, we will have finished the project.>>  →  다음 주 금요일까지 우리는 그 프로젝트를 끝내 놓았을 것이다.',
      '시간 이미지는 다음과 같습니다.\n'
          '지금 ───── 프로젝트 진행 ─────▶ 다음 주 금요일(미래 기준점)',
      '다음 주 금요일이라는 미래의 기준점에서 바라보면, 프로젝트 완료가 그때까지 이루어져 있을 것으로 예상합니다.',
      '<<She will have arrived by ten.>>  →  그녀는 열 시까지는 도착해 있을 것이다.\n'
          '→ 열 시라는 기준점에서 보니 도착이 이미 이루어진 상태를 예상합니다.',
      '한 줄 정리  미래완료의 핵심 질문은 “그 미래 시점까지 무엇이 이루어져 있을까?”입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 미래완료의 모양 — will have + 과거분사(p.p.)',
    paragraphs: [
      '미래완료의 기본 형태는 will have + 과거분사(p.p.)입니다.',
      '<<I will have finished the work.>>  →  나는 그 일을 끝내 놓았을 것이다.',
      '<<She will have left.>>  →  그녀는 이미 떠난 상태일 것이다.',
      '<<They will have arrived.>>  →  그들은 도착해 있을 것이다.',
      '주어가 누구든 will have는 그대로 사용합니다.\n'
          '<<I will have seen it.>> / <<She will have seen it.>> / <<They will have seen it.>>',
      '대표 형태\n'
          'finish → will have finished\n'
          'leave → will have left\n'
          'eat → will have eaten\n'
          'see → will have seen\n'
          'go → will have gone\n'
          'write → will have written',
      '한 줄 정리  미래완료의 형태는 주어와 관계없이 will have + p.p.입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 미래완료는 “끝남”만 나타내는 형태가 아닙니다',
    paragraphs: [
      '완료라는 이름 때문에 “어떤 일이 끝났다”만 떠올리기 쉽지만, 핵심은 미래의 기준점까지의 시간을 함께 본다는 데 있습니다. 그 시간 안에서 여러 이미지가 나타날 수 있습니다.',
      '① 미래 기준점까지 끝나 있을 일\n'
          '<<By noon, I will have finished the report.>>  →  정오까지 나는 보고서를 끝내 놓았을 것이다.\n'
          '→ 정오라는 기준점까지 일이 완료되어 있을 것으로 봅니다.',
      '② 미래 기준점까지 쌓여 있을 경험\n'
          '<<By next year, she will have visited ten countries.>>  →  내년이 되면 그녀는 열 개 나라를 방문한 경험이 쌓여 있을 것이다.\n'
          '→ 내년이라는 기준점까지 방문 경험이 누적되어 있을 것으로 봅니다.',
      '③ 미래 기준점까지 이어져 있을 기간\n'
          '<<By next month, I will have lived here for ten years.>>  →  다음 달이 되면 나는 이곳에서 산 지 10년이 된다.\n'
          '→ 살기 시작한 때부터 다음 달이라는 미래 기준점까지의 기간을 함께 봅니다.',
      '이 세 가지를 각각 다른 공식으로 외우기보다 “미래의 기준점까지 무엇이 끝나고, 쌓이고, 이어져 있을까?”라는 하나의 질문으로 연결합니다.',
      '한 줄 정리  미래완료는 미래의 기준점까지 이루어진 결과·경험·기간을 함께 바라볼 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 한국어에서는 미래완료가 어떻게 보일까요?',
    paragraphs: [
      '한국어에는 영어의 will have + p.p.와 정확히 일대일로 대응하는 하나의 형태가 없습니다. 상황에 따라 “~해 두었을 것이다”, “~했을 것이다”, “~하게 될 것이다”, “~째가 된다”처럼 자연스럽게 옮길 수 있습니다.',
      '<<By six, I will have finished the work.>>  →  여섯 시까지는 일을 끝내 놓았을 것이다.',
      '<<By next year, I will have lived here for five years.>>  →  내년이면 이곳에서 산 지 5년이 된다.',
      '<<By then, she will have visited Paris twice.>>  →  그때가 되면 그녀는 파리를 두 번 방문한 경험이 있게 될 것이다.',
      '한국어 해석의 모양이 서로 달라도 영어 문장이 공통으로 보는 것은 “미래의 기준점까지”입니다.',
      '한 줄 정리  한국어 뜻 하나를 외우기보다 미래 기준점까지의 시간 이미지를 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. by — 미래의 기한·기준점을 보여 주는 강한 힌트',
    paragraphs: [
      'by는 “늦어도 ~까지”라는 기한을 나타내며 미래의 기준점을 만들 때 자주 사용됩니다. 그래서 미래완료와 자주 만나지만, by가 있다고 미래완료가 자동으로 결정되는 것은 아닙니다.',
      '<<I will finish the work by ten.>>  →  나는 열 시까지 일을 끝낼 것이다.\n'
          '→ 열 시까지 일을 끝내겠다는 미래의 계획·예상을 말할 수 있습니다.',
      '<<By ten, I will have finished the work.>>  →  열 시가 되었을 때는 일을 이미 끝내 놓았을 것이다.\n'
          '→ 열 시라는 미래 기준점에서 이미 완료된 상태를 바라보는 이미지가 더 분명합니다.',
      '두 문장 모두 자연스러울 수 있습니다. 따라서 “by = 미래완료”로 외우지 않고, 미래 기준점에서 이미 이루어진 상태를 바라보는지를 확인합니다.',
      '한 줄 정리  by는 미래완료의 정답표가 아니라 미래의 기한·기준점을 찾게 해 주는 힌트입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. by the time — “그때가 되었을 때까지”를 읽습니다',
    paragraphs: [
      '<<By the time you arrive, I will have finished dinner.>>  →  네가 도착할 때쯤이면 나는 저녁을 다 먹었을 것이다.',
      '시간 순서는 다음과 같습니다.\n'
          '① 내가 저녁을 다 먹음 → ② 네가 도착함(미래 기준점)',
      'by the time은 기준이 되는 시점을 분명하게 보여 주지만, 표현만 보고 자동으로 미래완료를 고르지 않습니다. 어떤 일이 미래 기준점보다 먼저 이루어져 있을지를 읽습니다.',
      '또 하나의 연결 : by the time 뒤의 you arrive는 미래의 일이지만, 시간절에서는 이미 배운 규칙에 따라 보통 will arrive가 아니라 현재형 arrive를 사용합니다.',
      '한 줄 정리  by the time을 보면 “어느 미래 시점이 기준인가?”와 “그때까지 무엇이 이루어지는가?”를 함께 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 단순미래와 미래완료를 나란히 비교합니다',
    paragraphs: [
      '<<She will arrive at ten.>>  →  그녀는 열 시에 도착할 것이다.\n'
          '→ 열 시가 도착하는 시점입니다.',
      '<<She will have arrived by ten.>>  →  그녀는 열 시까지는 도착해 있을 것이다.\n'
          '→ 열 시를 기준으로 보면 도착이 이미 이루어져 있을 것입니다.',
      '<<I will finish the report tomorrow.>>  →  나는 내일 보고서를 끝낼 것이다.\n'
          '→ 내일 일어날 미래 행동에 초점을 둡니다.',
      '<<By tomorrow evening, I will have finished the report.>>  →  내일 저녁까지는 보고서를 끝내 놓았을 것이다.\n'
          '→ 내일 저녁이라는 미래 기준점에서 이미 완료된 상태를 봅니다.',
      '한 줄 정리  “언제 할까?”와 “그때까지 되어 있을까?”를 구분하면 단순미래와 미래완료가 갈립니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '10. 미래완료를 고르는 순서',
    paragraphs: [
      '1. 문장이나 앞뒤 문맥에 기준이 되는 미래 시점이 있는지 봅니다.',
      '2. 단순히 미래에 일어날 행동·상태를 말하는지 확인합니다.',
      '3. 미래의 기준점에서 “그때까지” 끝나거나 쌓이거나 이어져 있을 일을 바라보는지 확인합니다.',
      '4. by / by the time / before 같은 표현은 기준점을 찾는 힌트로 활용합니다.',
      '5. 미래완료라면 will have + p.p. 형태를 확인합니다.',
      '6. 완성한 문장을 읽고 “그 미래 시점까지”라는 이미지가 실제 의미와 맞는지 확인합니다.',
      '판단 순서  미래 기준점 찾기 → 그때까지를 보는가? → 단순미래와 비교 → will have + p.p. 검토 → 의미 확인',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 미래의 기준점과 시간 이미지를 읽습니다',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11d-a1',
        prompt: '미래의 기준점은 무엇인가?',
        sentence:
            'By ten, I will have finished my homework. / 열 시까지는 숙제를 끝내 놓았을 것이다.',
        options: ['숙제를 시작한 때', '열 시', '지금', '어제'],
        correctIndex: 1,
        explanation: '열 시가 미래의 기준점이고, 그때까지 숙제가 끝나 있을 것으로 봅니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-a2',
        prompt: '이 문장이 표현하려는 의미로 가장 알맞은 것은?',
        sentence:
            'By next year, she will have visited ten countries. / 내년이 되면 그녀는 열 개 나라를 방문한 경험이 쌓여 있을 것이다.',
        options: [
          '지금 이 순간 열 개 나라를 하나하나 방문하고 있는 중이다.',
          '작년이라는 과거 시점에 열 개 나라를 이미 다녀왔다는 뜻이다.',
          '내년이라는 미래 기준점까지 방문 경험이 쌓여 있을 것이다.',
          '내년에 가서야 처음으로 여행을 시작하게 된다는 뜻이다.',
        ],
        correctIndex: 2,
        explanation: '내년이라는 미래 기준점까지 방문 경험이 누적되어 있을 것으로 바라봅니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-a3',
        prompt: '이 문장의 이미지로 가장 알맞은 것은?',
        sentence: 'She will have arrived by ten. / 그녀는 열 시까지는 도착해 있을 것이다.',
        options: [
          '열 시에 출발하는 장면이다.',
          '열 시에는 이미 도착해 있다.',
          '지금 도착하고 있는 중이다.',
          '어제 이미 도착한 일이다.',
        ],
        correctIndex: 1,
        explanation:
            'by ten은 열 시를 기준점으로 만들고, will have arrived는 그때까지 도착이 이루어진 상태를 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-a4',
        prompt: '이 문장에서 함께 바라보는 시간은?',
        sentence:
            'By next month, I will have lived here for ten years. / 다음 달이면 나는 이곳에서 산 지 10년이 된다.',
        options: ['다음 달의 하루만', '과거 시작부터 다음 달까지', '어제의 하루만', '다음 달이 지난 뒤만'],
        correctIndex: 1,
        explanation: '살기 시작한 때부터 다음 달이라는 미래 기준점까지의 기간을 함께 봅니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-a5',
        prompt: '미래완료의 “미래”가 뜻하는 것으로 가장 알맞은 것은?',
        sentence: '미래완료의 “미래”',
        options: [
          '모든 행동이 미래에 시작된다는 뜻',
          '바라보는 기준점이 미래에 있다는 뜻',
          '미래 표현은 언제나 by와 함께 쓴다는 뜻',
          '미래완료는 미래에 진행 중인 행동만 나타낸다는 뜻',
        ],
        correctIndex: 1,
        explanation: '미래완료의 “미래”는 완료를 바라보는 기준점이 미래에 있다는 뜻입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 단순미래와 미래완료를 가릅니다',
    paragraphs: ['다음 상황에서 가장 자연스러운 문장·의미를 골라 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11d-b1',
        prompt: '이 문장이 가장 자연스럽게 전달하는 것은?',
        sentence: 'I will finish the work at ten. / 나는 열 시에 일을 끝낼 것이다.',
        options: [
          '열 시라는 기준점까지 이미 완료된 상태',
          '열 시에 일을 끝내는 미래 행동',
          '과거에 끝낸 일',
          '지금 끝내는 중인 일',
        ],
        correctIndex: 1,
        explanation: 'at ten은 일을 끝내는 미래 시점을 말하며, 단순미래로 미래 행동을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-b2',
        prompt: '이 문장이 가장 자연스럽게 전달하는 것은?',
        sentence:
            'I will have finished the work by ten. / 나는 열 시까지는 일을 끝내 놓았을 것이다.',
        options: [
          '열 시가 되었을 때는 일이 이미 끝나 있을 것이다.',
          '열 시가 되어야 비로소 그 일을 시작한다는 뜻이다.',
          '어제 이미 그 일을 모두 끝내 놓았다는 뜻이다.',
          '지금 이 순간에도 그 일을 하고 있다는 뜻이다.',
        ],
        correctIndex: 0,
        explanation: '열 시라는 미래 기준점에서 보면 일이 이미 끝나 있을 것으로 봅니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-b3',
        prompt: '그녀는 열 시에 도착할 예정이다. 가장 자연스러운 문장은?',
        sentence: '열 시에 도착한다는 미래 사건의 시점을 말합니다.',
        options: [
          'She will arrive at ten.',
          'She will have arrived at ten yesterday.',
          'She arrived at ten tomorrow.',
          'She has arrived at ten tomorrow.',
        ],
        correctIndex: 0,
        explanation: 'She will arrive at ten. 열 시에 도착한다는 미래 사건의 시점을 말합니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-b4',
        prompt: '그녀는 열 시까지는 도착해 있을 것이다. 가장 자연스러운 문장은?',
        sentence: '열 시라는 기준점까지 도착이 이루어져 있을 것으로 봅니다.',
        options: [
          'She will arrive yesterday.',
          'She will have arrived by ten.',
          'She has arrived by ten tomorrow.',
          'She arrived by ten next week.',
        ],
        correctIndex: 1,
        explanation:
            'She will have arrived by ten. 열 시라는 기준점까지 도착이 이루어져 있을 것으로 봅니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-b5',
        prompt: '다음 중 미래완료를 먼저 검토할 상황은?',
        sentence: '미래완료를 검토할 상황',
        options: [
          '내일 할 일을 말하는 상황',
          '열 시에 출발할 계획을 말하는 상황',
          '다음 주 금요일이면 이미 끝나 있을 상황',
          '어제 끝난 일을 말하는 상황',
        ],
        correctIndex: 2,
        explanation: '미래의 기준점에서 이미 완료되어 있을 결과를 예상하므로 미래완료를 먼저 검토합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 시간 표현까지 함께 판단합니다',
    paragraphs: ['by / by the time과 단순미래·미래완료를 함께 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11d-c1',
        prompt: '다음 두 문장에 대한 설명으로 가장 알맞은 것은?',
        sentence:
            'A. I will finish the report by Friday.\nB. I will have finished the report by Friday.',
        options: [
          'A만 자연스럽고 B는 어색하다.',
          'B만 자연스럽고 A는 어색하다.',
          '둘 다 되지만 시간 이미지가 다르다.',
          '둘 다 틀린 문장이다.',
        ],
        correctIndex: 2,
        explanation:
            'A는 금요일까지 끝내겠다는 미래의 행동·기한을 말할 수 있고, B는 금요일이라는 기준점에서 이미 끝난 상태를 바라봅니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-c2',
        prompt: '1번에서 두 문장이 모두 가능할 수 있는 이유는?',
        sentence: 'by + 단순미래 / 미래완료',
        options: [
          'by가 미래완료를 금지하기 때문',
          'by는 기한이라 단순미래에도 쓰기 때문',
          'will은 과거에만 쓰이기 때문',
          'have는 미래에 쓸 수 없기 때문',
        ],
        correctIndex: 1,
        explanation:
            'by는 기한을 나타내므로 단순미래와도 자연스럽게 쓰일 수 있습니다. 미래완료 여부는 “그때까지 이루어진 상태”를 바라보는지로 판단합니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-c3',
        prompt: '시간 순서로 가장 알맞은 것은?',
        sentence:
            'By the time you arrive, I will have eaten dinner. / 네가 도착할 때쯤이면 나는 저녁을 다 먹었을 것이다.',
        options: [
          '네가 도착함 → 내가 저녁을 먹음',
          '내가 저녁을 먹음 → 네가 도착함',
          '두 일 모두 과거',
          '순서를 알 수 없음',
        ],
        correctIndex: 1,
        explanation: '저녁 식사가 먼저 완료되고, 네가 도착하는 일이 미래의 기준점이 됩니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-c4',
        prompt: 'By the time you arrive에서 arrive가 현재형인 이유로 가장 알맞은 것은?',
        sentence: 'By the time you arrive',
        options: [
          '도착이 말하는 바로 지금 이 순간에 실제로 일어나고 있는 일이기 때문',
          '미래완료 안에는 현재형 말고는 다른 동사 형태가 없기 때문',
          '미래를 가리키는 시간절에서는 보통 will 대신 현재형을 사용하기 때문',
          'arrive라는 동사에는 과거형이라는 형태가 아예 만들어지지 않기 때문',
        ],
        correctIndex: 2,
        explanation: 'by the time이 이끄는 미래 시간절에서는 보통 will 대신 현재형으로 미래를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b11d-c5',
        prompt: '“by가 있으면 언제나 will have + p.p.를 쓴다.”라는 설명이 적절하지 않은 가장 큰 이유는?',
        sentence: 'by와 미래완료',
        options: [
          'by는 영어에 없는 말이기 때문',
          'by Friday에 단순미래도 자연스럽기 때문',
          '미래완료에는 p.p.를 쓰지 않기 때문',
          'will은 주어가 I일 때만 쓰기 때문',
        ],
        correctIndex: 1,
        explanation:
            'by는 강한 힌트이지만 미래완료를 강제하지 않습니다. I will finish it by Friday.도 자연스럽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄 정리',
    paragraphs: [
      '미래완료 = 미래의 한 시점을 기준으로, 그때까지 어떤 일이 이루어져 있을지를 바라보는 표현.',
      '판단 질문  “기준이 되는 미래 시점은 어디인가?” → “그때까지 무엇이 끝나거나 쌓이거나 이어져 있을까?”',
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b11dPractice = <GrammarMcProblem>[];
