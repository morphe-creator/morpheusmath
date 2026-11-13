import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 접속사4 · 접속사와 전치사
/// 원고: Downloads/53_접속사4_접속사와전치사_내용정리_개정최종본.docx
/// 맵 unitIndex 132 · IDs: E-GR-D-52D-T/P
/// Word 헤더 앱 맵 53 · E-GR-B-36 는 쓰지 않음.

const grammarCoordConj4Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52D-T',
    unitIndex: 55,
    kind: GrammarNodeKind.theory,
    titleKo: '55 접속사4',
    subtitleKo: '접속사와 전치사 · 뒤에 어떤 구조가 오는가?',
    goalKo:
        '접속사와 전치사를 뜻만으로 가리지 않고, 뒤에 어떤 구조가 오는지를 보고 판단합니다. '
        '접속사 뒤에는 주어+동사 절, 전치사 뒤에는 명사 역할의 덩어리가 옵니다. '
        'because / because of, although / despite, while / during을 구조로 비교하고, '
        'before / after처럼 같은 단어가 두 역할로 쓰일 수 있음을 익힙니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52D-P',
    unitIndex: 55,
    kind: GrammarNodeKind.practice,
    titleKo: '55 연습문제',
    subtitleKo: '절이냐 명사 덩어리냐 작문',
    goalKo: '뒤에 절을 쓸지 명사 역할의 덩어리를 쓸지 먼저 보고 연결어를 고릅니다.',
  ),
];

const d52dGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '접속사 뒤',
    definition: '주어 + 동사를 가진 절이 옵니다. because it rained.',
  ),
  GrammarGlossaryEntry(
    term: '전치사 뒤',
    definition: '명사·대명사·동명사처럼 명사 역할의 덩어리가 옵니다. because of the rain.',
  ),
  GrammarGlossaryEntry(
    term: 'because / because of',
    definition: 'because + 절, because of + 명사 덩어리. 둘 다 이유지만 구조가 다릅니다.',
  ),
  GrammarGlossaryEntry(
    term: 'although / despite',
    definition: 'although·though + 절, despite·in spite of + 명사 덩어리입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'while / during',
    definition: 'while + 절, during + 명사 덩어리. 둘 다 ‘동안’이지만 뒤 구조가 다릅니다.',
  ),
  GrammarGlossaryEntry(
    term: 'before / after',
    definition: '뒤에 명사 덩어리가 오면 전치사, 절이 오면 접속사. 단어에 품사를 고정하지 않습니다.',
  ),
];

final d52dTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '접속사와 전치사를 단어의 뜻만으로 구분하지 않고, 뒤에 어떤 구조가 오는지를 보고 판단합니다.',
      '접속사 뒤에는 주어 + 동사를 가진 절이 올 수 있고, 전치사 뒤에는 명사·대명사·동명사처럼 명사 역할의 덩어리가 옵니다.',
      'because / because of, although / despite, while / during의 차이를 같은 의미끼리 비교하며 구조로 이해합니다.',
      'before / after처럼 같은 단어가 접속사로도 전치사로도 쓰일 수 있습니다. 실제 문장 속 역할을 보고 판단합니다.',
      '전치사 뒤에 명사 한 단어만 오는 것이 아니라 명사 역할의 여러 형태가 올 수 있습니다.',
      '한 줄 정리 : 연결어의 뜻보다 뒤에 무엇이 오는지를 보면 접속사와 전치사의 역할이 더 분명해집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '한국어에서는 ‘~때문에’, ‘~에도 불구하고’, ‘~동안’처럼 비슷하게 해석되는 표현이 많습니다. 영어에서는 뒤에 절이 오는지, 명사 역할의 덩어리가 오는지에 따라 다른 표현을 사용합니다.',
      '<<I stayed home because it rained.>>  →  because 뒤에는 it + rained라는 주어와 동사가 있는 절이 옵니다.',
      '<<I stayed home because of the rain.>>  →  because of 뒤에는 the rain이라는 명사 덩어리가 옵니다.',
      '두 문장은 의미가 비슷하지만 구조는 다릅니다. 번역보다 뒤에 어떤 구조가 놓였는지를 먼저 봅니다.',
      '한 줄 정리 : 접속사 + 절 / 전치사 + 명사 역할의 덩어리라는 구조 차이를 먼저 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 접속사와 전치사는 무엇이 다를까?',
    paragraphs: [
      '접속사 뒤에는 주어 + 동사를 가진 절이 옵니다. <<because it rained>>',
      '전치사 뒤에는 명사 역할의 덩어리가 옵니다. <<because of the rain>>',
      '‘전치사 뒤에는 명사 한 단어만 온다’고 생각하면 안 됩니다. 대명사나 동명사처럼 명사 역할을 하는 덩어리도 올 수 있습니다.',
      '<<After school, I went home.>>  →  school은 명사입니다.',
      '<<After eating dinner, I studied.>>  →  eating dinner는 동명사구로 명사 역할을 합니다.',
      '판단 기준은 단어의 길이가 아니라, 뒤 구조가 명사 역할인지 주어+동사를 가진 절인지입니다.',
      '한 줄 정리 : 접속사는 절을, 전치사는 명사 역할의 덩어리를 연결하는 것이 기본입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52d-a1',
        prompt: 'because 뒤의 구조는?',
        sentence: 'because it rained',
        options: ['명사 한 단어', '주어 + 동사를 가진 절', '전치사구', '형용사구'],
        correctIndex: 1,
        explanation: 'it이 주어, rained가 동사인 절이 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52d-a2',
        prompt: 'because of 뒤의 구조는?',
        sentence: 'because of the rain',
        options: ['절', '주어 + 동사', '명사 역할의 덩어리', '동사원형'],
        correctIndex: 2,
        explanation: 'the rain은 명사구입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd52d-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '전치사 뒤에는 반드시 명사 한 단어만 온다.',
        correctIsO: false,
        explanation: '대명사·동명사 등 명사 역할의 덩어리도 올 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. because와 because of · 이유를 연결하는 두 방식',
    paragraphs: [
      '<<I stayed home because it rained.>>  →  because + it rained : 접속사 + 절',
      '<<I stayed home because of the rain.>>  →  because of + the rain : 전치사 표현 + 명사',
      'because she was sick / because of her illness 둘 다 이유지만 구조가 다릅니다.',
      'because the rain처럼 명사만 바로 놓거나, because of it rained처럼 절을 바로 놓는 구조는 기본적으로 맞지 않습니다.',
      '한 줄 정리 : because는 절을, because of는 명사 역할의 덩어리를 뒤에 둡니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52d-b1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I stayed home ___ it rained.',
        options: ['because', 'because of'],
        correctIndex: 0,
        explanation: '뒤에 it rained라는 절이 있으므로 because가 맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd52d-b2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I stayed home ___ the rain.',
        options: ['because', 'because of'],
        correctIndex: 1,
        explanation: '뒤에 the rain이라는 명사구가 있으므로 because of가 맞습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. although / though와 despite / in spite of',
    paragraphs: [
      '<<Although it was raining, we went out.>>  →  although + it was raining : 접속사 + 절',
      '<<Despite the rain, we went out.>>  →  despite + the rain : 전치사 + 명사',
      '<<In spite of the rain, we went out.>>  →  in spite of + the rain : 전치사 표현 + 명사',
      '한국어 의미가 비슷하더라도 영어에서는 뒤 구조에 따라 표현이 달라집니다.',
      '한 줄 정리 : although / though는 절을, despite / in spite of는 명사 역할의 덩어리를 뒤에 둡니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52d-b3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: '___ it was raining, we went out.',
        options: ['Although', 'Despite'],
        correctIndex: 0,
        explanation: '뒤에 it was raining이라는 절이 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52d-b4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: '___ the rain, we went out.',
        options: ['Although', 'Despite'],
        correctIndex: 1,
        explanation: '뒤에 the rain이라는 명사구가 옵니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. while과 during · ‘동안’이라고 다 같은 구조는 아니다',
    paragraphs: [
      '<<I slept while he was studying.>>  →  while + he was studying : 접속사 + 절',
      '<<I slept during the class.>>  →  during + the class : 전치사 + 명사',
      '한국어로는 둘 다 ‘~동안’이라고 번역될 수 있지만, 영어에서 뒤 구조는 다릅니다.',
      'during I studied처럼 전치사 뒤에 완전한 절을 바로 두는 방식은 기본적으로 맞지 않습니다.',
      '같은 while이라도 두 사건의 시간이 겹치지 않고, 두 내용을 대조할 때도 있습니다. <<Mina likes tea, while Joon prefers coffee.>>  →  미나는 차를 좋아하고, 준은 커피를 더 좋아합니다. ‘동안’이 아니라 ‘반면’에 가깝게 읽힙니다. while 뒤에 절이 온다는 구조는 같지만, 문맥에서 시간인지 대조인지를 가립니다.',
      '한 줄 정리 : while은 절을 연결하고, during은 명사 역할의 덩어리 앞에 옵니다. 같은 while이 대조로 읽힐 때는 ‘반면’의 느낌입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52d-c1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I slept ___ he was studying.',
        options: ['while', 'during'],
        correctIndex: 0,
        explanation: '뒤에 he was studying이라는 절이 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52d-c2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I slept ___ the class.',
        options: ['while', 'during'],
        correctIndex: 1,
        explanation: '뒤에 the class라는 명사구가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52d-c5',
        prompt: '이 문장에서 while의 역할은?',
        sentence: 'Mina likes tea, while Joon prefers coffee.',
        options: [
          '두 사건의 시간이 겹침을 나타낸다',
          '두 내용을 대조한다',
          '이유를 제시한다',
          '목적을 제시한다',
        ],
        correctIndex: 1,
        explanation: '이 while은 ‘동안’이 아니라 ‘반면’에 가깝게, 두 내용을 대조합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. before / after는 접속사도 되고 전치사도 된다',
    paragraphs: [
      '모든 단어가 ‘접속사 전용’, ‘전치사 전용’으로 나뉘는 것은 아닙니다. before와 after는 뒤 구조에 따라 역할이 달라질 수 있습니다.',
      '<<I went home after school.>>  →  after + school : 전치사 + 명사',
      '<<I went home after school ended.>>  →  after + school ended : 접속사 + 절',
      '<<Wash your hands before dinner.>>  →  before + dinner : 전치사 + 명사',
      '<<Wash your hands before you eat dinner.>>  →  before + you eat dinner : 접속사 + 절',
      '문법 용어를 단어에 고정해서 외우기보다, 실제 문장 속에서 어떤 구조를 연결하는지 봐야 합니다.',
      '한 줄 정리 : 같은 단어도 뒤에 명사 덩어리가 오면 전치사, 절이 오면 접속사 역할을 할 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52d-c3',
        prompt: 'after의 역할로 가장 알맞은 것은?',
        sentence: 'after school',
        options: ['접속사', '전치사'],
        correctIndex: 1,
        explanation: '뒤에 school이라는 명사만 있으므로 전치사 역할입니다.',
      ),
      GrammarMcProblem(
        id: 'd52d-c4',
        prompt: 'after의 역할로 가장 알맞은 것은?',
        sentence: 'after school ended',
        options: ['접속사', '전치사'],
        correctIndex: 0,
        explanation: '뒤에 school + ended라는 절이 오므로 접속사 역할입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 전치사 뒤에는 명사 ‘한 단어’만 오는 것이 아니다',
    paragraphs: [
      '명사: <<after school>>  대명사: <<with him>>  동명사: <<after eating dinner>>  명사구: <<because of the heavy rain>>',
      '‘전치사 뒤에는 무조건 명사 한 단어’라고 외우면 실제 문장을 읽을 때 오히려 헷갈릴 수 있습니다. 핵심은 뒤 전체가 명사 역할을 하는가입니다.',
      '한 줄 정리 : 전치사 뒤에는 명사·대명사·동명사처럼 명사 역할의 덩어리가 옵니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 뜻이 비슷해도 구조가 다르면 표현을 바꿔야 한다',
    paragraphs: [
      '이유: because it rained / because of the rain',
      '양보: although it rained / despite the rain',
      '동안: while he studied / during the class',
      '전/후: before you eat · after school ended / before dinner · after school',
      '표를 외우는 것보다, 먼저 뒤 구조를 보고 접속사인지 전치사인지 판단하는 습관이 중요합니다. ‘비 때문에’를 만들 때 뒤에 it rained를 쓸지 the rain을 쓸지 정하면 표현도 자연스럽게 결정됩니다.',
      '한 줄 정리 : 같은 뜻이라도 뒤 구조가 절인지 명사 덩어리인지에 따라 연결어가 달라집니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52d-d1',
        prompt: '기본 구조가 자연스러운 것은?',
        sentence: 'because / because of / during',
        options: [
          'because the rain',
          'because it rained',
          'because of it rained',
          'during he studied',
        ],
        correctIndex: 1,
        explanation: 'because 뒤에는 절이 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52d-d2',
        prompt: '기본 구조가 자연스러운 것은?',
        sentence: 'during / while / despite / although',
        options: [
          'during the class',
          'while the class',
          'despite it rained',
          'although the rain',
        ],
        correctIndex: 0,
        explanation: 'during 뒤에는 명사 역할의 덩어리가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52d-d3',
        prompt: 'before / after의 품사를 가장 정확하게 판단하는 방법은?',
        sentence: 'before / after',
        options: [
          '단어를 보면 무조건 외운 품사로 결정',
          '뒤에 어떤 구조가 오는지 확인',
          '한국어 뜻만 확인',
          '문장 길이를 확인',
        ],
        correctIndex: 1,
        explanation: '같은 단어가 접속사와 전치사 두 역할로 쓰일 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '접속사와 전치사는 뜻이 비슷해도 뒤에 연결하는 구조가 다릅니다.',
      '접속사는 주어와 동사를 가진 절을 연결하고, 전치사는 명사·대명사·동명사처럼 명사 역할의 덩어리를 연결하는 것이 기본입니다.',
      'before와 after처럼 같은 단어가 두 역할을 할 때는 실제 뒤 구조를 보고 판단합니다.',
      '다음 단원 부사절접속사에서는 시간·조건·이유·양보·목적·결과를 가릅니다.',
    ],
  ),
];
