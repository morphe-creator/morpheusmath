import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 접속사3 · 종속접속사의 원리
/// 원고: Downloads/52_접속사3_종속접속사의원리_내용정리_개정최종본.docx
/// 맵 unitIndex 131 · IDs: E-GR-D-52C-T/P
/// Word 헤더 앱 맵 52 · E-GR-B-36 는 쓰지 않음.

const grammarCoordConj3Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52C-T',
    unitIndex: 54,
    kind: GrammarNodeKind.theory,
    titleKo: '54 접속사3',
    subtitleKo: '종속접속사의 원리 · 중심 내용에 이유와 양보를 연결하다',
    goalKo:
        '등위접속사가 같은 수준의 내용을 잇는 것과 달리, '
        '종속접속사는 한 절을 다른 절의 이유·배경·양보 역할로 연결함을 이해합니다. '
        'because와 so, although와 but이 비슷한 사건을 말해도 연결 방식은 다릅니다. '
        'because + so, although + but을 같은 관계에 겹쳐 쓰지 않는 이유를 구조로 익힙니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52C-P',
    unitIndex: 54,
    kind: GrammarNodeKind.practice,
    titleKo: '54 연습문제',
    subtitleKo: '이유·양보 종속절과 등위 연결 작문',
    goalKo: '두 절이 같은 급인지, 한 절이 이유나 양보 배경인지 먼저 보고 문장을 세웁니다.',
  ),
];

const d52cGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '종속접속사',
    definition: '주어와 동사가 있는 한 절을 다른 절의 이유·배경·양보 역할로 잇는 말입니다. because / although / though.',
  ),
  GrammarGlossaryEntry(
    term: '중심 절',
    definition: '문장의 중심 내용. 종속절이 이유나 배경을 붙이는 대상입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'because / so',
    definition: 'because는 이유절을 만들고, so는 앞 내용의 결과를 대등하게 잇습니다. 같은 관계를 겹쳐 쓰지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: 'although / but',
    definition: 'although는 한 절을 양보 배경으로 만들고, but은 두 절을 같은 수준에서 대비합니다.',
  ),
  GrammarGlossaryEntry(
    term: 'because of',
    definition: '뒤에 명사 덩어리가 옵니다. because 뒤의 주어+동사 절과 구조를 가른다.',
  ),
];

final d52cTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '등위접속사가 같은 수준의 내용을 잇는 것과 달리, 종속접속사는 한 절을 다른 절의 이유·배경·양보 같은 역할로 연결합니다.',
      'because는 이유를 나타내는 절을, although / though는 예상과 어긋나는 배경을 나타내는 절을 만듭니다.',
      '종속접속사 뒤에도 주어와 동사가 있는 하나의 절이 옵니다.',
      'so와 because, but과 although가 비슷한 사건을 말해도 문장을 연결하는 방식은 다릅니다.',
      '종속절이 앞이나 뒤에 놓일 수 있으며, 앞에 오면 보통 쉼표로 중심 절과 경계를 보여 줍니다.',
      '표준적인 학교 문법에서는 because와 so, although와 but을 같은 관계에 겹쳐 쓰지 않습니다.',
      '한 줄 정리 : 종속접속사는 주어와 동사를 가진 한 절을 다른 절의 이유·배경·양보 같은 역할로 연결합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '등위접속사에서는 두 내용이 같은 수준에서 나란히 연결되었습니다.',
      '<<I was tired, but I studied.>>  →  I was tired / I studied라는 두 절을 but이 대등하게 대비시킵니다.',
      '<<Although I was tired, I studied.>>  →  although I was tired가 중심 내용 I studied에 예상과 어긋나는 배경을 붙입니다.',
      '두 문장의 사건은 비슷하지만 연결 방식은 다릅니다. but은 두 절을 같은 수준에서 대비시키고, although는 한 절을 다른 절의 배경으로 연결합니다.',
      '한 줄 정리 : 비슷한 뜻이라도 접속사가 만드는 문장 관계는 서로 다를 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 등위 연결과 종속 연결은 무엇이 다를까?',
    paragraphs: [
      '<<It was raining, so I stayed home.>>  →  두 절을 so가 원인에서 결과로 대등하게 연결합니다.',
      '<<I stayed home because it was raining.>>  →  because it was raining가 I stayed home의 이유를 설명합니다.',
      '<<I was tired, but I studied.>>  →  두 내용을 대비합니다.',
      '<<Although I was tired, I studied.>>  →  종속접속사절 + 중심 절. 예상과 어긋나는 배경 + 중심 내용.',
      '종속절도 안쪽에는 주어와 동사가 있습니다. 다만 문장 전체에서는 중심 절의 이유나 배경 같은 역할을 합니다.',
      '한 줄 정리 : 등위는 같은 급을 연결하고, 종속은 한 절을 다른 절의 설명 역할로 연결합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52c-a1',
        prompt: 'but이 연결하는 관계는?',
        sentence: 'I was tired, but I studied.',
        options: [
          '한 절을 이유로 만듦',
          '두 절을 같은 수준에서 대비함',
          '명사를 연결함',
          '조건을 만듦',
        ],
        correctIndex: 1,
        explanation: 'but은 두 완전한 절을 대등하게 대비합니다.',
      ),
      GrammarMcProblem(
        id: 'd52c-a2',
        prompt: 'although I was tired의 역할은?',
        sentence: 'Although I was tired, I studied.',
        options: [
          '중심 절과 같은 수준의 두 번째 절',
          'I studied의 양보·대조 배경',
          '목적어',
          '주격보어',
        ],
        correctIndex: 1,
        explanation: 'although절은 중심 내용에 예상과 어긋나는 배경을 붙입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd52c-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '종속절 안에도 주어와 동사가 있을 수 있다.',
        correctIsO: true,
        explanation: '종속절도 절이므로 안쪽에는 주어와 동사가 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. because · 왜 그런가를 설명하다',
    paragraphs: [
      'because는 중심 내용이 왜 일어났는지를 설명하는 이유의 절을 연결합니다.',
      '<<I stayed home because it was raining.>>  →  중심 내용 I stayed home / 이유 because it was raining',
      '<<She smiled because she was happy.>>  →  왜 웃었나? because she was happy',
      'because 뒤의 it was raining, she was happy에는 각각 주어와 동사가 있습니다. because는 이유를 나타내는 하나의 절을 연결합니다.',
      '한 줄 정리 : because절은 중심 내용에 “왜?”라는 이유를 붙입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. although / though · 예상과 어긋나는 배경을 붙이다',
    paragraphs: [
      'although와 though는 어떤 상황이 있었지만 중심 내용은 그 예상대로 흘러가지 않았음을 보여 줍니다.',
      '<<Although I was tired, I studied.>>  →  피곤했다면 공부하지 않을 수도 있지만 실제 중심 내용은 I studied입니다.',
      '<<Though it was cold, we went outside.>>  →  추운 상황이 배경이고 중심 행동은 we went outside입니다.',
      'although와 though는 기본 의미가 매우 비슷합니다. 학습 단계에서는 둘 다 “~이지만 / ~임에도”의 양보·대조 배경을 만드는 접속사로 이해하면 충분합니다.',
      '한국어 번역보다 구조가 중요합니다. although / though 뒤에도 주어와 동사가 있는 절이 옵니다.',
      '한 줄 정리 : although / though절은 예상과 어긋나는 배경을 제시하고, 중심 내용은 다른 방향으로 이어집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. so와 because · 같은 사건을 어느 방향으로 연결할까?',
    paragraphs: [
      '<<It was raining, so I stayed home.>>  →  비가 옴 → 그 결과 집에 있음. 그래서 어떻게 되었나?',
      '<<I stayed home because it was raining.>>  →  집에 있었음 ← 그 이유는 비가 옴. 왜 그렇게 되었나?',
      '두 문장은 같은 상황을 말하지만 접속사의 역할은 다릅니다. so는 앞 절의 결과를 뒤 절에 이어 주고, because는 중심 내용의 이유를 설명하는 절을 만듭니다.',
      '이 차이를 알면 단순히 “그래서 / 때문에”라는 번역만 보고 접속사를 고르는 실수를 줄일 수 있습니다.',
      '한 줄 정리 : so는 결과를 이어 주고, because는 이유를 설명하는 절을 붙입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52c-b1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I stayed home ___ it was raining.',
        options: ['because', 'so', 'but', 'or'],
        correctIndex: 0,
        explanation: '뒤의 it was raining가 집에 있었던 이유를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd52c-b2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'It was raining, ___ I stayed home.',
        options: ['because', 'so', 'although', 'though'],
        correctIndex: 1,
        explanation: '앞의 상황에서 뒤의 결과가 이어집니다.',
      ),
      GrammarMcProblem(
        id: 'd52c-b3',
        prompt: 'because와 so의 차이를 가장 정확하게 설명한 것은?',
        sentence: 'because / so',
        options: [
          'because와 so는 방향이 달라도 언제나 서로 바꿔 쓸 수 있다',
          'because는 이유절을 만들고 so는 결과를 대등하게 연결한다',
          'because는 이유의 절이 아니라 명사만 서로 연결한다',
          'so는 대등한 결과 연결이 아니라 이유의 종속절을 만든다',
        ],
        correctIndex: 1,
        explanation: '같은 사건을 표현해도 연결 방향과 구조가 다릅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. but과 although · 둘 다 “하지만”인데 왜 구조가 다를까?',
    paragraphs: [
      '<<I was tired, but I studied.>>  →  두 완전한 절을 같은 수준에서 대비합니다.',
      '<<Although I was tired, I studied.>>  →  although I was tired가 중심 내용 I studied의 양보·대조 배경이 됩니다.',
      '한국어로 둘 다 “하지만”처럼 번역될 수 있어도 영어에서는 문장 구조가 다릅니다. 접속사의 한국어 뜻보다 앞뒤 절의 관계를 확인해야 합니다.',
      '한 줄 정리 : but은 두 절을 대비시키고, although는 한 절을 중심 내용의 배경으로 만듭니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52c-c1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: '___ I was tired, I studied.',
        options: ['Although', 'So', 'Or', 'Because of'],
        correctIndex: 0,
        explanation: '피곤한 상황을 양보·대조 배경으로 붙입니다.',
      ),
      GrammarMcProblem(
        id: 'd52c-c2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I was tired, ___ I studied.',
        options: ['because', 'but', 'although', 'though'],
        correctIndex: 1,
        explanation: '두 절을 같은 수준에서 대비합니다.',
      ),
      GrammarMcProblem(
        id: 'd52c-c3',
        prompt: '학교 문법에서 가장 자연스러운 문장은?',
        sentence: 'tired / studied',
        options: [
          'Although I was tired, but I studied.',
          'Although I was tired, I studied.',
          'Because I was tired, so I slept.',
          'Though I was tired, but I studied.',
        ],
        correctIndex: 1,
        explanation: 'although 자체가 이미 종속된 대비 관계를 표시하므로 but을 겹쳐 쓰지 않습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 종속절은 앞이나 뒤에 놓일 수 있다',
    paragraphs: [
      '<<Because it was raining, I stayed home.>>  →  이유의 절을 먼저 제시한 뒤 중심 내용을 말합니다.',
      '<<I stayed home because it was raining.>>  →  중심 내용을 먼저 말하고 뒤에서 이유를 설명합니다.',
      '<<Although I was tired, I studied.>>  →  배경을 먼저 제시합니다.',
      '<<I studied although I was tired.>>  →  중심 내용을 먼저 말하고 뒤에서 배경을 붙입니다.',
      '종속절이 앞에 오면 일반적으로 종속절 뒤에 쉼표를 써서 중심 절과 경계를 보여 줍니다. 종속절이 뒤에 올 때는 기본적인 짧은 문장에서는 보통 쉼표를 쓰지 않습니다.',
      '쉼표 자체가 종속관계를 만드는 것은 아닙니다. 먼저 접속사와 절의 관계를 보고, 쉼표는 구조를 읽는 단서로 사용합니다.',
      '한 줄 정리 : 종속절이 앞에 오면 보통 쉼표로 중심 절과 경계를 표시합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52c-d1',
        prompt: '종속절이 문장 앞에 올 때 기본적으로 가장 자연스러운 문장부호는?',
        sentence: 'Because it was raining, I stayed home.',
        options: [
          '종속절 뒤에 쉼표',
          '접속사 앞에 마침표',
          '쉼표를 절대 쓰지 않음',
          '모든 단어 사이에 쉼표',
        ],
        correctIndex: 0,
        explanation: '앞에 나온 종속절과 뒤의 중심 절 경계를 보통 쉼표로 표시합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. because + so / although + but을 왜 함께 쓰지 않을까?',
    paragraphs: [
      '한국어에서는 “비가 왔기 때문에, 그래서 집에 있었다”처럼 두 연결 표현을 함께 쓰는 것이 자연스러울 수 있습니다. 그러나 표준적인 영어 학교 문법에서는 같은 관계를 두 번 표시하지 않습니다.',
      '<<Because it was raining, I stayed home.>>  →  because가 이미 이유 관계를 표시합니다.',
      '<<It was raining, so I stayed home.>>  →  so가 이미 결과 관계를 표시합니다.',
      'Because it was raining, so I stayed home. 은 학교 문법에서 쓰지 않습니다. because와 so 중 하나의 연결 방식을 선택합니다.',
      'Although I was tired, but I studied. 도 같은 대비 관계를 겹쳐 표시하지 않습니다.',
      '핵심은 “같이 쓰면 무조건 이상해서”가 아닙니다. because / although가 이미 종속관계를 표시하고, so / but은 별도의 등위 연결 방식을 만드는 접속사이기 때문입니다.',
      '한 줄 정리 : 하나의 관계를 표현할 때 종속접속사 방식과 등위접속사 방식을 겹쳐 쓰지 않습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 접속사 뒤에는 무엇이 오는가?',
    paragraphs: [
      '이번 단원에서 다룬 because / although / though 뒤에는 주어와 동사가 있는 절이 옵니다.',
      '<<because it rained>>  →  it = 주어 / rained = 동사',
      '<<although she was tired>>  →  she = 주어 / was = 동사',
      '비슷한 의미를 나타내더라도 명사 덩어리와 연결하는 표현은 구조가 다를 수 있습니다.',
      '<<because of the rain>>  →  the rain은 주어+동사의 절이 아니라 명사 덩어리입니다.',
      '연결어를 고를 때는 한국어 뜻만 보지 말고, 뒤에 주어와 동사를 가진 절이 오는지 명사 역할의 덩어리가 오는지도 확인해야 합니다.',
      '한 줄 정리 : 접속사는 뜻뿐 아니라 뒤에 어떤 구조를 연결하는지도 함께 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52c-d2',
        prompt: 'it과 rained의 관계는?',
        sentence: 'because it rained',
        options: ['명사와 형용사', '주어와 동사', '목적어와 보어', '전치사와 명사'],
        correctIndex: 1,
        explanation: 'because 뒤에는 주어+동사가 있는 절이 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52c-d3',
        prompt: '뒤에 명사 덩어리가 온 것은?',
        sentence: 'because / although / because of',
        options: [
          'because it rained',
          'although she was tired',
          'because of the rain',
          'though he tried',
        ],
        correctIndex: 2,
        explanation: 'the rain은 주어+동사의 절이 아니라 명사 덩어리입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '종속접속사는 주어와 동사가 있는 한 절을 다른 절의 이유·배경·양보 같은 역할로 연결합니다.',
      'because는 이유를, although / though는 예상과 어긋나는 배경을 만들며, so와 but처럼 두 절을 같은 수준에서 연결하는 등위접속사와는 구조가 다릅니다.',
      '같은 한국어라도 but 방식과 although 방식을 각각 세워 보면, 의미가 비슷해도 구조가 다름이 보입니다.',
      '다음 단원 접속사4에서는 접속사와 전치사를 뒤 구조로 가릅니다.',
    ],
  ),
];
