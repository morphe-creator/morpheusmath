import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 비교 총정리
/// 원고: Downloads/앱맵76__74_비교_총정리_내용정리_개정초안.docx
/// 맵 unitIndex 76 · IDs: E-GR-D-52Y-T/P
/// Word 헤더 앱 맵 74 · E-GR-B-57 는 쓰지 않음.

const grammarComparisonSummaryLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52Y-T',
    unitIndex: 76,
    kind: GrammarNodeKind.theory,
    titleKo: '76 비교 총정리',
    subtitleKo: '원급·비교급·최상급부터 확장 표현까지 한 번에 판단하다',
    goalKo:
        '비교 대상·비교 기준·비교 범위를 먼저 찾고 원급·비교급·최상급을 하나의 체계로 연결합니다. '
        '차이의 정도·정확한 수량·배수·생략·대용 표현·순위를 완전한 문장 안에서 판단합니다. '
        '비교급 and 비교급, the 비교급·the 비교급, as soon as / as long as, 수량 범위처럼 기본 비교와 닮은 확장 표현을 기능에 따라 구별합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52Y-P',
    unitIndex: 76,
    kind: GrammarNodeKind.practice,
    titleKo: '76 연습문제',
    subtitleKo: '비교 대상 · 기준 · 기능 작문',
    goalKo: '형태보다 문장 전체의 관계를 먼저 보고 문장을 세웁니다.',
  ),
];

const d52yGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '비교 대상',
    definition: '서로 비교하는 사람·사물·상태. Mina와 Jisu, 오늘과 어제입니다.',
  ),
  GrammarGlossaryEntry(
    term: '비교 기준',
    definition: '두 대상을 재는 공통 기준. tall이면 키, carefully이면 주의 깊게 행동하는 정도입니다.',
  ),
  GrammarGlossaryEntry(
    term: '원급 · 비교급 · 최상급',
    definition: '같은 기준을 같다 · 더하다/덜하다 · 가장 높다/낮다로 표현하는 한 체계입니다.',
  ),
  GrammarGlossaryEntry(
    term: '비교 범위',
    definition: '최상급에서 누구 또는 무엇 가운데 가장 ~한지를 판단하는 범위입니다.',
  ),
  GrammarGlossaryEntry(
    term: '생략·대용',
    definition: '반복 내용을 줄이거나 이미 나온 명사를 대신하는 방식입니다. than Jisu, Jisu’s, that, those.',
  ),
  GrammarGlossaryEntry(
    term: '점진 변화·연동 변화',
    definition: '한 대상이 점점 변하는 관계와, 한쪽이 변할수록 다른 쪽도 함께 변하는 관계입니다.',
  ),
];

final d52yTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '비교 대상·비교 기준·비교 범위를 먼저 찾고 원급·비교급·최상급을 하나의 체계로 연결합니다.',
      '차이의 정도·정확한 수량·배수·생략·대용 표현·순위를 완전한 문장 안에서 판단합니다.',
      '비교급 and 비교급, the 비교급·the 비교급, as soon as / as long as, 수량 범위 표현처럼 기본 비교와 닮은 확장 표현을 기능에 따라 구별합니다.',
      '비교 표현을 해석하고 작문할 때 형태보다 문장 전체의 관계를 먼저 판단하는 습관을 완성합니다.',
      '한 줄 정리 : 비교 표현은 형태를 외우는 문법이 아니라, “무엇을 · 어떤 기준으로 · 어느 정도까지” 비교하거나 연결하는지를 읽는 문법입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['무엇을', '어떤 기준으로', '어느 정도까지'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심',
    paragraphs: [
      '비교1에서는 원급·비교급·최상급의 기본 체계를 배웠습니다.',
      '<<Mina is as tall as Jisu.>>  →  tall이라는 기준에서 두 사람의 정도가 같습니다.',
      '<<Mina is taller than Jisu.>>  →  tall이라는 기준에서 Mina의 정도가 더 높습니다.',
      '<<Mina is the tallest student in her class.>>  →  her class라는 비교 범위 안에서 Mina의 tall 정도가 가장 높습니다.',
      '비교2에서는 차이의 크기·정확한 차이의 양·배수·생략·대용 표현·순위를 배웠습니다.',
      '<<Mina is three years older than Jisu.>>  →  three years가 두 사람의 나이 차이를 직접 나타냅니다.',
      '<<This room is twice as large as that one.>>  →  같은 크기 기준을 두 배의 정도로 나타냅니다.',
      '비교3에서는 익숙한 비교 모양이 점진 변화·연동 변화·시간·조건·수량 범위·성질 대조처럼 다른 기능을 만들 수 있음을 배웠습니다.',
      '<<The more you practice, the better you become.>>  →  두 변화의 정도가 서로 연동됩니다.',
      '<<You can stay here as long as you keep quiet.>>  →  long의 길이를 비교하지 않고 조건을 연결합니다.',
      '한 줄 정리 : 비교1~비교3의 모든 내용은 결국 “비교 대상과 기준을 찾고, 그 표현이 실제로 같음·차이·범위·변화·연결 중 무엇을 나타내는지 확인한다”는 하나의 원리로 이어집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 실제로 무엇을 비교하고 있는가?',
    paragraphs: [
      '<<Mina is tall.>>  →  한 사람의 상태만 설명하며 아직 비교 대상은 없습니다.',
      '<<Mina is as tall as Jisu.>>  →  Mina와 Jisu를 tall이라는 같은 기준에서 같은 정도로 비교합니다.',
      '<<Mina is taller than Jisu.>>  →  같은 tall 기준에서 Mina의 정도가 더 높습니다.',
      '<<Mina is the tallest student in her class.>>  →  her class라는 범위 안에서 가장 높은 정도를 나타냅니다.',
      '비교 표현을 보면 -er, more, as를 먼저 세기보다 “누구와 누구를 / 어떤 기준으로” 재고 있는지를 먼저 찾습니다.',
      '한 줄 정리 : 원급·비교급·최상급은 서로 다른 문법이 아니라, 같은 비교 기준을 ‘같다 · 더하다/덜하다 · 가장 높다/낮다’로 표현하는 한 체계입니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '한 기준, 세 관계',
        afterParagraphIndex: 3,
        headers: ['관계', '대표 구조', '핵심 질문', '예문'],
        rows: [
          [
            '같은 정도',
            'as + 원급 + as',
            '두 대상의 정도가 같은가?',
            'Mina is as tall as Jisu.',
          ],
          [
            '차이',
            '비교급 + than',
            '어느 쪽의 정도가 더 높거나 낮은가?',
            'Mina is taller than Jisu.',
          ],
          [
            '범위의 가장',
            'the + 최상급',
            '어떤 범위 안에서 가장 ~한가?',
            'Mina is the tallest student in her class.',
          ],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 차이를 얼마나 정확하게 말하고 있는가?',
    paragraphs: [
      '<<This room is much larger than that one.>>  →  much는 두 방의 크기 차이가 크다는 정보를 더합니다.',
      '<<This bag is slightly heavier than that one.>>  →  slightly는 차이가 작다는 정보를 더합니다.',
      '<<Mina is three years older than Jisu.>>  →  three years는 두 사람 사이의 나이 차이를 직접 수량으로 나타냅니다.',
      '<<This room is twice as large as that one.>>  →  twice는 같은 크기 기준을 두 배의 정도로 나타냅니다.',
      '비교급 앞의 표현은 모두 같은 일을 하지 않습니다. much / far / a lot은 큰 차이를, a little / slightly는 작은 차이를 나타내고, even / still은 비교 관계를 더 강조하거나 계속되는 정도를 나타낼 수 있습니다.',
      '한 줄 정리 : 차이의 정도, 정확한 양, 배수는 모두 “얼마나”를 더 정확하게 말하는 정보이지만 하는 일이 다릅니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '얼마나를 더하는 방식',
        afterParagraphIndex: 3,
        headers: ['형태', '하는 일', '예문'],
        rows: [
          ['much / far / a lot', '큰 차이', 'This room is much larger than that one.'],
          ['a little / slightly', '작은 차이', 'This bag is slightly heavier than that one.'],
          ['수량 + 비교급', '두 대상 사이의 차이', 'Mina is three years older than Jisu.'],
          ['twice as + 원급 + as', '전체 정도가 두 배', 'This room is twice as large as that one.'],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 반복을 줄였어도 비교 대상이 분명한가?',
    paragraphs: [
      '<<Mina is taller than Jisu is.>>  →  than 뒤에 절을 남겨 비교 관계를 분명하게 나타낼 수 있습니다.',
      '<<Mina is taller than Jisu.>>  →  관계가 분명하면 반복되는 is를 줄일 수 있습니다.',
      '<<Joon works harder than Mina does.>>  →  does는 works의 반복을 대신합니다.',
      '<<Mina\'s bag is heavier than Jisu\'s.>>  →  Jisu\'s는 Jisu\'s bag의 반복을 줄입니다.',
      '<<The population of Seoul is larger than that of Busan.>>  →  that은 앞의 population을 대신하여 비교 대상을 맞춥니다.',
      '<<The houses here are older than those in the new town.>>  →  those는 복수명사 houses를 대신합니다.',
      '한 줄 정리 : 생략과 대용은 문장을 짧게 만드는 기술이 아니라, 반복을 줄이면서도 무엇과 무엇을 비교하는지가 분명하게 남도록 하는 방법입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 최상급의 범위와 위치를 정확하게 읽기',
    paragraphs: [
      '<<Mina is one of the tallest students in her class.>>  →  one of the 뒤에는 여러 대상 가운데 하나를 나타내므로 최상급 뒤 명사를 복수형으로 둡니다.',
      '<<This is the second largest city in the country.>>  →  the second + 최상급은 비교 범위 안에서 두 번째 위치를 나타냅니다.',
      '<<Mina is the tallest of the three students.>>  →  of the three students가 비교 대상을 직접 묶어 줍니다.',
      '최상급의 범위는 문장에 직접 적힐 수도 있고, 앞뒤 문맥에서 이미 분명해 생략될 수도 있습니다. 따라서 the + 최상급만 찾기보다 ‘누구 가운데 가장 ~한가?’를 확인합니다.',
      '한 줄 정리 : 최상급은 형태뿐 아니라 비교 범위와 순위를 함께 읽어야 정확한 의미가 보입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 익숙한 비교 모양이 다른 기능을 만들 때',
    paragraphs: [
      '<<The days are getting longer and longer.>>  →  두 대상을 한 번 비교하는 것이 아니라 한 대상의 정도가 계속 변합니다.',
      '<<The more you practice, the better you become.>>  →  앞의 변화가 커질수록 뒤의 변화도 함께 움직입니다.',
      '<<I called my mother as soon as I arrived home.>>  →  as soon as는 원급 비교가 아니라 두 사건의 시간 관계를 연결합니다.',
      '<<This rope is as long as that one.>>  →  여기서는 long이라는 길이 기준의 실제 원급 비교입니다.',
      '<<You can stay here as long as you keep quiet.>>  →  여기서는 길이를 비교하지 않고 조건을 연결합니다.',
      '<<Please finish the work as quickly as possible.>>  →  as ... as possible은 가능한 범위 안에서 최대한 그 정도에 가깝게 하라는 뜻입니다.',
      '<<More than 20 students joined the club.>>  →  more than 20은 20을 포함하지 않는 20 초과입니다.',
      '<<At least 20 students joined the club.>>  →  at least 20은 20을 포함한 20 이상입니다.',
      '<<No more than ten students came to the meeting.>>  →  상한과 함께 적은 수라는 강조가 느껴질 수 있습니다.',
      '<<Not more than ten students may enter at once.>>  →  상한을 비교적 중립적으로 정합니다.',
      '<<He is more careful than clever.>>  →  두 사람을 비교하는 것이 아니라 한 사람 안의 두 성질을 대조합니다.',
      '한 줄 정리 : 익숙한 as·more·than이 보여도 바로 기본 비교로 해석하지 말고, 문장 전체가 실제 비교인지 변화·시간·조건·수량 범위·성질 대조인지 먼저 확인합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '같은 모양, 다른 기능',
        afterParagraphIndex: 2,
        headers: ['표현', '기능', '예문'],
        rows: [
          ['비교급 and 비교급', '점진 변화', 'The days are getting longer and longer.'],
          ['the 비교급, the 비교급', '연동 변화', 'The more you practice, the better you become.'],
          ['as soon as + 절', '시간', 'I called my mother as soon as I arrived home.'],
          ['as long as + 절', '조건', 'You can stay here as long as you keep quiet.'],
          ['as ... as possible', '가능한 한', 'Please finish the work as quickly as possible.'],
          ['more A than B', '성질 대조', 'He is more careful than clever.'],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 최종 판단 순서',
    paragraphs: [
      '문장에 실제 비교가 있는지 먼저 확인하고, 있다면 무엇과 무엇을 비교하는지 비교 대상을 찾습니다.',
      'tall, fast, carefully처럼 어떤 성질·방식이 비교 기준인지 확인합니다.',
      '같은 정도라면 as + 원급 + as, 차이라면 비교급 + than, 범위 안의 가장 높은·낮은 정도라면 최상급을 확인합니다.',
      'much / slightly / three years / twice처럼 차이의 크기·양·배수가 덧붙었는지 봅니다.',
      'than 뒤에서 반복 내용이 생략되었거나 소유격·that·those가 대신하고 있다면 원래 비교 대상을 복원합니다.',
      '최상급에서는 비교 범위와 one of the / the second 같은 위치 표현을 확인합니다.',
      '비교급 and 비교급 / the 비교급·the 비교급이라면 점진 변화인지 연동 변화인지 확인합니다.',
      'as soon as / as long as / 수량 범위 / no·not 표현 / more A than B라면 기본 비교 해석을 그대로 적용하지 않고 실제 기능을 확인합니다.',
      '한 줄 정리 : 비교 대상 → 비교 기준 → 기본 관계 → 차이·배수·생략·범위 → 확장 표현의 실제 기능 순서로 읽으면 비교 문법 전체가 하나의 체계로 연결됩니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: [
          '비교 대상',
          '비교 기준',
          '기본 관계',
          '차이 · 배수 · 생략 · 범위',
          '확장 표현의 기능',
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52y-a1',
        prompt: '비교 기준은 무엇인가?',
        sentence: 'Mina is as tall as Jisu.',
        options: ['두 사람의 나이', '두 사람의 키', 'Mina라는 사람', 'Jisu라는 사람'],
        correctIndex: 1,
        explanation: 'tall은 두 사람의 키라는 공통 기준을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-a2',
        prompt: 'than의 역할로 가장 알맞은 것은?',
        sentence: 'Mina is taller than Jisu.',
        options: [
          '비교 대상을 이어 준다',
          '현재시제를 만든다',
          '최상급을 만든다',
          '이유를 나타낸다',
        ],
        correctIndex: 0,
        explanation: 'than은 앞에서 정한 비교 기준과 비교 대상을 이어 줍니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-a3',
        prompt: 'her class가 하는 역할은?',
        sentence: 'Mina is the tallest student in her class.',
        options: ['비교 기준', '과거 시점', '비교 범위', '비교급 강조'],
        correctIndex: 2,
        explanation: 'her class는 최상급이 적용되는 비교 범위입니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-a4',
        prompt: 'much가 더하는 의미는?',
        sentence: 'This room is much larger than that one.',
        options: ['같은 정도', '큰 차이', '작은 차이', '정확한 두 배'],
        correctIndex: 1,
        explanation: 'much는 두 대상의 차이가 크다는 정보를 더합니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-a5',
        prompt: 'three years가 나타내는 것은?',
        sentence: 'Mina is three years older than Jisu.',
        options: ['두 사람의 나이 차이', 'Mina의 현재 나이', 'Jisu의 현재 나이', '세 번의 비교'],
        correctIndex: 0,
        explanation: 'three years는 두 사람 사이의 나이 차이를 직접 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-a6',
        prompt: 'twice가 나타내는 것은?',
        sentence: 'This room is twice as large as that one.',
        options: ['두 배의 정도', '두 방이 같은 크기', '두 배 더 작음', '두 번째 순위'],
        correctIndex: 0,
        explanation: 'twice는 같은 기준의 정도가 두 배임을 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념유형 A · 생략 · 범위 · 확장 기능',
    paragraphs: [
      '반복을 줄인 비교 대상, 최상급의 범위, 점진·연동 변화, as long as, more A than B를 문장 전체에서 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52y-a7',
        prompt: 'Jisu\'s가 대신하는 것은?',
        sentence: "Mina's bag is heavier than Jisu's.",
        options: ['Jisu is', "Jisu's bag", 'heavier', "Mina's bag"],
        correctIndex: 1,
        explanation: 'Jisu\'s는 Jisu\'s bag을 대신하여 반복을 줄입니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-a8',
        prompt: 'students가 복수형인 이유는?',
        sentence: 'Mina is one of the tallest students in her class.',
        options: [
          '여러 가장 키 큰 학생들 가운데 한 명을 나타내기 때문이다',
          '최상급 뒤에는 어떤 경우에도 예외 없이 항상 복수형만 오기 때문이다',
          'Mina라는 사람이 여러 명이라서 students가 복수이기 때문이다',
          'in her class의 in 때문에 명사가 복수형이 되기 때문이다',
        ],
        correctIndex: 0,
        explanation: 'one of the + 최상급 뒤에는 여러 대상 가운데 하나를 나타내므로 복수명사가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-a9',
        prompt: '의미 관계로 가장 알맞은 것은?',
        sentence: 'The days are getting longer and longer.',
        options: [
          '두 날의 길이가 같다',
          '한 대상의 정도가 점점 변한다',
          '두 변화가 연동된다',
          '조건을 나타낸다',
        ],
        correctIndex: 1,
        explanation: '비교급 반복은 한 대상의 정도가 점점 변함을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-a10',
        prompt: '의미 관계로 가장 알맞은 것은?',
        sentence: 'The more you practice, the better you become.',
        options: [
          '두 변화의 정도가 함께 움직인다',
          '두 사람의 키가 같다',
          '시간 순서를 나타낸다',
          '최상급을 나타낸다',
        ],
        correctIndex: 0,
        explanation: 'the 비교급, the 비교급은 두 변화가 서로 연동됨을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-a11',
        prompt: 'as long as의 역할은?',
        sentence: 'You can stay here as long as you keep quiet.',
        options: ['길이의 원급 비교', '조건 관계', '비교급 강조', '최상급 범위'],
        correctIndex: 1,
        explanation: '이 문장의 as long as는 ‘조용히 하는 한’이라는 조건을 연결합니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-a12',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'He is more careful than clever.',
        options: [
          '한 사람의 두 성질이 아니라 두 사람의 조심성만을 서로 비교한다고 본다',
          '한 사람 안에서 careful과 clever의 상대적인 정도를 대조한다',
          '두 성질을 대조하는 것이 아니라 careful만을 최상급으로 만든다고 본다',
          '한 사람이 아니라 clever한 사람과 careful한 사람을 비교한다',
        ],
        correctIndex: 1,
        explanation: 'more A than B는 한 대상 안의 두 성질 가운데 A가 더 두드러짐을 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념유형 B · 비교 표현 전체를 한 번에 판단하기',
    paragraphs: [
      '기본 비교·확장 비교·숙어적 표현을 섞어 전체 판단 순서를 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52y-b1',
        prompt: '가장 가까운 설명은?',
        sentence: 'This bag is not as heavy as that one.',
        options: [
          '이 가방이 저 가방보다 반드시 더 무겁다',
          '두 가방의 무게가 반드시 같다',
          '이 가방은 저 가방만큼 무겁지 않다',
          '무게를 비교하지 않는다',
        ],
        correctIndex: 2,
        explanation: 'not as heavy as는 ‘~만큼 무겁지 않다’는 관계입니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-b2',
        prompt: 'less expensive의 뜻은?',
        sentence: 'This book is less expensive than that one.',
        options: ['더 비싸다', '덜 비싸다', '가장 비싸다', '가격이 같다'],
        correctIndex: 1,
        explanation: 'less expensive는 가격의 정도가 더 낮다는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-b3',
        prompt: 'does의 역할은?',
        sentence: 'Mina works more carefully than Jisu does.',
        options: [
          'works의 반복을 대신한다',
          'Jisu를 목적어로 만든다',
          '비교급을 최상급으로 만든다',
          '이유를 연결한다',
        ],
        correctIndex: 0,
        explanation: 'does는 앞의 works를 반복하지 않도록 대신합니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-b4',
        prompt: 'that은 무엇을 대신하는가?',
        sentence: 'The population of Seoul is larger than that of Busan.',
        options: ['Seoul', 'Busan', 'population', 'larger'],
        correctIndex: 2,
        explanation: 'that은 앞의 단수명사 population을 대신합니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-b5',
        prompt: '의미는?',
        sentence: 'This is the second largest city in the country.',
        options: [
          '그 나라에서 가장 큰 도시',
          '두 번째로 큰 도시',
          '두 배 큰 도시',
          '둘 중 더 큰 도시',
        ],
        correctIndex: 1,
        explanation: 'the second largest는 비교 범위 안에서 두 번째로 큰 위치를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-b6',
        prompt: 'as soon as는 무엇을 나타내는가?',
        sentence: 'I called Mina as soon as I arrived home.',
        options: ['같은 정도', '시간 관계', '조건 관계', '수량의 상한'],
        correctIndex: 1,
        explanation: 'as soon as는 두 사건의 시간 관계를 연결합니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-b7',
        prompt: '수량 범위는?',
        sentence: 'More than 30 people attended the event.',
        options: ['30 포함 30 이상', '정확히 30', '30보다 큼', '30 이하'],
        correctIndex: 2,
        explanation: 'more than 30은 30을 포함하지 않는 30 초과입니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-b8',
        prompt: '수량 범위는?',
        sentence: 'At most 30 people may enter.',
        options: ['30 미만', '30을 포함한 30 이하', '30보다 큼', '정확히 30만 가능'],
        correctIndex: 1,
        explanation: 'at most 30은 30을 포함한 30 이하입니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-b9',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'No less than 50 people came.',
        options: [
          '50을 넘지 못하는 적은 수, 곧 50 미만의 범위만을 뜻한다고 본다',
          '50 이상이라는 하한과 함께 많은 수라는 강조가 느껴질 수 있다',
          '많다는 느낌의 강조 없이 딱 50명만 왔다는 뜻으로만 읽어야 한다',
          '많은 수의 하한이 아니라 50 이하라는 상한을 중립적으로 나타낸다',
        ],
        correctIndex: 1,
        explanation: 'no less than은 50 이상이라는 하한과 함께 많은 수라는 강조가 느껴질 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52y-b10',
        prompt: '비교 표현을 읽는 가장 좋은 출발점은?',
        sentence: '출발점',
        options: [
          '-er나 more가 있는지만 보고 그 형태를 비교의 출발점으로 삼는다',
          '무엇과 무엇을 어떤 기준으로 비교하거나 연결하는지 먼저 확인한다',
          'as가 몇 번 나왔는지만 세어 그 개수를 비교의 출발점으로 삼는다',
          '최상급 형태인지부터 먼저 정하고 그 판단을 비교의 출발점으로 삼는다',
        ],
        correctIndex: 1,
        explanation: '형태보다 먼저 문장 전체에서 비교 대상·기준·실제 기능을 확인합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '비교 표현의 모양을 먼저 고르지 않습니다. 완전한 문장에서 비교 대상 → 기준 → 기본 관계 → 차이·배수·생략·범위 → 확장 표현이 실제로 하는 일을 차례로 판단한 뒤, 해석과 작문으로 연결합니다.',
    ],
  ),
];
