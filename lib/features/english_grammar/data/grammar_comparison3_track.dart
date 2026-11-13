import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 비교3 · 점진·연동·접속사·수량 범위
/// 원고: Downloads/앱맵75__73_비교3_내용정리_개정초안.docx
/// 맵 unitIndex 75 · IDs: E-GR-D-52X-T/P
/// Word 헤더 앱 맵 73 · E-GR-B-56 는 쓰지 않음.

const grammarComparison3Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52X-T',
    unitIndex: 75,
    kind: GrammarNodeKind.theory,
    titleKo: '75 비교3',
    subtitleKo: '익숙한 모양이 다른 뜻을 만들다 · 변화·조건·수량의 확장 비교 표현',
    goalKo:
        '비교급 and 비교급 / more and more가 한 대상의 점진 변화를 어떻게 나타내는지 이해합니다. '
        'the 비교급, the 비교급의 연동 변화와 as soon as / as long as / as ... as possible을 구별합니다. '
        'more than / at least와 no more than / not less than의 수량 범위·강조, more A than B의 성질 대조를 이해합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52X-P',
    unitIndex: 75,
    kind: GrammarNodeKind.practice,
    titleKo: '75 연습문제',
    subtitleKo: '점진 · 연동 · as · 수량 · 성질 대조 작문',
    goalKo: '익숙한 모양만 보지 말고 문장 전체의 기능을 먼저 보고 문장을 세웁니다.',
  ),
];

const d52xGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '점진 변화',
    definition: '한 대상의 정도가 시간에 따라 점점 커지거나 작아지는 변화입니다. colder and colder.',
  ),
  GrammarGlossaryEntry(
    term: '연동 변화',
    definition: '한쪽 정도가 변할수록 다른 쪽 정도도 함께 변하는 관계입니다. The more you practice, the better you become.',
  ),
  GrammarGlossaryEntry(
    term: '접속사 덩어리',
    definition: '여러 단어가 함께 하나의 접속사처럼 절과 절을 잇는 표현. as soon as, 조건 의미의 as long as입니다.',
  ),
  GrammarGlossaryEntry(
    term: '기준값 포함',
    definition: '20 이상처럼 기준값 20을 포함하는지, 20 초과처럼 포함하지 않는지 구별하는 개념입니다.',
  ),
  GrammarGlossaryEntry(
    term: '한정·강조',
    definition: '수량의 상한·하한만 말하는지, “고작 / 무려”처럼 말하는 사람의 느낌까지 더하는지 구별입니다.',
  ),
];

final d52xTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '비교급 and 비교급 / more and more가 한 대상의 정도가 점점 변하는 모습을 어떻게 나타내는지 이해합니다.',
      'the 비교급, the 비교급이 두 변화의 정도가 함께 움직이는 관계를 어떻게 나타내는지 이해합니다.',
      'as soon as / as long as / as ... as possible처럼 as가 반복되어도 비교인지 접속사인지 문장 전체에서 구별합니다.',
      'more than / less than / at least / at most, no more than / not more than / no less than / not less than의 수량 범위와 말하는 사람의 강조 차이를 구별합니다.',
      'more A than B처럼 두 대상을 비교하지 않고 한 대상 안의 두 성질을 대조하는 표현을 이해합니다.',
      '한 줄 정리 : 비교3에서는 겉모양이 익숙하다는 이유만으로 같은 해석을 적용하지 않고, 문장 전체에서 “점진 변화 · 연동 변화 · 시간/조건 · 수량 범위 · 성질 대조” 중 어떤 관계인지 확인합니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['점진 변화', '연동 변화', '시간 / 조건', '수량 범위', '성질 대조'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심',
    paragraphs: [
      '비교1에서는 원급·비교급·최상급의 기본 체계를 배웠고, 비교2에서는 차이의 정도·수량·배수·생략·대용 표현·순위를 더 정확하게 나타냈습니다.',
      '<<Mina is as tall as Jisu.>>  →  같은 정도를 비교합니다.',
      '<<Mina is three years older than Jisu.>>  →  비교급 앞의 수량이 두 사람의 차이를 직접 나타냅니다.',
      '<<Mina is one of the tallest students in her class.>>  →  최상급의 범위 안에서 여러 대상 중 하나를 나타냅니다.',
      '한 줄 정리 : 비교3에서도 출발점은 같습니다. 모양을 먼저 외우기보다 “실제로 무엇을 비교하거나 연결하는가?”를 먼저 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 한 대상의 정도가 계속 변할 때',
    paragraphs: [
      '<<The days are getting longer and longer.>>  →  longer를 반복해 같은 대상의 길이가 계속 증가하는 모습을 나타냅니다.',
      '<<The weather is getting colder and colder.>>  →  colder and colder는 두 날씨를 한 번 비교하는 것이 아니라, 한 대상의 정도가 계속 변하는 과정입니다.',
      '<<The story is becoming more and more interesting.>>  →  more interesting처럼 more를 사용하는 비교급은 more and more + 원급 형태로 점진적인 변화를 나타낼 수 있습니다.',
      '<<Mina is speaking more and more confidently.>>  →  형용사뿐 아니라 부사의 정도가 계속 커지는 상황에도 사용할 수 있습니다.',
      '한 줄 정리 : 비교급 and 비교급 / more and more는 두 대상을 한 번 비교하는 표현이 아니라, 한 대상의 정도가 시간에 따라 점점 변하는 모습을 나타냅니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '점진 변화',
        afterParagraphIndex: 0,
        headers: ['형태', '하는 일', '예문'],
        rows: [
          ['비교급 and 비교급', '점점 더 ~해지다', 'The weather is getting colder and colder.'],
          ['more and more + 원급', '정도가 계속 커지다', 'The story is becoming more and more interesting.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52x-a1',
        prompt: 'longer and longer가 나타내는 것은?',
        sentence: 'The days are getting longer and longer.',
        options: [
          '두 날의 길이가 완전히 같다',
          '낮의 길이가 점점 늘어난다',
          '낮이 가장 길다',
          '두 장소를 비교한다',
        ],
        correctIndex: 1,
        explanation: 'longer and longer는 낮의 길이가 점점 늘어나는 점진 변화를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-a2',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'The story is becoming more and more interesting.',
        options: [
          '이야기가 점점 더 흥미로워진다',
          '두 이야기가 같은 정도이다',
          'interesting이 최상급이다',
          'more and more가 수량을 나타낸다',
        ],
        correctIndex: 0,
        explanation: 'more and more interesting은 흥미로운 정도가 계속 커지는 변화를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-a3',
        prompt: 'confidently에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'Mina is speaking more and more confidently.',
        options: [
          'Mina의 말하는 방식이 점점 더 자신 있게 변한다',
          'Mina와 다른 사람의 키를 놓고 서로 비교한다고 본다',
          'more and more가 speaking의 현재완료를 만든다',
          'confidently가 뒤에 오는 명사를 꾸민다고 본다',
        ],
        correctIndex: 0,
        explanation: 'more and more confidently는 말하는 방식의 정도가 점점 커지는 것을 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 두 변화가 함께 움직일 때',
    paragraphs: [
      '<<The more you practice, the better you become.>>  →  연습의 정도가 커질수록 결과의 정도도 함께 변합니다.',
      '<<The faster you walk, the sooner you will arrive.>>  →  걷는 속도와 도착 시점이 서로 연동됩니다.',
      '<<The more carefully you read, the fewer mistakes you make.>>  →  앞 절의 정도 변화와 뒤 절의 결과 변화가 연결됩니다.',
      '이 구조의 the를 일반적인 정관사 “그”라고 해석하면 문장이 잘 보이지 않습니다. 앞뒤 비교급의 정도가 서로 연동된다는 구조로 묶어서 읽습니다.',
      '<<The sooner, the better.>>  →  문맥이 분명하면 주어와 동사가 줄어든 짧은 형태도 사용할 수 있습니다.',
      '한 줄 정리 : the 비교급, the 비교급은 “더 ~할수록, 더 ~하다”처럼 두 변화의 정도가 함께 움직이는 관계를 나타냅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52x-a4',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'The more you practice, the better you become.',
        options: [
          '연습과 결과가 서로 관계없다',
          '더 연습할수록 더 나아진다',
          '두 사람이 같은 정도로 연습한다',
          '가장 많이 연습한 사람을 고른다',
        ],
        correctIndex: 1,
        explanation: 'the more..., the better...는 두 변화의 정도가 함께 움직이는 연동 관계입니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-a5',
        prompt: '앞뒤 두 비교급의 관계는?',
        sentence: 'The faster you walk, the sooner you will arrive.',
        options: [
          '앞 절과 뒤 절이 서로 반대 시제라고 본다',
          '한쪽 변화와 다른 쪽 변화가 함께 움직인다',
          '같은 비교 대상을 앞뒤에서 반복한다고 본다',
          '걷는 곳과 도착 장소 두 곳을 비교한다고 본다',
        ],
        correctIndex: 1,
        explanation: '걷는 속도가 빨라질수록 도착 시점도 함께 빨라집니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-a6',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'The sooner, the better.',
        options: [
          '문맥이 분명해 주어와 동사가 줄어든 the 비교급, the 비교급 구조이다',
          '두 대상이 서로 같은 정도라는 원급 비교로만 이 문장을 읽어야 하는 구조이다',
          '범위 안에서 가장 이른 하나만 골라 내는 최상급으로 이 문장을 읽는 구조이다',
          'as soon as처럼 앞뒤 두 사건의 시각을 잇는 접속사로만 읽는 구조이다',
        ],
        correctIndex: 0,
        explanation: 'The sooner, the better.는 문맥이 분명해 주어와 동사가 줄어든 연동 비교 표현입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. as가 반복되어도 모두 비교는 아니다',
    paragraphs: [
      '56 부사절에서 만난 as soon as / as long as가 여기에 다시 나오는 이유는, 모양이 원급 비교 as ... as와 닮아 혼동되기 쉽기 때문입니다. 여기서는 이미 아는 접속사와 원급 비교를 가리는 데 초점을 둡니다.',
      '<<This rope is as long as that one.>>  →  long이라는 길이 기준에서 두 대상을 같은 정도로 비교합니다.',
      '<<I called my mother as soon as I arrived home.>>  →  여기서 as soon as는 두 정도를 비교하지 않고 두 사건을 “~하자마자”라는 시간 관계로 연결합니다.',
      '<<You can use my laptop as long as you are careful.>>  →  여기서 as long as는 길이를 비교하지 않고 “~하는 한 / ~라는 조건이면”이라는 조건 관계를 나타냅니다.',
      '<<Stay as long as you want.>>  →  이 문장에서는 long이라는 시간의 길이를 나타내어 “원하는 만큼 오래”라는 정도 관계로 읽습니다. 같은 as long as 모양이라도 문맥에 따라 기능이 달라질 수 있습니다.',
      '<<Please call me as soon as possible.>>  →  as soon as possible은 “~하자마자”의 접속사 구조가 아니라, soon의 정도를 가능한 최대한으로 끌어올리는 “가능한 한 빨리”라는 표현입니다.',
      '<<Try to finish the work as carefully as possible.>>  →  as + 원급 + as possible은 “가능한 한 ~하게”라는 정도를 나타냅니다.',
      '한 줄 정리 : as가 반복되면 바로 원급 비교나 접속사라고 결정하지 않습니다. 뒤에 완전한 절이 이어지는지, 실제로 두 정도를 비교하는지, possible과 묶여 “가능한 한”을 나타내는지 확인합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '같은 as, 다른 기능',
        afterParagraphIndex: 1,
        headers: ['표현', '기능', '예문'],
        rows: [
          ['as + 원급 + as', '같은 정도 비교', 'This rope is as long as that one.'],
          ['as soon as + 절', '~하자마자', 'I called my mother as soon as I arrived home.'],
          ['as long as + 절', '~하는 한 / 조건', 'You can stay here as long as you keep quiet.'],
          ['as ... as possible', '가능한 한', 'Please come as soon as possible.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52x-a7',
        prompt: 'as soon as의 역할은?',
        sentence: 'I called Mina as soon as I arrived home.',
        options: [
          '속도를 같은 정도로 비교한다',
          '두 사건을 시간 관계로 연결한다',
          '최상급을 만든다',
          '수량의 상한을 나타낸다',
        ],
        correctIndex: 1,
        explanation: 'as soon as는 이 문장에서 두 사건을 시간 관계로 연결합니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-a8',
        prompt: 'as long as의 의미는?',
        sentence: 'You can stay here as long as you keep quiet.',
        options: [
          '여기와 다른 곳의 길이가 서로 같다는 뜻이다',
          '조건이 아니라 더 오래 머문다는 비교이다',
          '조용히 한다는 조건이면 머물 수 있다',
          '조용히 있는 사람 중 가장 오래 머문다는 뜻이다',
        ],
        correctIndex: 2,
        explanation: 'as long as는 이 문장에서 “조용히 한다는 조건이면”이라는 조건을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-a9',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'Please finish the work as carefully as possible.',
        options: [
          '가능한 한 주의 깊게 끝내라',
          '끝내자마자 주의하라',
          '다른 사람만큼 주의 깊다',
          '가장 주의 깊은 사람을 고른다',
        ],
        correctIndex: 0,
        explanation: 'as carefully as possible은 “가능한 한 주의 깊게”라는 정도를 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4–5. 수량의 경계 · no / not의 강조',
    paragraphs: [
      '<<More than 20 students joined the club.>>  →  more than 20은 20을 포함하지 않고 20보다 큰 수를 나타냅니다.',
      '<<Less than 20 students joined the club.>>  →  less than 20은 20을 포함하지 않고 20보다 작은 수를 나타냅니다. 같은 자리에서 <<Fewer than 20 students joined the club.>>처럼, 셀 수 있는 명사에는 fewer than도 씁니다. less than 20 students도 실제 영어에서 자주 보이지만, 학교 문법에서는 가산 명사에 fewer를 익혀 두는 것이 기본입니다.',
      '<<At least 20 students joined the club.>>  →  at least 20은 20을 포함하여 20 이상을 나타냅니다.',
      '<<At most 20 students can enter the room.>>  →  at most 20은 20을 포함하여 20 이하를 나타냅니다.',
      '<<No more than ten students came to the meeting.>>  →  no more than은 “10을 넘지 않는다”는 상한과 함께 수량이 적다는 느낌을 강조하는 경우가 많습니다.',
      '<<Not more than ten students may enter at once.>>  →  not more than은 상한을 비교적 중립적으로 정해 “10을 넘지 않는다”는 뜻을 나타냅니다.',
      '<<No less than ten students volunteered.>>  →  no less than은 “10보다 적지 않다”는 하한과 함께 수량이 많다는 느낌을 강조하는 경우가 많습니다.',
      '<<Not less than ten students are required.>>  →  not less than은 하한을 비교적 중립적으로 정해 “10 이상”을 나타냅니다.',
      '한 줄 정리 : more than / less than은 기준값을 포함하지 않고, at least / at most는 기준값을 포함합니다. 가산 명사에는 fewer than도 함께 익힙니다. no와 not의 차이는 수량 범위와 말하는 사람의 강조가 함께 달라질 수 있습니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '수량 범위',
        afterParagraphIndex: 3,
        headers: ['표현', '범위', '느낌'],
        rows: [
          ['more than 20', '20 초과', '기준값 미포함'],
          ['fewer than 20', '20 미만(가산)', 'students 등에도 사용'],
          ['at least 20', '20 이상', '기준값 포함'],
          ['at most 20', '20 이하', '기준값 포함'],
          ['no more than 10', '10 이하', '고작 · 적다는 강조'],
          ['no less than 50', '50 이상', '무려 · 많다는 강조'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52x-a10',
        prompt: 'more than 30의 범위로 알맞은 것은?',
        sentence: 'More than 30 people attended the event.',
        options: ['30 포함 30 이상', '정확히 30', '30보다 큼', '30 이하'],
        correctIndex: 2,
        explanation: 'more than 30은 30을 포함하지 않고 30보다 큰 수를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-a11',
        prompt: 'at least 30의 범위로 알맞은 것은?',
        sentence: 'At least 30 people attended the event.',
        options: ['30을 포함한 30 이상', '30 미만', '정확히 29', '30을 넘지 않음'],
        correctIndex: 0,
        explanation: 'at least 30은 30을 포함해 30 이상을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-a12',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'No less than 50 people came.',
        options: [
          '50보다 적은 사람만 왔다',
          '50 이상이고 많다는 강조이다',
          '정확히 50명만 왔다',
          '50명 이하라는 뜻이다',
        ],
        correctIndex: 1,
        explanation: 'no less than은 50 이상이라는 하한과 함께 많은 수라는 강조가 느껴질 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 한 사람 안의 두 성질 · more A than B',
    paragraphs: [
      '<<He is more careful than clever.>>  →  두 사람을 비교하는 것이 아니라 한 사람 안에서 careful과 clever라는 두 성질의 상대적인 정도를 비교합니다.',
      '<<The movie was more moving than funny.>>  →  moving과 funny라는 두 성질 가운데 moving 쪽이 더 두드러졌다는 뜻입니다.',
      '이 구조에서는 than 뒤에 새로운 비교 대상이 오는 것이 아니라, 같은 대상의 또 다른 성질이 옵니다. 따라서 “A보다 B”라는 단순 대상 비교 해석을 그대로 적용하면 뜻이 어색해질 수 있습니다.',
      '한 줄 정리 : more A than B는 “B라기보다 A에 가깝다”처럼 한 대상 안의 두 성질을 대조하는 표현으로 사용할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 최종 판단 순서',
    paragraphs: [
      '문장에 실제로 두 대상을 비교하는지, 한 대상의 변화나 두 변화의 연동을 나타내는지 먼저 확인합니다.',
      '비교급이 반복되면 한 대상의 점진 변화인지, the 비교급, the 비교급이면 두 변화가 서로 연동되는지 확인합니다.',
      'as가 반복되면 원급 비교인지, as soon as / as long as 같은 접속사인지, as ... as possible인지 문장 전체를 봅니다.',
      '숫자 앞의 more than / less than / at least / at most에서 기준값을 포함하는지 확인합니다.',
      'no more than / not more than / no less than / not less than은 수량 범위와 강조의 차이를 함께 보고, more A than B이면 한 대상 안의 두 성질을 대조하는지 확인합니다.',
      '한 줄 정리 : 모양이 익숙해도 기능을 먼저 확인합니다. 점진 변화 → 연동 변화 → as의 기능 → 수량 범위 → 강조 → 성질 대조 순서로 읽으면 숙어적 비교 표현도 한 체계 안에서 이해할 수 있습니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: [
          '점진 변화',
          '연동 변화',
          'as의 기능',
          '수량 범위',
          '강조',
          '성질 대조',
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52x-b1',
        prompt: 'colder and colder가 나타내는 것은?',
        sentence: 'The weather is getting colder and colder.',
        options: ['두 장소의 기온 비교', '한 대상의 점진적인 변화', '최상급', '조건'],
        correctIndex: 1,
        explanation: '비교급 반복은 한 대상의 점진적인 변화를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-b2',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'The more you read, the more you learn.',
        options: [
          '두 변화의 정도가 함께 움직인다',
          '원급 비교이다',
          '두 사람의 키를 비교한다',
          '과거의 일을 가정한다',
        ],
        correctIndex: 0,
        explanation: 'the more..., the more...는 두 변화의 정도가 함께 움직입니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-b3',
        prompt: 'as soon as는?',
        sentence: 'I left as soon as the meeting ended.',
        options: [
          '같은 정도를 나타내는 원급 비교',
          '시간 관계를 잇는 표현',
          '가장 ~한 정도를 나타내는 최상급',
          '몇 배인지를 나타내는 배수 비교',
        ],
        correctIndex: 1,
        explanation: 'as soon as는 “~하자마자”의 시간 관계를 연결합니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-b4',
        prompt: 'as long as는?',
        sentence: 'You may borrow the book as long as you return it tomorrow.',
        options: ['책의 길이', '조건', '점진 변화', '수량의 하한'],
        correctIndex: 1,
        explanation: '조건 의미의 as long as는 “~하는 한 / ~라는 조건이면”입니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-b5',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'Please come as soon as possible.',
        options: [
          '도착하자마자 와라',
          '가능한 한 빨리 와라',
          '다른 사람만큼 빨리 와라',
          '가장 빠른 사람을 고른다',
        ],
        correctIndex: 1,
        explanation: 'as soon as possible은 “가능한 한 빨리”라는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-b6',
        prompt: 'more than 20과 at least 20의 차이로 가장 알맞은 것은?',
        sentence: '수량 경계',
        options: [
          'more than과 at least는 둘 다 20을 포함하지 않는다고 본다',
          'more than과 at least는 둘 다 정확히 20만을 뜻한다고 본다',
          'more than은 20을 포함하지 않고 at least는 20을 포함한다',
          'at least만 20을 빼 두고 more than은 20을 포함한다고 본다',
        ],
        correctIndex: 2,
        explanation: 'more than은 기준값을 포함하지 않고, at least는 기준값을 포함합니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-b7',
        prompt: 'not more than 10의 뜻으로 가장 알맞은 것은?',
        sentence: 'Not more than ten students may enter.',
        options: ['10 초과', '10 이하라는 상한', '정확히 10', '10 이상'],
        correctIndex: 1,
        explanation: 'not more than 10은 중립적으로 10 이하의 상한을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-b8',
        prompt: 'no less than 50에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'No less than fifty people came.',
        options: [
          '50을 넘지 못하는 뜻',
          '50까지 포함해 적은 뜻',
          '50 이상이면서 많다는 뜻',
          '딱 50만 가능하다는 뜻',
        ],
        correctIndex: 2,
        explanation: 'no less than 50은 50 이상이라는 범위와 많은 수라는 강조가 함께 느껴질 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-b9',
        prompt: '의미 관계는?',
        sentence: 'He is more careful than clever.',
        options: [
          '한 사람 안이 아니라 그와 다른 사람의 조심성만 서로 비교한다고 본다',
          '한 사람 안에서 careful과 clever 두 성질을 대조한다',
          '두 성질의 대조가 아니라 가장 조심한 사람을 고르는 최상급이라고 본다',
          '성질 대조가 아니라 careful과 clever의 시간 관계를 나타낸다',
        ],
        correctIndex: 1,
        explanation: 'more careful than clever는 한 사람 안의 두 성질을 대조합니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-b10',
        prompt: '비교3 표현을 읽는 가장 좋은 출발점은?',
        sentence: '출발점',
        options: [
          'familiar한 모양을 바로 번역한다',
          'more의 개수를 센다',
          '문장 전체에서 실제 기능과 관계를 먼저 확인한다',
          '숫자가 나오면 모두 배수로 읽는다',
        ],
        correctIndex: 2,
        explanation: '익숙한 형태보다 문장 전체의 실제 기능을 먼저 확인합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 점진 · 연동 · as',
    paragraphs: [
      '점진 변화, 연동 변화, as soon as / as long as / as ... as possible을 문장 전체에서 구별합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52x-g1',
        prompt: '“점점 더 길어지고 있다”에 알맞은 것은?',
        sentence: 'The days are getting ___.',
        options: [
          'the longest',
          'longer and longer',
          'as long as',
          'more than long',
        ],
        correctIndex: 1,
        explanation: '비교급 반복으로 점진 변화를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g2',
        prompt: '“점점 더 흥미로워지고 있다”에 알맞은 것은?',
        sentence: 'The story is becoming ___.',
        options: [
          'more and more interesting',
          'the most interesting',
          'as interesting as',
          'interesting than',
        ],
        correctIndex: 0,
        explanation: 'more and more + 원급으로 정도가 계속 커지는 변화를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g3',
        prompt: '“더 연습할수록 더 나아진다”에 알맞은 것은?',
        sentence: '___ you practice, ___ you become.',
        options: [
          'As / as',
          'More / more',
          'The more / the better',
          'The most / the best',
        ],
        correctIndex: 2,
        explanation: 'the more..., the better...는 두 변화가 연동되는 구조입니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g4',
        prompt: '“도착하자마자”에 알맞은 것은?',
        sentence: 'I called Mina ___ I arrived home.',
        options: ['as long as', 'as soon as', 'more than', 'no less than'],
        correctIndex: 1,
        explanation: 'as soon as는 시간 관계를 연결합니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g5',
        prompt: '“조용히 한다는 조건이면”에 알맞은 것은?',
        sentence: 'You can stay here ___ you keep quiet.',
        options: ['as long as', 'as soon as', 'the longer', 'more and more'],
        correctIndex: 0,
        explanation: '조건 의미의 as long as가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g6',
        prompt: '“가능한 한 주의 깊게”에 알맞은 것은?',
        sentence: 'Please finish the work ___ possible.',
        options: [
          'the most carefully',
          'as carefully as',
          'more carefully than',
          'no more carefully',
        ],
        correctIndex: 1,
        explanation: 'as carefully as possible은 “가능한 한 주의 깊게”라는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g7',
        prompt: '수량 범위는?',
        sentence: 'More than 20 students came.',
        options: ['20 포함 20 이상', '20보다 큼', '20 이하', '정확히 20'],
        correctIndex: 1,
        explanation: 'more than 20은 20보다 큰 수를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g8',
        prompt: '수량 범위는?',
        sentence: 'At most 20 students may enter.',
        options: ['20 초과', '20 미만', '20 포함 20 이하', '20 포함 20 이상'],
        correctIndex: 2,
        explanation: 'at most 20은 20을 포함한 20 이하입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 수량 강조 · 성질 대조',
    paragraphs: [
      'not less than / no more than / more A than B / The sooner, the better를 문장 전체에서 구별합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52x-g9',
        prompt: '가장 가까운 뜻은?',
        sentence: 'Not less than ten people are required.',
        options: ['10명 미만', '적어도 10명', '많아야 10명', '정확히 10명'],
        correctIndex: 1,
        explanation: 'not less than ten은 적어도 10, 즉 10 이상입니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g10',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'No more than five students answered correctly.',
        options: [
          '5명보다 많아야 한다',
          '5 이하이고 적다는 뜻이다',
          '반드시 정확히 5명이다',
          '5명 이상이라는 뜻이다',
        ],
        correctIndex: 1,
        explanation: 'no more than five는 5 이하의 상한과 함께 적은 수라는 느낌이 날 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g11',
        prompt: 'no less than의 의미로 가장 알맞은 것은?',
        sentence: 'No less than fifty people came.',
        options: [
          '50을 넘지 못하는 뜻',
          '많아야 50이라는 뜻',
          '50 이상이면서 많다는 뜻',
          '정확히 50이라는 뜻',
        ],
        correctIndex: 2,
        explanation: 'no less than fifty는 50 이상과 많은 수라는 강조를 나타낼 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g12',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'He is more patient than clever.',
        options: [
          '그는 영리하다기보다 인내심이 있다',
          '그는 다른 사람보다 더 인내심이 있다',
          '그는 가장 영리하다',
          '그는 인내심이 없다',
        ],
        correctIndex: 0,
        explanation: 'more patient than clever는 “영리하다기보다 인내심이 있다”는 성질 대조입니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g13',
        prompt: '뜻으로 가장 알맞은 것은?',
        sentence: 'The sooner, the better.',
        options: [
          '빠른 것과 좋은 것은 관계없다',
          '빠를수록 좋다',
          '가장 빠른 것이 유일하다',
          '도착하자마자 좋다',
        ],
        correctIndex: 1,
        explanation: 'The sooner, the better.는 “빠를수록 좋다”는 연동 표현입니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g14',
        prompt: 'as long as의 의미로 가장 알맞은 것은?',
        sentence: 'Stay as long as you want.',
        options: [
          '원하는 만큼 오래',
          '조용히 한다는 조건이면',
          '가장 오래',
          '오래 머물자마자',
        ],
        correctIndex: 0,
        explanation: '이 문장의 as long as는 원하는 시간만큼 오래라는 정도를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52x-g15',
        prompt: '이 설명이 맞을까요?',
        sentence: 'as가 두 번 보이면 항상 원급 비교이다.',
        options: [
          'O. as가 두 번 보이면 다른 기능 없이 항상 원급 비교라고 보아야 한다',
          'X. 접속사나 as ... as possible 같은 다른 구조도 있다',
          'O. 숫자가 없는 as의 반복은 언제나 원급 비교로만 읽어야 한다고 본다',
          'X. as는 원급 비교에는 쓰이지 않고 언제나 접속사로만 쓰인다고 본다',
        ],
        correctIndex: 1,
        explanation: 'as가 반복되어도 접속사나 as ... as possible 등 다른 기능이 있을 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '익숙한 비교 모양을 바로 번역하지 않습니다. 문장 전체에서 점진 변화·연동 변화·시간/조건·수량 범위·강조·성질 대조 가운데 어떤 관계인지 먼저 판단합니다.',
    ],
  ),
];
