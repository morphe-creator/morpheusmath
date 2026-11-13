import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 비교2 · 차이의 크기와 비교 대상을 더 정확하게
/// 원고: Downloads/앱맵74__72_비교2_내용정리_최종검토개선본_v2.docx
/// 맵 unitIndex 74 · IDs: E-GR-D-52W-T/P
/// Word 헤더 앱 맵 72 · E-GR-B-55 는 쓰지 않음.

const grammarComparison2Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52W-T',
    unitIndex: 74,
    kind: GrammarNodeKind.theory,
    titleKo: '74 비교2',
    subtitleKo: '차이의 크기와 비교 대상을 더 정확하게 나타내기',
    goalKo:
        '비교급 앞의 much / far / a lot / even / still / a little / slightly가 차이와 강조를 어떻게 더하는지 이해합니다. '
        '수량 + 비교급과 twice as + 원급 + as로 차이의 양과 배수를 나타내고, '
        'than 뒤의 생략·that / those와 one of the / the second + 최상급을 문장 전체에서 판단합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52W-P',
    unitIndex: 74,
    kind: GrammarNodeKind.practice,
    titleKo: '74 연습문제',
    subtitleKo: '차이 · 배수 · 대용 · 순위 작문',
    goalKo: '비교 대상과 기준을 먼저 보고 차이의 크기·양·배수·생략·순위를 더해 문장을 세웁니다.',
  ),
];

const d52wGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '차이의 정도',
    definition: '두 대상의 차이가 큰지 작은지. much larger는 큰 차이, a little larger는 작은 차이입니다.',
  ),
  GrammarGlossaryEntry(
    term: '차이의 양',
    definition: 'three years, two meters처럼 두 대상 사이에 실제로 얼마나 차이가 나는지를 수량으로 나타낸 것입니다.',
  ),
  GrammarGlossaryEntry(
    term: '배수',
    definition: 'twice, three times처럼 한 대상의 정도가 다른 대상의 몇 배인지를 나타냅니다. twice as large as.',
  ),
  GrammarGlossaryEntry(
    term: '대용 표현',
    definition: '이미 나온 명사를 반복하지 않기 위해 대신 쓰는 표현. 소유격, that, those입니다.',
  ),
  GrammarGlossaryEntry(
    term: '순위',
    definition: '비교 범위 안에서 첫째·둘째처럼 위치를 나타내는 개념입니다. the second tallest student.',
  ),
];

final d52wTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '비교급 앞의 much / far / a lot / even / still / a little / slightly 등이 비교의 차이·강조를 어떻게 더하는지 이해합니다.',
      'three years older, two meters longer처럼 비교급 앞의 수량이 두 대상 사이의 차이를 직접 나타내는 원리를 익힙니다.',
      'twice as large as처럼 배수와 원급 비교를 연결하고, than 뒤의 절·생략과 that / those 같은 대용 표현을 문장 전체에서 판단합니다.',
      'one of the + 최상급 + 복수명사, the second + 최상급처럼 최상급의 범위와 순위를 더 정확하게 표현합니다.',
      '한 줄 정리 : 비교2에서는 “누가 더한가”에서 한 걸음 더 나아가, 얼마나 차이나는지 · 몇 배인지 · 무엇을 대신하거나 생략했는지 · 범위 안에서 어느 위치인지까지 정확하게 나타냅니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['얼마나 차이인가', '몇 배인가', '무엇을 대신하는가', '어느 위치인가'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심',
    paragraphs: [
      '비교1에서는 같은 기준으로 두 대상의 관계를 나타내는 원급 비교와 비교급, 그리고 일정한 범위 안에서 가장 높은 정도를 나타내는 최상급을 배웠습니다.',
      '<<Mina is as tall as Jisu.>>  →  tall이라는 기준에서 두 사람의 정도가 같습니다.',
      '<<Mina is taller than Jisu.>>  →  tall이라는 기준에서 Mina의 정도가 더 높습니다.',
      '<<Mina is the tallest student in her class.>>  →  her class라는 범위 안에서 Mina의 tall 정도가 가장 높습니다.',
      '한 줄 정리 : 비교2에서도 출발점은 같습니다. 먼저 비교 대상과 기준을 찾고, 그 위에 차이의 크기·수량·배수·생략·순위 정보를 덧붙입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 비교급의 차이와 강조',
    paragraphs: [
      '<<This room is much larger than that one.>>  →  larger만 쓰면 “더 크다”는 차이만 나타나지만, much를 붙이면 그 차이가 크다는 뜻까지 더합니다.',
      '<<This road is far longer than the old road.>>  →  far는 비교급 longer의 차이를 크게 강조합니다.',
      '<<This route is a lot shorter than the highway.>>  →  a lot도 일상적인 문장에서 비교급의 큰 차이를 나타낼 수 있습니다.',
      '<<This version is still better than the old one.>>  →  still은 비교 우위가 계속되거나 한층 더 두드러진다는 느낌을 더할 수 있습니다.',
      '참고 : 비교급을 강하게 만들 때 very를 바로 붙여 *very taller처럼 쓰지는 않습니다. 큰 차이는 much / far / a lot + 비교급처럼 나타냅니다.',
      '<<This problem is even more difficult than the last one.>>  →  even은 이미 높은 정도에서 한 단계 더 나아간다는 강조를 더합니다.',
      '<<This bag is a little heavier than that one.>>  →  a little은 차이가 크지 않음을 나타냅니다.',
      '<<The second plan is slightly cheaper than the first one.>>  →  slightly도 작은 차이를 나타냅니다.',
      '한 줄 정리 : much / far / a lot은 큰 차이를, a little / a bit / slightly는 작은 차이를 나타낼 수 있습니다. even / still은 비교급의 정도를 더 강조하거나 이미 있는 차이가 계속된다는 느낌을 더할 수 있습니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '차이의 정도를 조절하기',
        afterParagraphIndex: 0,
        headers: ['표현', '하는 일', '예문'],
        rows: [
          ['much / far / a lot', '큰 차이', 'This room is much larger than that one.'],
          ['a little / slightly', '작은 차이', 'This bag is a little heavier than that one.'],
          ['even / still', '한 단계 더 / 계속', 'This problem is even more difficult than the last one.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52w-a1',
        prompt: 'much의 역할로 가장 알맞은 것은?',
        sentence: 'This room is much larger than that one.',
        options: [
          '방의 수를 센다',
          'larger의 차이를 키운다',
          'than을 빼 버린다',
          '최상급으로 만든다',
        ],
        correctIndex: 1,
        explanation: 'much는 비교 대상이 아니라 larger가 나타내는 차이가 크다는 뜻을 더합니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-a2',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'This bag is a little heavier than that one.',
        options: [
          '두 가방의 무게가 완전히 같다',
          '이 가방이 훨씬 가볍다',
          '이 가방이 가장 무겁다',
          '이 가방이 조금 더 무겁다',
        ],
        correctIndex: 3,
        explanation: 'a little heavier는 “조금 더 무거운” 작은 차이를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-a3',
        prompt: 'even을 가장 잘 설명한 것은?',
        sentence: 'This problem is even more difficult than the last one.',
        options: [
          '이미 높은 비교 정도를 한 단계 더 강조한다',
          'difficult를 명사로 만든다',
          '두 문제의 난도가 같음을 나타낸다',
          '과거시제를 만든다',
        ],
        correctIndex: 0,
        explanation: 'even은 이미 높은 비교 정도를 한 단계 더 강조합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2–3. 차이의 양 · 배수 + as + 원급 + as',
    paragraphs: [
      '<<Mina is three years older than Jisu.>>  →  three years는 Mina와 Jisu의 나이 차이를 직접 나타냅니다.',
      '<<This table is twenty centimeters longer than that one.>>  →  twenty centimeters는 두 탁자의 길이 차이입니다.',
      '<<This suitcase is five kilograms heavier than mine.>>  →  five kilograms는 무게의 차이를 나타냅니다.',
      '비교급 앞의 수량은 비교 대상 그 자체의 전체 수량을 말하는 것이 아니라, 두 대상 사이에 얼마나 차이가 나는지를 나타냅니다.',
      '<<This room is twice as large as that one.>>  →  as large as의 같은 기준을 그대로 두고 twice를 앞에 놓아 크기의 배수를 나타냅니다. 크기가 두 배이다.',
      '<<This box is three times as heavy as that one.>>  →  heavy라는 같은 기준에서 무게가 세 배임을 나타냅니다.',
      '<<This ticket is twice as expensive as the old one.>>  →  expensive라는 가격 기준에서 두 배의 정도를 나타냅니다.',
      '이 단원에서는 twice / three times + as + 원급 + as를 기본형으로 사용합니다. “three times bigger than”처럼 배수와 비교급을 직접 결합한 표현은 핵심 형태로 사용하지 않습니다.',
      '한 줄 정리 : 수량 + 비교급은 두 대상 사이의 차이를 직접 재고, 배수 + as + 원급 + as는 같은 비교 기준을 유지한 채 몇 배인지를 나타냅니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '얼마나 · 몇 배',
        afterParagraphIndex: 3,
        headers: ['형태', '하는 일', '예문'],
        rows: [
          ['수량 + 비교급', '두 대상 사이의 차이', 'Mina is three years older than Jisu.'],
          ['twice as + 원급 + as', '전체 정도가 두 배', 'This room is twice as large as that one.'],
          ['three times as + 원급 + as', '전체 정도가 세 배', 'This box is three times as heavy as that one.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52w-a4',
        prompt: 'three years가 나타내는 것은?',
        sentence: 'Mina is three years older than Jisu.',
        options: ['Mina의 전체 나이', 'Jisu의 전체 나이', '두 사람의 나이 차이', '세 사람의 나이'],
        correctIndex: 2,
        explanation: 'three years는 두 사람 사이의 나이 차이입니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-a5',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'This room is twice as large as that one.',
        options: [
          '두 방의 크기가 같다',
          '이 방의 크기가 저 방의 두 배이다',
          '이 방이 저 방보다 두 배 “더” 커서 세 배라는 뜻이다',
          '두 방을 비교하지 않는다',
        ],
        correctIndex: 1,
        explanation: 'twice as large as는 전체 크기가 두 배라는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-a6',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'This box is three times as heavy as that one.',
        options: [
          'heavy를 더 무거운 비교가 아니라 최상급으로 바꾸어 읽는다',
          '무게의 배수가 아니라 상자의 개수가 세 개라는 뜻이라고 본다',
          'that one이 빠져 있어 비교 대상이 생략된 문장이다',
          '같은 무게 기준에서 이 상자의 무게가 세 배임을 나타낸다',
        ],
        correctIndex: 3,
        explanation: 'three times as heavy as는 같은 무게 기준에서 세 배의 정도를 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4–5. than 뒤의 생략 · 소유격 / that / those',
    paragraphs: [
      '<<Mina is taller than Jisu is.>>  →  than 뒤에 Jisu is가 남아 있어 Jisu도 같은 기준(tall)으로 비교된다는 점이 더 분명합니다.',
      '<<Mina is taller than Jisu.>>  →  무엇을 비교하는지 분명하므로 반복되는 is를 줄일 수 있습니다.',
      '<<Joon works harder than Mina does.>>  →  does는 앞의 works를 반복하지 않기 위해 대신합니다. 문맥이 분명하면 does까지 줄일 수 있습니다.',
      '생략의 기준은 “짧게 쓸 수 있는가”가 아니라, 줄인 뒤에도 비교 대상과 기준이 분명한가입니다.',
      '<<Mina\'s bag is heavier than Jisu\'s.>>  →  Jisu\'s는 Jisu\'s bag을 반복하지 않고 나타냅니다.',
      '<<The population of Seoul is larger than that of Busan.>>  →  that은 앞의 단수명사 population을 대신합니다. 불가산명사를 반복하지 않을 때도 that을 사용할 수 있습니다.',
      '<<The houses in this town are older than those in the new town.>>  →  those는 앞의 복수명사 houses를 대신합니다.',
      'that / those는 비교급 자체를 만드는 표현이 아닙니다. 같은 명사를 반복하지 않으면서 비교 대상을 정확히 맞추기 위한 대용 표현입니다.',
      '한 줄 정리 : than 뒤의 절은 비교 관계가 분명하면 반복되는 동사를 줄일 수 있고, 단수·불가산은 that, 복수는 those, 사람의 소유물은 소유격만 남겨 나타내기도 합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '반복을 줄이는 방법',
        afterParagraphIndex: 3,
        headers: ['형태', '대신하는 것', '예문'],
        rows: [
          ['소유격', '소유물 명사', "Mina's bag is heavier than Jisu's."],
          ['that', '단수·불가산 명사', 'The population of Seoul is larger than that of Busan.'],
          ['those', '복수 명사', 'The houses here are older than those in the new town.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52w-a7',
        prompt: 'Jisu\'s가 대신하는 내용은?',
        sentence: "Mina's bag is heavier than Jisu's.",
        options: ["Jisu's bag", "Mina's bag", 'Jisu', 'heavier'],
        correctIndex: 0,
        explanation: 'Jisu\'s는 Jisu\'s bag을 반복하지 않고 대신합니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-a8',
        prompt: 'that이 대신하는 말은?',
        sentence: 'The population of Seoul is larger than that of Busan.',
        options: ['Seoul', 'Busan', 'population', 'larger'],
        correctIndex: 2,
        explanation: 'that은 앞의 단수명사 population을 반복하지 않도록 대신합니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-a9',
        prompt: 'those가 쓰인 이유로 가장 알맞은 것은?',
        sentence: 'The houses here are older than those in the new town.',
        options: [
          'older라는 비교급의 정도 차이를 강조하기 위해서이다',
          '앞의 복수명사 houses를 반복하지 않기 위해서이다',
          'than 자리에 those를 넣어 비교어를 대신하기 위해서이다',
          'older를 최상급 most old로 만들기 위해서이다',
        ],
        correctIndex: 1,
        explanation: 'those는 앞의 복수명사 houses를 반복하지 않기 위한 대용 표현입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 최상급을 더 정확하게 · one of the / the second',
    paragraphs: [
      '<<Mina is one of the tallest students in her class.>>  →  “가장 ~한 여러 대상 가운데 하나”이므로 one of the 뒤에는 최상급과 복수명사가 이어집니다.',
      '<<This is one of the most useful books in the library.>>  →  가장 유용한 책이 하나만 있다는 뜻이 아니라, 가장 높은 범위에 속하는 여러 책 중 하나라는 뜻입니다.',
      '<<Joon is the second tallest student in his class.>>  →  the second + 최상급은 비교 범위 안의 순위를 나타냅니다.',
      '<<This is the second largest room in the building.>>  →  second가 순위를, largest가 같은 비교 기준에서 두 번째 위치를 나타냅니다.',
      'one of the + 최상급에서는 뒤 명사가 복수형이라는 점을 함께 확인합니다. 한 명이나 한 개를 고르는 표현이지만, 그 하나가 속해 있는 집단은 여러 대상이기 때문입니다.',
      '한 줄 정리 : one of the + 최상급 + 복수명사는 “가장 ~한 것들 중 하나”, the second + 최상급은 “두 번째로 ~한” 순위를 나타냅니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '최상급의 확장',
        headers: ['형태', '의미', '예문'],
        rows: [
          [
            'one of the + 최상급 + 복수',
            '가장 ~한 것들 중 하나',
            'Mina is one of the tallest students in her class.',
          ],
          [
            'the second + 최상급',
            '두 번째로 ~한',
            'Joon is the second tallest student in his class.',
          ],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 최종 판단 순서',
    paragraphs: [
      '무엇과 무엇을 비교하는지 비교 대상을 찾고, 어떤 성질·방식·수량이 비교 기준인지 확인합니다.',
      '단순한 비교인지, 차이의 크기(much / slightly 등)를 더 말하는지 확인합니다.',
      '비교급 앞에 수량이 있다면 전체 수량이 아니라 두 대상 사이의 차이인지 확인합니다.',
      'twice / three times가 있다면 as + 원급 + as와 연결되어 몇 배의 정도를 나타내는지 봅니다.',
      'than 뒤의 절에서 반복되는 동사가 생략되었거나 do / does / did로 대신되었는지, 소유격·that·those가 앞의 비교 대상을 대신하는지 확인합니다.',
      '최상급 앞에 one of the / the second가 있다면 집단 속 하나인지, 범위 안의 순위인지 확인합니다.',
      '한 줄 정리 : 비교 대상 → 기준 → 차이의 크기/양 → 배수 → 생략·대용 → 최상급의 범위와 순위 순서로 읽으면 확장된 비교 표현도 한 체계 안에서 이해할 수 있습니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: [
          '비교 대상',
          '기준',
          '차이의 크기 / 양',
          '배수',
          '생략 · 대용',
          '범위와 순위',
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52w-b1',
        prompt: 'much가 나타내는 것은?',
        sentence: 'This bag is much heavier than that one.',
        options: ['가방의 개수', '과거시제', '무게 차이가 큼', '최상급'],
        correctIndex: 2,
        explanation: 'much는 무게 차이가 큼을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-b2',
        prompt: 'five centimeters는 무엇인가?',
        sentence: 'Mina is five centimeters taller than Jisu.',
        options: ['두 사람의 키 차이', 'Mina의 전체 키', 'Jisu의 전체 키', '두 사람의 나이 차이'],
        correctIndex: 0,
        explanation: 'five centimeters는 두 사람의 키 차이입니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-b3',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'This room is twice as large as that one.',
        options: [
          '이 방이 두 배 더 커서 세 배라는 뜻이다',
          '두 방의 크기가 같다',
          'large가 최상급이다',
          '이 방의 크기가 저 방의 두 배이다',
        ],
        correctIndex: 3,
        explanation: 'twice as large as는 전체 크기가 두 배라는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-b4',
        prompt: 'does의 역할은?',
        sentence: 'Joon works harder than Mina does.',
        options: [
          'Mina를 대신한다',
          'works의 반복을 대신한다',
          'harder를 최상급으로 만든다',
          'than을 대신한다',
        ],
        correctIndex: 1,
        explanation: 'does는 앞의 works를 반복하지 않도록 대신합니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-b5',
        prompt: 'Jisu\'s가 대신하는 것은?',
        sentence: "Mina's score is higher than Jisu's.",
        options: ['Jisu', "Mina's score", "Jisu's score", 'higher'],
        correctIndex: 2,
        explanation: 'Jisu\'s는 Jisu\'s score를 대신합니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-b6',
        prompt: 'that의 역할은?',
        sentence: 'The population of Seoul is larger than that of Busan.',
        options: [
          '앞의 도시 이름 Seoul을 반복하지 않도록 대신한다',
          '비교급 larger를 더 세게 강조하려고 쓰인 말이다',
          '뒤의 도시 이름 Busan을 반복하지 않도록 대신한다',
          'population을 반복하지 않도록 대신한다',
        ],
        correctIndex: 3,
        explanation: 'that은 population을 반복하지 않도록 대신합니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-b7',
        prompt: 'those가 대신하는 것은?',
        sentence: 'The houses here are older than those in the new town.',
        options: ['houses', 'town', 'older', 'here'],
        correctIndex: 0,
        explanation: 'those는 복수명사 houses를 대신합니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-b8',
        prompt: 'students가 복수형인 이유는?',
        sentence: 'Mina is one of the tallest students in her class.',
        options: [
          'Mina라는 사람 자체가 여러 명이라서 복수라고 보기 때문이다',
          '가장 키가 큰 여러 학생의 집단 중 한 명을 가리키기 때문이다',
          'tallest가 복수 형태라서 students도 복수이기 때문이다',
          'class가 복수 명사라서 students도 복수이기 때문이다',
        ],
        correctIndex: 1,
        explanation: '여러 tallest students 가운데 한 명을 가리키므로 복수명사가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-b9',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'Joon is the second tallest student in his class.',
        options: [
          'Joon은 가장 키가 작다',
          'Joon과 다른 학생의 키가 같다',
          'Joon은 두 번째로 키가 작다',
          'Joon은 반에서 두 번째로 키가 크다',
        ],
        correctIndex: 3,
        explanation: 'the second tallest는 범위 안에서 두 번째로 키가 크다는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-b10',
        prompt: '비교2의 문장을 읽는 가장 좋은 출발점은?',
        sentence: '출발점',
        options: [
          '비교 대상과 기준을 먼저 찾고 추가된 차이·배수·생략 정보를 확인한다',
          'much 같은 강조어가 있는지만 먼저 세고 비교 내용은 나중에 본다',
          'than 뒤에 남은 말은 분명한지 따지지 않고 모두 생략하고 읽는다',
          '숫자가 하나라도 보이면 차이의 양인지 따지지 않고 모두 배수로 읽는다',
        ],
        correctIndex: 0,
        explanation: '형태보다 먼저 비교 대상과 기준을 확인한 뒤 추가 정보를 읽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 차이 · 배수 · 생략',
    paragraphs: [
      '차이의 정도, 차이의 양, 배수, than 뒤의 대용을 문장 전체에서 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52w-g1',
        prompt: '“훨씬 더 빠르다”에 알맞은 것은?',
        sentence: 'This car is ___ faster than the old one.',
        options: ['a little', 'much', 'as', 'the'],
        correctIndex: 1,
        explanation: 'much는 비교급 faster의 차이를 크게 강조합니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g2',
        prompt: '“조금 더 무겁다”에 알맞은 것은?',
        sentence: 'This bag is ___ heavier than mine.',
        options: ['far', 'most', 'even', 'slightly'],
        correctIndex: 3,
        explanation: 'slightly는 작은 차이를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina is three years ___ than Jisu.',
        options: ['older', 'oldest', 'old', 'more old'],
        correctIndex: 0,
        explanation: '수량 뒤에는 비교급 older가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'This table is twenty centimeters ___ than that one.',
        options: ['longest', 'long', 'longer', 'most long'],
        correctIndex: 2,
        explanation: '20센티미터라는 차이 뒤에 longer가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g5',
        prompt: '“두 배 크기이다”에 알맞은 것은?',
        sentence: 'This room is ___ as large as that one.',
        options: ['more', 'twice', 'much', 'second'],
        correctIndex: 1,
        explanation: 'twice as large as가 “크기가 두 배”를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g6',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'This box is three times as ___ as that one.',
        options: ['heavier', 'heaviest', 'more heavy', 'heavy'],
        correctIndex: 3,
        explanation: '배수 + as + 원급 + as이므로 heavy를 사용합니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g7',
        prompt: '반복되는 be동사를 남겨 완전한 관계를 만들 때 알맞은 것은?',
        sentence: 'Mina is taller than Jisu ___.',
        options: ['is', 'does', 'has', 'taller'],
        correctIndex: 0,
        explanation: 'than Jisu is처럼 be동사를 남길 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g8',
        prompt: '앞의 studies를 대신할 말은?',
        sentence: 'Joon studies harder than Mina ___.',
        options: ['is', 'has', 'does', 'study'],
        correctIndex: 2,
        explanation: 'does는 앞의 studies를 대신합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · that / those · 최상급 확장',
    paragraphs: [
      '대용 표현과 one of the / the second를 문장 전체에서 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52w-g9',
        prompt: '생략된 명사는?',
        sentence: "Mina's bag is heavier than Jisu's.",
        options: ['Mina', 'bag', 'Jisu', 'heavier'],
        correctIndex: 1,
        explanation: 'Jisu\'s에서 반복 생략된 명사는 bag입니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g10',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The population of Seoul is larger than ___ of Busan.',
        options: ['that', 'those', 'it', 'them'],
        correctIndex: 0,
        explanation: 'that은 앞의 단수명사 population을 반복하지 않도록 대신합니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g11',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The houses here are newer than ___ across the river.',
        options: ['that', 'it', 'this', 'those'],
        correctIndex: 3,
        explanation: 'those는 복수명사 houses를 대신합니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g12',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina is one of the ___ students in her class.',
        options: ['taller', 'more tall', 'tallest', 'tall'],
        correctIndex: 2,
        explanation: 'one of the 뒤에는 최상급 tallest가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g13',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'This is one of the most useful ___ in the library.',
        options: ['book', 'books', 'a book', 'booking'],
        correctIndex: 1,
        explanation: 'one of the + 최상급 뒤의 집단 명사는 복수형 books입니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g14',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Joon is the ___ tallest student in his class.',
        options: ['more', 'most', 'twice', 'second'],
        correctIndex: 3,
        explanation: 'the second + 최상급으로 순위를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52w-g15',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: '비교2의 원리',
        options: [
          'much / slightly는 비교 대상이 아니라 비교급의 차이 정도를 조절한다',
          'twice as large as는 두 배 더 커서 항상 세 배를 뜻한다',
          'that / those는 비교급을 만드는 접미사이다',
          'one of the 뒤 최상급 명사는 항상 단수형이다',
        ],
        correctIndex: 0,
        explanation: 'much / slightly는 비교급이 나타내는 차이의 정도를 조절합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '비교2에서는 “더 ~하다”만 찾지 않습니다. 비교 대상과 기준을 먼저 확인한 뒤, 차이의 크기·정확한 양·배수·생략·대용 표현·최상급의 순위를 문장 전체에서 판단합니다.',
    ],
  ),
];
