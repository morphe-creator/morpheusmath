import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 관계대명사5 · what
/// 원고: Downloads/63_관계대명사5_what_내용정리_개정최종본.docx
/// 맵 unitIndex 65 · IDs: E-GR-D-52N-T/P
/// Word 헤더 앱 맵 63 · E-GR-B-46 는 쓰지 않음.

const grammarRelative5Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52N-T',
    unitIndex: 65,
    kind: GrammarNodeKind.theory,
    titleKo: '65 관계대명사5',
    subtitleKo: 'what · 선행사를 안에 품고 하나의 명사 덩어리를 만들다',
    goalKo:
        '관계대명사 what이 앞에 별도의 선행사를 두지 않고, '
        '선행사 의미와 관계대명사 역할을 함께 나타냄을 이해합니다. '
        'what절 전체가 주어·목적어·보어 자리를 차지하고, '
        'what 자체는 안쪽 절에서 주어나 목적어 역할을 맡습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52N-P',
    unitIndex: 65,
    kind: GrammarNodeKind.practice,
    titleKo: '65 연습문제',
    subtitleKo: 'what절 명사 덩어리 작문',
    goalKo: '선행사가 따로 필요한지, what절 전체가 명사 덩어리인지 먼저 보고 문장을 세웁니다.',
  ),
];

const d52nGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '관계대명사 what',
    definition: '앞에 선행사를 따로 두지 않고 ‘~하는 것’이라는 대상 의미와 관계대명사 역할을 함께 나타냅니다.',
  ),
  GrammarGlossaryEntry(
    term: 'what절',
    definition: 'what + 절이 하나의 명사 덩어리가 되어 주어·목적어·보어 자리에 올 수 있습니다.',
  ),
  GrammarGlossaryEntry(
    term: 'the thing that',
    definition: 'what의 원리를 확인하는 대표 대응. what I want ≈ the thing that I want. 기계적 치환 공식은 아니다.',
  ),
  GrammarGlossaryEntry(
    term: '관계대명사 that',
    definition: '앞에 있는 선행사와 관계절 안의 빈자리를 연결합니다. the book that I bought.',
  ),
  GrammarGlossaryEntry(
    term: '명사절 접속사 that',
    definition: '완성된 절을 명사 자리로 연결합니다. I know that he is honest.',
  ),
];

final d52nTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '관계대명사 what이 앞에 별도의 선행사를 두지 않고, 선행사 의미와 관계대명사 역할을 함께 나타냄을 이해합니다.',
      'what절 전체가 문장 속에서 주어·목적어·보어 같은 명사 자리를 차지할 수 있음을 이해합니다.',
      'what이 관계절 안에서 주어나 목적어 같은 실제 역할도 맡는다는 점을 확인합니다.',
      '관계대명사 that은 앞의 선행사를 설명하지만, what은 선행사를 따로 두지 않는다는 차이를 이해합니다.',
      '명사절 접속사 that은 완성된 내용을 명사 자리로 연결하고, 관계대명사 that은 선행사와 관계절 안의 자리를 연결한다는 차이를 다시 정리합니다.',
      '간접의문문의 what과 관계대명사 what을 문장의 의미와 역할로 구분합니다.',
      '한 줄 정리 : what은 앞에 선행사를 따로 두지 않고 ‘~하는 것’이라는 대상 의미와 관계대명사의 역할을 함께 나타냅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '<<The thing that I want is expensive.>>  →  내가 원하는 것은 비싸다. the thing이 선행사이고 that I want가 그것을 설명합니다.',
      '<<What I want is expensive.>>  →  내가 원하는 것은 비싸다. what이 the thing that에 가까운 역할을 함께 하므로 앞에 별도의 선행사가 없습니다.',
      '두 문장은 의미가 비슷하지만 구조는 다릅니다. 일반 관계대명사 that은 앞에 선행사를 필요로 하지만, what은 선행사에 해당하는 의미까지 안에 포함합니다.',
      '한 줄 정리 : the thing that I want ↔ what I want의 비교가 관계대명사 what의 출발점입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 일반 관계대명사는 선행사가 앞에 있다',
    paragraphs: [
      '<<The book that I bought was expensive.>>  →  내가 산 그 책은 비쌌다. 중심: The book was expensive. / 관계절: that I bought ___.',
      '여기서 that 앞에는 이미 설명받는 명사 the book이 있습니다. 관계대명사 that은 이 선행사와 뒤 절의 빈 목적어 자리를 연결합니다.',
      'the book / that / I bought ___    ·    the boy / who / ___ called me',
      '한 줄 정리 : 일반 관계대명사는 앞의 선행사와 뒤 절 안의 자리를 연결합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. what은 왜 앞에 선행사가 없을까?',
    paragraphs: [
      'the thing that I bought  →  내가 산 것. 선행사 the thing + 관계대명사 that.',
      '<<what I bought>>  →  내가 산 것. what 하나가 대상 의미와 관계대명사 역할을 함께 나타냅니다.',
      '학교 문법에서 what을 “선행사를 포함한 관계대명사”라고 부르는 이유가 여기에 있습니다. what을 단순히 ‘무엇’이라고 번역하기보다, 기본적으로 ‘~하는 것’이라는 하나의 명사 덩어리를 만든다고 이해하는 것이 좋습니다.',
      '따라서 표준적인 기본 구조에서는 the thing what I bought처럼 선행사를 다시 앞에 두지 않습니다.',
      '한 줄 정리 : what 안에는 선행사에 해당하는 ‘것’의 의미가 포함되어 있으므로 별도의 선행사를 두지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52n-a1',
        prompt: 'what의 기본 설명으로 알맞은 것은?',
        sentence: 'what I want',
        options: [
          'what은 항상 바로 앞에 별도의 선행사가 먼저 필요하다',
          '선행사 의미와 관계대명사 역할을 함께 나타낼 수 있다',
          'what은 절 안 자리를 채우지 않는 명사절 접속사일 뿐이다',
          'what은 뒤 명사에만 붙는 전치사로 쓰일 뿐이다',
        ],
        correctIndex: 1,
        explanation: 'what은 앞에 별도의 선행사를 두지 않는 관계대명사로 설명할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52n-a2',
        prompt: 'What I bought 전체의 역할은?',
        sentence: 'What I bought was expensive.',
        options: ['주어', '목적어', '부사', '전치사구'],
        correctIndex: 0,
        explanation: '문장 전체의 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52n-a3',
        prompt: 'what은 안쪽 절에서 어떤 역할인가?',
        sentence: 'I liked what you made.',
        options: ['made의 주어', 'made의 목적어', '장소부사', '접속사만'],
        correctIndex: 1,
        explanation: 'you made what의 관계에서 목적어입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. what절은 바깥에서 명사, 안쪽에서도 자리를 맡는다',
    paragraphs: [
      '<<What I bought was expensive.>>  →  What I bought 전체가 문장의 주어입니다. 안쪽: I bought what → what이 bought의 목적어.',
      '<<I liked what you made.>>  →  what you made 전체가 liked의 목적어입니다.',
      '<<This is what I wanted.>>  →  what I wanted 전체가 보어 자리입니다.',
      '<<What happened surprised me.>>  →  안쪽: what happened → what이 happened의 주어 역할.',
      'what절 전체는 바깥에서 명사 역할을 하지만, what 자체는 안쪽 관계절에서도 주어나 목적어 같은 자리를 맡습니다. 이것이 단순한 명사절 접속사와 다른 중요한 점입니다.',
      '한 줄 정리 : what절은 바깥에서 명사, what 자체는 안쪽 절에서 관계대명사 역할을 합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52n-d1',
        prompt: 'what절의 바깥 역할은?',
        sentence: 'This is what I wanted.',
        options: ['보어', '부사', '관계절만', '주어'],
        correctIndex: 0,
        explanation: 'be동사 뒤에서 보어 역할을 합니다.',
      ),
      GrammarMcProblem(
        id: 'd52n-d2',
        prompt: 'what은 안쪽 절에서?',
        sentence: 'What happened surprised me.',
        options: ['주어', '목적어', '보어', '전치사'],
        correctIndex: 0,
        explanation: 'what 자체가 happened의 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52n-d3',
        prompt: 'what절 전체에 대한 설명으로 알맞은 것은?',
        sentence: 'What I bought / I liked what you made',
        options: [
          '항상 앞 명사를 꾸민다',
          '하나의 명사 덩어리가 될 수 있다',
          '반드시 부사 역할만 한다',
          '절 안에서 역할이 없다',
        ],
        correctIndex: 1,
        explanation: '주어·목적어·보어 자리에 올 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 관계대명사 that과 what의 차이',
    paragraphs: [
      '<<The thing that I want is expensive.>>  →  that 앞에 선행사 the thing이 있습니다.',
      '<<What I want is expensive.>>  →  what 앞에는 별도의 선행사가 없습니다.',
      '관계대명사 that: 앞에 따로 선행사가 있고, 앞 명사를 설명합니다. 대표 구조 the thing that I want.',
      '관계대명사 what: 선행사를 따로 두지 않고, what절 전체가 명사 덩어리입니다. 대표 구조 what I want.',
      '따라서 the thing that I want와 what I want는 가능하지만, the thing what I want처럼 선행사와 what을 겹쳐 쓰는 것은 기본 구조가 아닙니다.',
      '한 줄 정리 : that은 선행사를 필요로 하고, what은 선행사 의미를 안에 포함합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52n-b1',
        prompt: '자연스러운 표현은?',
        sentence: '내가 원하는 것',
        options: [
          'the thing what I want',
          'what I want',
          'the thing what I want that',
          'what the thing I want',
        ],
        correctIndex: 1,
        explanation: 'what은 앞에 별도의 선행사를 두지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd52n-b2',
        prompt: 'The thing that I want에서 that의 역할은?',
        sentence: 'The thing that I want is expensive.',
        options: ['관계대명사', '명사절 접속사', '전치사', '관계부사'],
        correctIndex: 0,
        explanation: '선행사 the thing과 I want ___의 빈 목적어 자리를 연결합니다.',
      ),
      GrammarMcProblem(
        id: 'd52n-b3',
        prompt: 'what I want와 의미상 가장 가까운 기본 표현은?',
        sentence: 'what I want',
        options: [
          'the thing that I want',
          'that I want',
          'because I want',
          'the thing because I want',
        ],
        correctIndex: 0,
        explanation: 'what의 기본 원리를 이해하는 대표 대응입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 명사절 that · 관계대명사 that · what',
    paragraphs: [
      '<<I know that he is honest.>>  →  명사절 접속사 that. he is honest는 자체로 구조가 완성됩니다.',
      '<<The book that I bought was expensive.>>  →  관계대명사 that. I bought ___의 빈 목적어 자리가 선행사 book과 연결됩니다.',
      '<<What he wants is expensive.>>  →  관계대명사 what. 선행사 의미를 품은 what절 전체가 주어입니다.',
      'I know [that he wants the book].  →  완성된 내용 전체가 know의 목적어.',
      'The book [that he wants ___] is expensive.  →  선행사 book을 관계절이 설명.',
      '[What he wants ___] is expensive.  →  선행사 의미를 품은 what절 전체가 주어.',
      '한 줄 정리 : 세 표현은 모양보다 바깥 역할과 안쪽 절의 빈자리 여부를 보면 구분할 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52n-c1',
        prompt: 'I know that he is honest.의 that은?',
        sentence: 'I know that he is honest.',
        options: ['명사절 접속사', '관계대명사', '관계부사', '전치사'],
        correctIndex: 0,
        explanation: '뒤의 완성된 내용을 know의 목적어로 연결합니다.',
      ),
      GrammarMcProblem(
        id: 'd52n-c2',
        prompt: 'The book that I bought was expensive.의 that은?',
        sentence: 'The book that I bought was expensive.',
        options: ['명사절 접속사', '관계대명사', '부사절 접속사', '전치사'],
        correctIndex: 1,
        explanation: 'book과 I bought ___의 목적어 자리를 연결합니다.',
      ),
      GrammarMcProblem(
        id: 'd52n-c3',
        prompt: 'What I bought was expensive.의 what은?',
        sentence: 'What I bought was expensive.',
        options: ['관계대명사 what', '명사절 접속사 that', '전치사', '등위접속사'],
        correctIndex: 0,
        explanation: '선행사 의미를 품고 관계절 안에서 목적어 역할을 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 간접의문문의 what과 관계대명사 what',
    paragraphs: [
      '<<I don\'t know what he bought.>>  →  나는 그가 무엇을 샀는지 모르겠다. 질문의 내용을 나타내는 간접의문문으로 배우는 대표 예입니다.',
      '<<What he bought was expensive.>>  →  그가 산 것은 비쌌다. ‘그가 산 것’이라는 대상을 직접 가리키는 관계대명사 what의 대표 예입니다.',
      '둘은 겉모양이 같고 의미가 가까워지는 경우도 있습니다. 따라서 what만 보고 기계적으로 분류하기보다, 전체 문장이 “무엇인지”라는 의문 정보를 다루는지, 아니면 “~하는 것”이라는 대상을 가리키는지 확인합니다.',
      '한 줄 정리 : what은 문맥에 따라 ‘무엇인지’와 ‘~하는 것’이 가까워질 수 있으므로 전체 의미와 역할을 함께 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52n-e1',
        prompt: 'I don\'t know what he bought.의 기본 해석은?',
        sentence: 'I don\'t know what he bought.',
        options: [
          '그가 산 것은 비싸다',
          '그가 무엇을 샀는지 모르겠다',
          '그가 샀기 때문에 모른다',
          '그가 산 책을 모른다',
        ],
        correctIndex: 1,
        explanation: '질문의 내용을 나타내는 대표 간접의문문입니다.',
      ),
      GrammarMcProblem(
        id: 'd52n-e2',
        prompt: 'What he bought was expensive.의 기본 해석은?',
        sentence: 'What he bought was expensive.',
        options: [
          '그가 무엇을 샀는지 모르겠다',
          '그가 산 것은 비쌌다',
          '그가 샀다면 비싸다',
          '그는 비싼 것을 모른다',
        ],
        correctIndex: 1,
        explanation: 'what절이 “그가 산 것”이라는 대상을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52n-e3',
        prompt: '두 what을 구분할 때 가장 좋은 기준은?',
        sentence: 'I don\'t know what he bought. / What he bought was expensive.',
        options: [
          'what 철자가 다른지 본다',
          '질문인지 대상인지를 본다',
          '문장 길이만 본다',
          '시제만 다른지 본다',
        ],
        correctIndex: 1,
        explanation: '간접의문문은 질문 정보를 다루고, 관계대명사 what은 대상을 가리킵니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 확인법과 판단 순서',
    paragraphs: [
      '<<What I need is time.>>  ≈  The thing that I need is time.    ·    <<I ate what she cooked.>>  ≈  I ate the thing that she cooked.',
      '이 대응은 what의 기본 원리를 이해하는 데 매우 유용합니다. 다만 모든 문장에서 단어를 기계적으로 치환하는 공식으로 외우기보다, what이 “선행사 의미 + 관계대명사 역할”을 함께 한다는 대표 이미지로 사용합니다.',
      '앞에 선행사가 있으면 일반 관계대명사, 선행사 없이 ‘~하는 것’을 만들면 what을 생각합니다.',
      '① 절 전체가 문장에서 명사 자리를 차지하는지 확인합니다. ② 앞에 관계절의 설명을 받는 선행사가 따로 있는지 봅니다. ③ 선행사가 있고 뒤 절이 그 명사를 설명하면 who / which / that을 생각합니다. ④ 별도의 선행사가 없고 절 전체가 “~하는 것”이면 what을 생각합니다. ⑤ what이 안쪽 절에서 주어인지 목적어인지 확인합니다. ⑥ that을 만났다면 뒤 절이 완성된 명사절인지, 선행사와 연결된 빈자리가 있는 관계절인지 확인합니다. ⑦ what이 “무엇인지”인지 “~하는 것”인지도 문맥으로 확인합니다.',
      '한 줄 정리 : 선행사 유무 → 절 전체의 역할 → 안쪽 빈자리 → what/that의 의미 순서로 판단합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '관계대명사 what은 앞에 별도의 선행사를 두지 않고 “~하는 것”이라는 선행사 의미와 관계대명사의 역할을 함께 나타냅니다.',
      '명사절 접속사 that은 완성된 내용을 명사 자리로 연결하고, 관계대명사 that은 앞의 선행사를 뒤 관계절의 빈자리와 연결하므로, 세 표현은 절 전체의 역할과 안쪽 구조를 보고 구분해야 합니다.',
    ],
  ),
];
