import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 명사절접속사2 · whether / if
/// 원고: Downloads/56_명사절접속사2_whether_if_내용정리_개정최종본.docx
/// 맵 unitIndex 135 · IDs: E-GR-D-52G-T/P
/// Word 헤더 앱 맵 56 · E-GR-B-39 는 쓰지 않음.

const grammarNounClause2Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52G-T',
    unitIndex: 58,
    kind: GrammarNodeKind.theory,
    titleKo: '58 명사절접속사2',
    subtitleKo: 'whether / if · ‘~인지’를 하나의 내용으로 넣다',
    goalKo:
        'whether / if가 ‘~인지(아닌지)’라는 불확실한 내용을 하나의 명사절로 만들어 '
        '문장 속 명사 자리에 넣는 원리를 이해합니다. '
        '같은 if라도 조건 부사절에서는 ‘~라면’, 명사절에서는 ‘~인지’가 되며, '
        '역할이 다르면 미래형 사용도 달라짐을 가릅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52G-P',
    unitIndex: 58,
    kind: GrammarNodeKind.practice,
    titleKo: '58 연습문제',
    subtitleKo: 'whether / if 명사절과 조건 if 작문',
    goalKo: 'if절이 조건인지 ‘~인지’의 목적어인지 먼저 보고 문장을 세웁니다.',
  ),
];

const d52gGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '명사절 whether / if',
    definition: '아직 확정되지 않은 ‘~인지(아닌지)’를 통째로 명사 자리에 넣는 절입니다. I don\'t know if he will come.',
  ),
  GrammarGlossaryEntry(
    term: '조건 부사절 if',
    definition: '중심 문장에 ‘어떤 조건에서?’를 덧붙입니다. If it rains, I will stay home.',
  ),
  GrammarGlossaryEntry(
    term: '조건절의 현재형',
    definition: '조건 부사절에서는 미래 의미라도 기본적으로 현재형을 씁니다. If it rains tomorrow, .',
  ),
  GrammarGlossaryEntry(
    term: '명사절의 will',
    definition: '명사절에서는 미래 내용 자체를 나타내기 위해 will을 쓸 수 있습니다. I don\'t know if it will rain.',
  ),
  GrammarGlossaryEntry(
    term: 'whether or not',
    definition: '두 가능성을 분명하게 드러내는 표현입니다. I don\'t know whether he will come or not.',
  ),
];

final d52gTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      'whether / if가 ‘~인지(아닌지)’라는 불확실한 내용을 하나의 명사절로 만들어 문장 속 명사 자리에 넣는 원리를 이해합니다.',
      '명사절 if와 조건 부사절 if가 같은 단어이지만 문장 속 역할과 의미가 달라지는 이유를 이해합니다.',
      '조건 부사절 if에서는 ‘~라면’, 명사절 if에서는 ‘~인지’로 해석되는 차이를 구조로 설명합니다.',
      '조건 부사절에서는 미래 의미라도 현재형이 기본이지만, 명사절에서는 미래 내용 자체를 나타내기 위해 will을 사용할 수 있음을 이해합니다.',
      'whether와 if가 목적어 명사절에서 비슷하게 쓰일 수 있음을 익히고, whether or not의 의미를 이해합니다.',
      '한 줄 정리 : 같은 if라도 ‘조건을 붙이는가’와 ‘모르는 내용을 목적어로 넣는가’에 따라 의미와 문법이 달라집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '먼저 같은 if가 들어간 두 문장을 비교합니다.',
      '<<If it rains, I will stay home.>>  →  if it rains는 ‘어떤 조건에서 집에 있을 것인가?’를 설명하는 조건 부사절입니다.',
      '<<I don\'t know if it will rain.>>  →  if it will rain 전체가 know의 ‘무엇을 모르는가?’ 자리를 채우는 목적어 명사절입니다.',
      '조건 부사절 if는 ‘~라면’, 명사절 if는 ‘~인지’로 읽힙니다.',
      '한 줄 정리 : if의 뜻은 단어 자체보다 if절이 문장에서 맡는 역할에 따라 달라집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. whether / if 명사절은 무엇을 나타낼까?',
    paragraphs: [
      'that절이 사실·생각·정보 같은 하나의 내용을 목적어로 넣었다면, whether / if절은 아직 확정되지 않은 ‘여부’를 하나의 내용으로 넣습니다.',
      '<<I know that he is here.>>  →  that절은 하나의 사실·내용을 목적어로 둡니다.',
      '<<I don\'t know if he is here.>>  →  if절은 ‘여기 있는가, 아닌가’라는 불확실한 여부를 목적어로 둡니다.',
      '<<I don\'t know whether he is here.>>  →  whether도 같은 목적어 자리에서 ‘~인지(아닌지)’를 나타낼 수 있습니다.',
      '한 줄 정리 : whether / if 명사절은 확정되지 않은 여부 자체를 하나의 내용으로 만듭니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 목적어 자리에서 whether와 if',
    paragraphs: [
      '<<I don\'t know if he will come.>>  →  무엇을 모르는가? if he will come',
      '<<I wonder whether she is ready.>>  →  무엇이 궁금한가? whether she is ready',
      '<<Can you tell me if the store is open?>>  →  무엇을 말해 줄 수 있는가? if the store is open',
      '이런 목적어 자리에서는 whether와 if가 비슷하게 쓰이는 경우가 많습니다.',
      '학습 단계에서는 먼저 ‘뒤 절 전체가 앞 동사의 목적어인가?’를 확인하는 것이 가장 중요합니다.',
      '한 줄 정리 : 목적어 명사절에서는 whether와 if가 모두 ‘~인지’를 나타낼 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52g-a1',
        prompt: 'if절의 역할은?',
        sentence: 'I don\'t know if he will come.',
        options: [
          '앞 내용에 조건을 다는 부사절이다',
          'know의 목적어 명사절',
          '앞 명사를 꾸미는 형용사절이다',
          'if로 시작만 하는 전치사구이다',
        ],
        correctIndex: 1,
        explanation: 'if he will come 전체가 ‘무엇을 모르는가?’의 답입니다.',
      ),
      GrammarMcProblem(
        id: 'd52g-a2',
        prompt: 'whether절의 의미는?',
        sentence: 'I wonder whether she is ready.',
        options: [
          '그녀가 준비되면',
          '그녀가 준비되었기 때문에',
          '그녀가 준비되었는지',
          '그녀가 준비된 동안',
        ],
        correctIndex: 2,
        explanation: 'whether는 불확실한 여부를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52g-a3',
        prompt: '목적어 명사절에서 whether와 if의 관계로 가장 알맞은 것은?',
        sentence: 'I don\'t know whether / if he will come.',
        options: [
          '항상 의미가 완전히 다르다',
          '비슷하게 쓰일 수 있는 경우가 많다',
          'if는 절대 명사절이 될 수 없다',
          'whether는 조건만 나타낸다',
        ],
        correctIndex: 1,
        explanation: '목적어 자리에서는 둘 다 ‘~인지’를 나타낼 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 왜 조건 if는 ‘~라면’, 명사절 if는 ‘~인지’가 될까?',
    paragraphs: [
      '같은 if라도 문장에서 묻는 질문이 다릅니다.',
      '<<If it rains, I will stay home.>>  →  질문: 어떤 조건에서 집에 있을까? → if절은 조건',
      '<<I don\'t know if it will rain.>>  →  질문: 무엇을 모르나? → if절 전체가 목적어',
      '‘if = 만약’이라고만 외우면 명사절 if를 설명할 수 없습니다. 역할이 다르면 자연스럽게 해석도 달라집니다.',
      '한 줄 정리 : 부사절 if는 조건을, 명사절 if는 불확실한 여부라는 내용을 나타냅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52g-b1',
        prompt: '이 문장의 if는?',
        sentence: 'If it rains, I will stay home.',
        options: ['명사절 접속사', '조건 부사절 접속사', '관계대명사', '전치사'],
        correctIndex: 1,
        explanation: '집에 있을 조건을 덧붙입니다.',
      ),
      GrammarMcProblem(
        id: 'd52g-b2',
        prompt: '이 문장의 if는?',
        sentence: 'I don\'t know if it will rain.',
        options: ['조건 부사절', '목적어 명사절', '형용사절', '접속부사'],
        correctIndex: 1,
        explanation: '‘비가 올지’라는 내용 전체가 know의 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52g-b3',
        prompt: '같은 if가 ‘~라면’과 ‘~인지’로 달라지는 가장 중요한 이유는?',
        sentence: 'If it rains / I don\'t know if it will rain',
        options: ['시제가 달라서', '문장 속 역할이 달라서', '주어가 달라서', '철자가 달라서'],
        correctIndex: 1,
        explanation: '조건을 덧붙이는지, 내용 자리를 채우는지에 따라 의미가 달라집니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 미래인데 왜 한쪽은 rains, 다른 쪽은 will rain일까?',
    paragraphs: [
      '<<If it rains tomorrow, I will stay home.>>  →  조건 부사절에서는 미래 의미라도 기본적으로 현재형 rains를 씁니다.',
      '<<I don\'t know if it will rain tomorrow.>>  →  명사절에서는 ‘비가 올 것인지’라는 미래 내용 자체를 나타내므로 will rain을 쓸 수 있습니다.',
      '이 차이도 if라는 단어 때문이 아니라 절의 역할 차이에서 나옵니다.',
      '따라서 ‘if 뒤에는 will을 쓰지 않는다’라고 외우면 안 됩니다. 정확한 기준은 조건 부사절인지 명사절인지입니다.',
      '한 줄 정리 : 조건 부사절 if와 명사절 if는 미래형을 쓰는 방식도 역할에 따라 달라집니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52g-c1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If it ___ tomorrow, I will stay home.',
        options: ['will rain', 'rains', 'raining', 'rained will'],
        correctIndex: 1,
        explanation: '미래 조건 부사절에서는 기본적으로 현재형을 씁니다.',
      ),
      GrammarMcProblem(
        id: 'd52g-c2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I don\'t know if it ___ tomorrow.',
        options: ['will rain', 'rains만 가능', 'rain will', 'raining'],
        correctIndex: 0,
        explanation: '명사절에서는 미래 내용 자체를 표현하기 위해 will을 사용할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52g-c3',
        prompt: '‘if 뒤에는 will을 쓰지 않는다’라는 설명이 부정확한 이유는?',
        sentence: 'If it rains / I don\'t know if it will rain',
        options: [
          'if는 어느 자리에서나 항상 과거형만 쓰기 때문',
          '명사절 if에서는 will을 쓸 수 있기 때문',
          'will은 접속사라서 if 바로 뒤에는 올 수 없기 때문',
          'if는 명사가 아니라서 will과 못 붙기 때문',
        ],
        correctIndex: 1,
        explanation: '조건 부사절과 명사절을 구분해야 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. whether or not · 두 가능성을 더 분명하게 보여 주다',
    paragraphs: [
      '<<I don\'t know whether he will come or not.>>  →  이 whether절은 know의 목적어입니다. ‘그가 올지 안 올지’라는 여부 전체가 명사 자리를 채웁니다.',
      '<<Whether or not he comes, we will start at nine.>>  →  같은 whether or not이지만, 이 절은 명사 자리를 채우지 않습니다. ‘오든 오지 않든’이라는 배경을 주절에 붙이는 양보 부사절입니다.',
      '목적어 명사절의 whether는 ‘~인지 아닌지’라는 내용을 문장의 뼈대 안에 넣습니다. 반면 양보 부사절의 whether or not은 56에서 본 although류와 같은 층에서, 어느 쪽이든 주절이 성립한다는 느낌을 줍니다.',
      '모양이 닮아도 자리를 먼저 봅니다. 앞 동사가 ‘무엇을?’을 필요로 하면 명사절, 절을 빼도 주절이 완성되고 ‘어떤 상황이든’이 남으면 양보 부사절입니다.',
      '한 줄 정리 : whether or not은 목적어 명사절에서는 ‘~인지 아닌지’를 나타내고, 양보 부사절에서는 ‘~이든 아니든’이라는 배경을 붙입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52g-e1',
        prompt: '이 문장에서 whether or not절의 역할은?',
        sentence: 'Whether or not he comes, we will start at nine.',
        options: ['목적어 명사절', '양보 부사절', '조건 부사절의 기본형', '동격의 that절'],
        correctIndex: 1,
        explanation: '절을 빼도 we will start at nine이 완성됩니다. ‘오든 오지 않든’이라는 양보 배경입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. whether와 if가 항상 완전히 같은 것은 아니다',
    paragraphs: [
      '목적어 명사절에서는 whether와 if가 비슷하게 쓰일 수 있지만, 모든 자리에서 자유롭게 바꿀 수 있는 것은 아닙니다.',
      '<<I don\'t know whether to go.>>  →  whether는 to부정사 앞에서 ‘갈지 말지’를 나타낼 수 있습니다. if to go는 기본적으로 쓰지 않습니다.',
      '<<We talked about whether he would come.>>  →  전치사 바로 뒤에서는 whether가 자연스럽고, about if는 기본적으로 쓰지 않습니다.',
      '주어나 보어 자리에서도 whether를 쓰는 것이 기본입니다. 이 자리들에서는 if를 잘 쓰지 않습니다.',
      '<<Whether he comes or not is not important.>>  →  whether절 전체가 문장의 주어입니다.',
      '<<The question is whether we should wait.>>  →  whether절이 is의 보어로, 질문의 내용을 나타냅니다.',
      '한 줄 정리 : 목적어에서는 whether와 if가 비슷할 수 있지만, 주어·보어·전치사 뒤와 to부정사 앞에서는 whether를 씁니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52g-d1',
        prompt: 'whether or not의 기본 의미는?',
        sentence: 'I don\'t know whether he will come or not.',
        options: ['~때문에', '~인지 아닌지', '~동안', '~하자마자'],
        correctIndex: 1,
        explanation: '두 가능성을 분명하게 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52g-d2',
        prompt: '다음 중 기본적으로 자연스러운 것은?',
        sentence: 'to go',
        options: [
          'I don\'t know if to go.',
          'I don\'t know whether to go.',
          'about if he will come',
          'if or not to go',
        ],
        correctIndex: 1,
        explanation: 'to부정사 앞에서는 whether가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd52g-d3',
        prompt: '다음 중 전치사 뒤에서 자연스러운 것은?',
        sentence: 'talk about ___ he will come',
        options: [
          'about whether he will come',
          'about if he will come를 기본형으로 제시',
          'about that he will come',
          'about will he come',
        ],
        correctIndex: 0,
        explanation: '전치사 바로 뒤에서는 whether가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd52g-d4',
        prompt: '주어 자리에서 기본적으로 자연스러운 것은?',
        sentence: '___ he comes or not is not important.',
        options: [
          'Whether he comes or not is not important.',
          'If he comes or not is not important.를 기본형으로 보기',
          'If to come is not important.',
          'About if he comes is not important.',
        ],
        correctIndex: 0,
        explanation: '주어 자리에서는 whether를 쓰는 것이 기본이고, if는 잘 쓰지 않습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. that / whether / if를 비교하고 자리를 가리기',
    paragraphs: [
      'that은 하나의 사실·내용, whether / if는 ‘~인지(아닌지)’라는 여부를 명사절로 연결합니다.',
      '<<I know that he is here.>>  →  확정된 내용  /  <<I don\'t know if he is here.>>  →  확정되지 않은 여부',
      'if를 만나면 먼저 번역하지 말고, if절 전체가 문장에서 어느 자리를 차지하는지 봅니다.',
      'if절을 빼도 중심 문장이 완성되고 조건만 빠지면 조건 부사절, 앞 동사가 ‘무엇을?’을 필요로 하면 명사절 가능성이 큽니다.',
      '<<If she calls, tell me.>>  →  어떤 조건에서?  /  <<Tell me if she calls.>>  →  tell me의 내용으로 읽히는 경우',
      '한 줄 정리 : if의 뜻을 먼저 외우지 말고, 절의 자리와 역할을 먼저 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      'whether / if 명사절은 ‘~인지(아닌지)’라는 불확실한 내용을 통째로 명사 자리에 넣습니다.',
      '같은 if라도 조건을 덧붙이는 부사절에서는 ‘~라면’, 동사가 필요로 하는 내용 자리를 채우는 명사절에서는 ‘~인지’가 됩니다.',
      '이 역할 차이 때문에 미래형 사용도 달라질 수 있습니다. 조건 부사절은 현재형, 명사절은 will을 쓸 수 있습니다.',
      'whether or not은 명사절뿐 아니라 ‘~이든 아니든’이라는 양보 부사절에도 쓰이므로, 역할을 먼저 구분합니다. 주어·보어·전치사 뒤에서는 whether를 쓰는 것이 기본입니다.',
      '다음 단원 명사절접속사3에서는 질문의 내용을 간접의문문으로 문장 안에 넣는 구조를 읽습니다.',
    ],
  ),
];
