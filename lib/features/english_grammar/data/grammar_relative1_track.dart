import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 관계대명사1 · 관계대명사의 원리
/// 원고: Downloads/59_관계대명사1_관계대명사의원리_내용정리_개정최종본.docx
/// 맵 unitIndex 138 · IDs: E-GR-D-52J-T/P
/// Word 헤더 앱 맵 59 · E-GR-B-42 는 쓰지 않음.
/// 순환1 B-24 관계절(맵 49)과 순환3 D-12~ 관계사 심화는 유지.

const grammarRelative1Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52J-T',
    unitIndex: 61,
    kind: GrammarNodeKind.theory,
    titleKo: '61 관계대명사1',
    subtitleKo: '명사를 문장으로 설명하다 · 관계대명사의 원리',
    goalKo:
        '명사를 한 단어가 아니라 주어와 동사를 가진 절로 설명할 수 있음을 이해합니다. '
        '중심 서술은 유지하고 특정 명사에 설명을 붙이며, '
        '관계대명사는 앞 명사와 뒤 절을 연결하면서 뒤 절 안에서도 한 자리를 맡습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52J-P',
    unitIndex: 61,
    kind: GrammarNodeKind.practice,
    titleKo: '61 연습문제',
    subtitleKo: '관계절로 명사 설명 작문',
    goalKo: '중심 문장을 먼저 두고, 필요한 정보를 명사 설명으로 넣습니다.',
  ),
];

const d52jGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '관계절',
    definition: '앞 명사를 뒤에서 설명하는 절입니다. The boy who is running is my brother.',
  ),
  GrammarGlossaryEntry(
    term: '선행사',
    definition: '관계절의 설명을 받는 앞의 명사. who is running의 선행사는 The boy입니다.',
  ),
  GrammarGlossaryEntry(
    term: '관계대명사',
    definition: '선행사와 관계절을 연결하고, 뒤 절 안에서도 주체나 대상 자리를 맡는 말입니다. who / that / which.',
  ),
  GrammarGlossaryEntry(
    term: '뒤 절의 빈자리',
    definition: '앞 명사가 원래 그 절에서 맡던 자리가 선행사와 연결되므로 같은 명사를 반복하지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: '명사절 that vs 관계 that',
    definition: '명사절 that은 내용 전체를 명사 자리에 둡니다. 관계 that은 앞 명사를 뒤 절로 설명합니다.',
  ),
];

final d52jTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '명사를 한 단어가 아니라 주어와 동사를 가진 절 전체로 설명할 수 있음을 이해합니다.',
      '관계절을 사용하면 중심 문장은 유지하면서 특정 명사에 필요한 설명을 붙일 수 있습니다.',
      '문장의 중심 서술과 명사를 설명하는 관계절을 구분해 읽습니다.',
      '관계절의 설명을 받는 앞 명사를 찾고, 이를 선행사라는 용어와 연결합니다.',
      '관계대명사가 앞 명사와 뒤 절을 연결하면서 뒤 절 안에서도 하나의 역할을 맡는다는 원리를 이해합니다.',
      '한 줄 정리 : 관계대명사는 앞 명사를 뒤의 절과 연결해 설명합니다. 동시에 뒤 절 안에서 앞 명사와 연결된 주체나 대상의 역할도 맡습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '관계대명사는 단순히 두 문장을 합치는 기술이 아닙니다. 한 내용을 중심 문장으로 두고, 다른 내용을 특정 명사를 설명하는 수식어로 넣어 정보의 층을 만드는 방법입니다.',
      '<<The boy who is running in the playground is my brother.>>  →  중심 서술: The boy is my brother. / 명사 설명: who is running in the playground',
      '화자가 중심적으로 말하는 내용은 ‘그 소년은 내 남동생이다’이고, ‘운동장에서 뛰고 있는’은 어떤 소년인지 알려 주는 설명입니다.',
      '관계절이 항상 중요하지 않은 정보라는 뜻은 아닙니다. <<Students who study regularly improve faster.>>처럼 빼면 가리키는 범위가 달라질 수 있습니다.',
      '한 줄 정리 : 관계절은 중심 서술과 다른 층에서 명사를 설명하며, 때로는 그 명사의 범위를 결정하는 중요한 정보가 됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 명사를 더 자세히 설명하고 싶을 때',
    paragraphs: [
      '<<the boy>>  →  명사만 있는 기본 표현',
      '<<the tall boy>>  →  형용사 tall이 boy를 설명합니다.',
      '<<the boy who is running>>  →  who is running이라는 절 전체가 boy를 설명합니다.',
      '명사를 설명하는 것은 형용사 한 단어만의 일이 아닙니다. 주어와 동사를 가진 절 전체도 명사 뒤에서 설명 역할을 할 수 있습니다.',
      '한 줄 정리 : 명사는 한 단어뿐 아니라 절 전체의 설명을 받을 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 중심 문장과 관계절을 구분해서 읽기',
    paragraphs: [
      '두 문장: <<The boy is running in the playground. He is my brother.>>  →  각 정보가 독립된 문장으로 제시됩니다.',
      '관계절: <<The boy who is running in the playground is my brother.>>  →  중심 문장을 유지하고 특정 명사에 설명을 붙입니다.',
      '<<The book that I bought yesterday was expensive.>>  →  중심 뼈대: The book was expensive. / 관계절: that I bought yesterday',
      '<<The girl who sings well is my sister.>>  →  중심 뼈대: The girl is my sister. / 관계절: who sings well',
      '긴 문장을 읽을 때 관계절을 잠시 괄호처럼 묶어 두면 중심 문장의 주어와 동사를 찾기가 쉬워집니다.',
      '한 줄 정리 : 먼저 중심 문장을 찾고, 관계절은 어느 명사를 설명하는지 따로 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52j-a1',
        prompt: '중심 뼈대는?',
        sentence: 'The book that I bought yesterday was expensive.',
        options: [
          'The book was expensive.',
          'I bought yesterday.',
          'that I bought.',
          'yesterday was expensive.',
        ],
        correctIndex: 0,
        explanation: 'that I bought yesterday는 book을 설명하는 관계절입니다.',
      ),
      GrammarMcProblem(
        id: 'd52j-a2',
        prompt: '명사 설명 부분은?',
        sentence: 'The girl who sings well is my sister.',
        options: ['The girl', 'who sings well', 'is my sister', 'my sister'],
        correctIndex: 1,
        explanation: 'who sings well이 girl을 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd52j-a3',
        prompt: '관계절을 사용하는 중요한 이유로 가장 알맞은 것은?',
        sentence: 'The boy who is running is my brother.',
        options: [
          '가진 정보를 모두 같은 무게로 한 줄에 나란히 나열하기 위해',
          '중심 문장을 유지하면서 특정 명사에 설명을 붙이기 위해',
          '학생의 긴 문장을 반드시 더 짧은 한 문장으로 만들기 위해',
          '관계절 안에서 시제만 지우고 나머지를 단순하게 만들기 위해',
        ],
        correctIndex: 1,
        explanation: '관계절은 중심과 설명을 층으로 나눕니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 설명받는 명사 · 선행사',
    paragraphs: [
      '<<The boy who is running is my brother.>>  →  who is running이 설명하는 명사 The boy가 선행사입니다.',
      '학교 문법에서는 관계절의 설명을 받는 앞의 명사를 ‘선행사’라고 합니다.',
      '관계절은 선행사를 뒤에서 설명하는 절이고, 관계대명사는 선행사와 관계절을 연결하면서 관계절 안에서도 역할을 맡습니다.',
      '용어보다 먼저 ‘뒤 절이 어떤 명사를 설명하지?’를 찾고, 그 명사에 선행사라는 이름을 붙이는 방식이 좋습니다.',
      '한 줄 정리 : 선행사는 관계절이 설명하는 앞의 명사입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52j-b1',
        prompt: '선행사는?',
        sentence: 'The boy who is running is my brother.',
        options: ['who', 'running', 'The boy', 'my brother'],
        correctIndex: 2,
        explanation: 'who is running의 설명을 받는 명사가 The boy입니다.',
      ),
      GrammarMcProblem(
        id: 'd52j-b2',
        prompt: '선행사의 뜻으로 가장 알맞은 것은?',
        sentence: 'The book that I bought is interesting.',
        options: [
          '관계절 안의 동사',
          '관계절이 설명하는 앞의 명사',
          '문장의 모든 주어',
          '접속사 뒤의 명사',
        ],
        correctIndex: 1,
        explanation: '관계절의 설명을 받는 앞 명사입니다.',
      ),
      GrammarMcProblem(
        id: 'd52j-b3',
        prompt: '관계절의 기본 역할은?',
        sentence: 'The girl who sings well is my sister.',
        options: [
          '앞 명사를 설명',
          '시제를 과거로 변경',
          '전치사를 대신함',
          '문장 전체를 질문으로 만듦',
        ],
        correctIndex: 0,
        explanation: '관계절은 앞 명사를 뒤에서 설명합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 관계대명사는 단순한 연결 표지가 아니다',
    paragraphs: [
      '<<The boy that I met was kind.>>  →  that은 boy와 뒤 절을 연결하면서, I met ___의 대상 자리와도 연결됩니다.',
      '뒤 절만 보면 I met ___처럼 ‘누구를 만났는가?’라는 대상 자리가 필요합니다. 그 자리는 앞의 the boy와 연결됩니다.',
      '관계절 뒤가 ‘불완전하다’고 외우기보다, 왜 그 자리가 비어 있는지 이해하는 것이 중요합니다. 원래 뒤 절 안에 있던 명사 역할이 앞의 선행사와 연결되었기 때문에 같은 명사를 반복하지 않습니다.',
      '한 줄 정리 : 관계절의 빈자리는 앞의 선행사가 원래 그 절 안에서 맡던 자리와 연결되었기 때문에 생깁니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 뒤 절에서 주체인 경우와 대상인 경우',
    paragraphs: [
      '주체: <<The girl who sings well is my sister.>>  →  누가 노래하나? the girl. who가 뒤 절의 주체 자리.',
      '주체: <<The dog that runs fast is mine.>>  →  누가 달리나? the dog.',
      '대상: <<The book that I bought is interesting.>>  →  내가 무엇을 샀나? the book. that이 목적어 자리와 연결.',
      '대상: <<The boy who I met was kind.>>  →  내가 누구를 만났나? the boy.',
      '이 단원에서는 주격·목적격이라는 이름을 외우기보다, 뒤 절에서 앞 명사가 주체인지 대상인지 찾는 데 집중합니다.',
      '한 줄 정리 : 뒤 절에서 ‘누가?’이면 주체, ‘누구를/무엇을?’이면 대상 역할입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52j-c1',
        prompt: 'who는 뒤 절에서 어떤 역할인가?',
        sentence: 'The girl who sings well is my sister.',
        options: ['주체', '대상', '장소', '시간'],
        correctIndex: 0,
        explanation: '누가 노래하나? → the girl입니다.',
      ),
      GrammarMcProblem(
        id: 'd52j-c2',
        prompt: 'that이 연결하는 빈자리는?',
        sentence: 'The book that I bought is interesting.',
        options: ['bought의 주어', 'bought의 목적어', 'interesting의 보어', 'is의 주어'],
        correctIndex: 1,
        explanation: 'I bought ___에서 무엇을 샀는가의 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'd52j-c3',
        prompt: '관계대명사 뒤 절에 선행사와 연결된 빈자리가 생기는 이유는?',
        sentence: 'The book that I bought was expensive.',
        options: [
          '명사를 실수로 빼서 구멍이 나서',
          '선행사가 절 안의 빈자리와 연결되어서',
          '시제가 없어서 자리가 비어서',
          '접속사가 두 개라 자리가 비어서',
        ],
        correctIndex: 1,
        explanation: '앞 명사와 뒤 절 안의 자리가 관계대명사로 연결됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 형용사·분사와 관계절 · 모두 명사를 설명한다',
    paragraphs: [
      '<<a kind boy>>  →  형용사 kind가 boy를 설명합니다.  <<a boy who helps others>>  →  절 전체가 boy를 설명합니다.',
      '관계절은 명사를 설명하므로 학교 문법에서는 형용사절이라고 부르기도 합니다. 핵심은 이름보다 역할입니다.',
      '<<the running boy>> / <<the boy who is running>>  /  <<the book written by him>> / <<the book that he wrote>>',
      '같은 명사를 설명하더라도 영어에는 여러 구조가 있습니다. 이 단원에서는 서로 바꾸는 규칙보다 ‘무엇이 중심이고 무엇이 명사 설명인가’를 읽는 데 집중합니다.',
      '한 줄 정리 : 분사도 관계절도 명사를 설명할 수 있지만, 관계절은 주어와 동사를 가진 절이라는 점이 다릅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 명사절 that과 관계대명사 that',
    paragraphs: [
      '<<I know that he is honest.>>  →  that he is honest 전체가 know의 목적어입니다. 앞에 설명받는 명사가 필수이지 않고, 뒤 절 he is honest는 자체 구조가 완성됩니다.',
      '<<The book that I bought was expensive.>>  →  that I bought가 앞의 book을 설명합니다. 선행사가 있고, I bought ___처럼 선행사와 연결된 자리가 있습니다.',
      '학교 문제에서 ‘완전한 절 / 불완전한 절’을 단서로 쓰기도 하지만, 먼저 왜 그런 차이가 생기는지 이해해야 합니다. ‘관계대명사 뒤는 불완전하다’는 결과를 설명하는 보조 규칙입니다.',
      '<<I put the book on the desk.>>에서 the book을 앞으로 꺼내 the book that I put ___ on the desk라고 해 봐요. I와 put이 모두 보여도 ‘무엇을 놓았는지’에 해당하는 자리가 비어 있어요. 그 자리가 앞의 the book과 연결돼요.',
      '주절로 홀로 쓸 수 있는가와 절 안의 필수 자리가 모두 채워졌는가는 서로 다른 질문이에요. when I walked home은 빈자리는 없지만 홀로 쓰지 않고, that I put ___ on the desk는 put이 요구하는 ‘무엇을’ 자리가 비어 있어요.',
      '한 줄 정리 : 명사절 that은 내용을 명사 자리로 넣고, 관계대명사 that은 앞 명사를 뒤 절로 설명합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52j-d1',
        prompt: 'that절 역할은?',
        sentence: 'I know that he is honest.',
        options: ['know의 목적어 명사절', 'boy를 설명하는 관계절', '시간 부사절', '전치사구'],
        correctIndex: 0,
        explanation: 'that he is honest 전체가 know의 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52j-d2',
        prompt: 'that절 역할은?',
        sentence: 'The book that I bought was expensive.',
        options: ['book을 설명하는 관계절', 'know의 목적어', '이유 부사절', '주어절'],
        correctIndex: 0,
        explanation: 'that I bought가 앞의 book을 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd52j-d3',
        prompt: '명사절 that과 관계대명사 that을 구분하는 가장 좋은 기준은?',
        sentence: 'I know that he came. / the book that I bought',
        options: [
          'that의 발음이 다른지',
          '절의 역할과 안의 구조',
          '문장 길이가 다른지',
          '쉼표가 있는지만',
        ],
        correctIndex: 1,
        explanation: '명사 자리인지, 앞 명사 설명인지와 선행사 연결 자리를 함께 봅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '관계대명사는 한 내용을 중심 문장으로 두면서, 특정 명사를 뒤의 절로 자세히 설명합니다.',
      '이때 관계대명사는 앞의 선행사와 뒤 관계절을 연결하고, 뒤 절 안에서도 그 선행사가 원래 맡았던 주체나 대상의 자리와 연결됩니다.',
      '빈자리를 외우지 말고, 그 자리가 어떤 선행사와 연결되는지 찾습니다.',
      '다음 단원 관계대명사2에서는 선행사를 보고 who / which / that을 고릅니다.',
    ],
  ),
];
