import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 등위접속사1 · 대등한 요소를 연결하고 반복을 줄이다
/// 원고: Downloads/50_접속사1_등위접속사의원리_내용정리_개정최종본.docx
/// 맵 unitIndex 129 · IDs: E-GR-D-52-T/P
/// Word 헤더 앱 맵 50 · E-GR-B-34 는 쓰지 않음.

const grammarCoordConjLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52-T',
    unitIndex: 52,
    kind: GrammarNodeKind.theory,
    titleKo: '52 등위접속사1',
    subtitleKo: '등위접속사의 원리 · 대등한 요소를 연결하고 반복을 줄이다',
    goalKo:
        '등위접속사가 번역어가 아니라 같은 수준의 요소를 연결하는 구조임을 이해합니다. '
        'and / but / or / so / for / yet / nor가 추가·대비·선택·결과·이유 등의 관계를 보여 주고, '
        '같은 주어·동사를 공유하면 반복을 줄일 수 있음을 익힙니다. '
        'both A and B 같은 상관접속사도 A와 B를 같은 수준으로 묶는 원리로 읽습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52-P',
    unitIndex: 52,
    kind: GrammarNodeKind.practice,
    titleKo: '52 연습문제',
    subtitleKo: '대등 연결 · 생략 · 상관접속사 작문',
    goalKo: '무엇과 무엇이 같은 수준인지 먼저 보고, 관계와 생략을 살려 문장을 세웁니다.',
  ),
];

const d52Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '등위접속사',
    definition: '같은 수준의 단어·구·절을 나란히 잇는 말입니다. and / but / or / so / for / yet / nor.',
  ),
  GrammarGlossaryEntry(
    term: '대등',
    definition: '한쪽이 다른 쪽에 종속되지 않고, 같은 문법 자리와 역할에 놓인 관계입니다.',
  ),
  GrammarGlossaryEntry(
    term: '병렬구조',
    definition: '접속사로 이은 요소가 같은 문법 역할을 하도록 맞춘 구조입니다.',
  ),
  GrammarGlossaryEntry(
    term: '공통 부분 생략',
    definition: '같은 주어·동사처럼 이미 드러난 말을 한 번만 남기는 일. 아무 말이나 지우는 것이 아니다.',
  ),
  GrammarGlossaryEntry(
    term: '상관접속사',
    definition:
        'A와 B를 짝으로 묶는 표현입니다. both A and B / either A or B / neither A nor B / not only A but also B.',
  ),
];

final d52Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '등위접속사는 ‘그리고 / 그러나 / 또는’의 번역어가 아닙니다. 같은 수준의 요소를 연결하는 구조입니다.',
      '단어·구·절이 서로 같은 문법 자리와 역할을 가질 때 대등하게 연결될 수 있습니다.',
      'and / but / or / so / for / yet / nor가 두 내용을 잇으면서 추가·대비·선택·결과·이유 등의 관계를 보여 줍니다.',
      '같은 주어나 동사처럼 반복되는 부분을 생략하면 더 간결한 병렬구조가 됩니다.',
      '쉼표는 여러 병렬 요소의 경계를 나누고, 마지막 and / or가 목록의 끝을 보여 줍니다.',
      'both A and B / either A or B / neither A nor B / not only A but also B도 A와 B를 같은 수준으로 잇습니다.',
      '한 줄 정리 : 등위접속사는 같은 수준의 요소를 잇고, 관계를 보여 주며, 반복을 줄여 문장을 간결하게 만듭니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '한국어의 ‘그리고, 그러나, 또는’과 뜻이 닮아도, 영어에서는 무엇과 무엇을 같은 수준에서 잇는지가 먼저입니다.',
      '<<Tom likes soccer, and Jane likes basketball.>>  →  톰은 축구를 좋아하고 제인은 농구를 좋아한다.\n'
          '두 개의 완전한 절이 and로 대등하게 연결됩니다. 앞절 Tom–likes–soccer / 뒤절 Jane–likes–basketball.',
      '<<She likes reading and swimming.>>  →  그녀는 독서와 수영을 좋아한다.\n'
          'reading과 swimming이 likes의 같은 목적어 자리에서 연결됩니다.',
      'and 자체만 보지 말고, and의 왼쪽과 오른쪽에 무엇이 놓였는지를 봅니다.',
      '한 줄 정리 : 등위접속사는 같은 문법적 수준과 역할을 가진 요소를 연결합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 등위란 무엇일까 · 같은 자리에 놓인 요소',
    paragraphs: [
      '등위는 한쪽이 다른 쪽에 종속되지 않고, 같은 수준에서 나란히 놓인 관계입니다. 길이가 같아야 한다는 뜻이 아닙니다.',
      '명사: <<Tom and Jane are friends.>>  →  Tom / Jane',
      '형용사: <<She is kind and careful.>>  →  kind / careful',
      '동사: <<He opened the door and walked outside.>>  →  opened / walked',
      '구: <<She studies in the morning and at night.>>  →  in the morning / at night',
      '절: <<I was tired, but I finished my homework.>>  →  I was tired / I finished my homework',
      '한 줄 정리 : 등위접속사 앞뒤는 길이보다 문법적 역할과 수준이 맞아야 합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52-a1',
        prompt: 'and가 연결하는 것은?',
        sentence: 'She is kind and careful.',
        options: ['She와 is', 'kind와 careful', 'is와 kind', '문장 전체'],
        correctIndex: 1,
        explanation: 'kind와 careful은 모두 She를 설명하는 같은 보어 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'd52-a2',
        prompt: '생략된 공통 요소로 가장 알맞은 것은?',
        sentence: 'He opened the door and walked outside.',
        options: ['He', 'the door', 'outside', 'and'],
        correctIndex: 0,
        explanation: 'opened와 walked가 같은 주어 He를 공유하므로 두 번째 He가 반복되지 않았습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd52-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '등위접속사는 항상 완전한 문장 두 개만 연결한다.',
        correctIsO: false,
        explanation: '단어·구·절 등 같은 수준의 여러 요소를 연결할 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. and / but / or / so · 관계를 함께 표시하다',
    paragraphs: [
      '접속사는 두 내용을 붙이는 표지만이 아닙니다. 화자가 두 내용을 어떤 관계로 묶는지를 함께 보여 줍니다.',
      '<<and>> 추가 · 같은 흐름  <<I opened the door, and he came in.>>  →  나는 문을 열었고 그는 들어왔다.',
      '<<but>> 대비 · 예상과 다른 방향  <<I was tired, but I studied.>>  →  나는 피곤했지만 공부했다.',
      '<<or>> 선택 · 가능한 두 갈래  <<You can stay here, or you can come with us.>>  →  너는 여기 머물거나 우리와 함께 갈 수 있다.',
      '<<so>> 앞 내용에서 결과가 이어짐  <<It was raining, so I stayed home.>>  →  비가 오고 있어서 나는 집에 있었다.',
      '같은 등위접속사 무리에는 for / yet / nor도 있습니다. 뜻은 종속절 접속사와 닮아 보여도, 문장에서는 같은 수준의 절을 나란히 잇습니다.',
      '<<for>> 이유를 잇는 등위 연결  <<He stayed home, for he was sick.>>  →  뜻은 because와 닮았지만, for는 앞 절과 뒤 절을 대등하게 잇는 등위접속사입니다. 문장 맨 앞에 두거나 부사절처럼 종속시키는 쓰임은 기본적으로 생각하지 않습니다.',
      '<<yet>> 대비 · but과 가까운 느낌  <<It was raining, yet they played outside.>>  →  비가 오고 있었는데도 그들은 밖에서 놀았습니다. ‘그런데도’라는 느낌이 있습니다.',
      '<<nor>> 앞의 부정을 이어 받음  <<She did not call, nor did she write.>>  →  전화도 하지 않았고, 편지도 쓰지 않았습니다. nor 뒤에는 어순이 달라질 수 있습니다.',
      '한 줄 정리 : and는 추가, but / yet은 대비, or은 선택, so는 결과, for는 이유의 등위 연결, nor는 부정의 이어짐을 보여 줍니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52-b1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I was tired, ___ I finished my homework.',
        options: ['and', 'but', 'or', 'so'],
        correctIndex: 1,
        explanation: '피곤했지만 숙제를 끝냈다는 예상과 다른 방향의 대비입니다.',
      ),
      GrammarMcProblem(
        id: 'd52-b2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'It was raining, ___ I stayed home.',
        options: ['but', 'or', 'so', 'and만 가능'],
        correctIndex: 2,
        explanation: '앞의 비가 온다는 내용에서 뒤의 결과가 이어집니다.',
      ),
      GrammarMcProblem(
        id: 'd52-b3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'You can stay here, ___ you can come with us.',
        options: ['or', 'so', 'but', 'neither'],
        correctIndex: 0,
        explanation: '두 선택지를 제시합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 왜 반복되는 표현을 줄일 수 있을까?',
    paragraphs: [
      '대등하게 연결된 두 요소가 같은 주어·동사·목적어를 공유하면, 이미 드러난 부분을 반복하지 않고 생략할 수 있습니다.',
      '<<He opened the door, and he walked outside.>>  →  문법적으로 가능하지만 같은 주어 he가 반복됩니다.',
      '<<He opened the door and walked outside.>>  →  opened와 walked가 같은 주어 He에 연결되므로 두 번째 he를 반복하지 않아도 됩니다.',
      '<<She bought apples and oranges.>>  →  apples와 oranges가 모두 bought의 목적어 자리이므로 bought를 두 번 반복할 필요가 없습니다.',
      '이런 생략은 아무 말이나 지우는 것이 아닙니다. 두 요소가 실제로 같은 자리를 공유할 때, 중복되는 부분을 한 번만 남기는 방식입니다.',
      '한 줄 정리 : 병렬구조의 생략은 같은 구조가 반복될 때, 공통 부분을 한 번만 표현하는 원리입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 병렬구조 · 접속사 앞뒤의 모양을 맞추기',
    paragraphs: [
      '같은 수준의 요소를 이을 때는 가능한 한 형태와 문법 역할도 맞추는 것이 자연스럽습니다.',
      '<<She likes reading and swimming.>>  →  reading / swimming : 둘 다 동명사이며 likes의 목적어 자리입니다.',
      '<<She wants to read and to write.>>  →  to read / to write : 같은 형태가 병렬됩니다.',
      '<<He is kind, patient, and honest.>>  →  kind / patient / honest가 모두 주어 He를 설명하는 형용사입니다.',
      '접속사 바로 옆 단어가 같은 품사인가만 보지 말고, 실제로 무엇과 무엇이 같은 역할로 연결되는지를 먼저 확인합니다.',
      '한 줄 정리 : 병렬구조는 접속사로 연결된 요소가 같은 문법적 역할을 하도록 맞추는 구조입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 쉼표는 어디까지가 병렬 목록인지 보여 준다',
    paragraphs: [
      '세 개 이상의 같은 수준 요소를 나열할 때는 쉼표로 각 항목을 나누고, 마지막 항목 앞에 and 또는 or를 붙이는 방식이 자주 쓰입니다.',
      '<<I bought apples, oranges, bananas, and grapes.>>  →  네 명사가 모두 bought의 목적어 자리입니다.',
      '<<You can choose red, blue, green, or yellow.>>  →  네 색이 choose의 같은 목적어 자리이며 마지막 or가 선택 목록의 끝을 보여 줍니다.',
      '마지막 항목 앞의 쉼표는 문체에 따라 쓰지 않는 경우도 있습니다. 학습 단계에서는 A, B, C, and D처럼 표시하면 병렬 범위를 알아보기 쉽습니다.',
      '쉼표 자체가 대등관계를 만드는 것이 아닙니다. 같은 역할의 요소들이 나열되어 있고 접속사가 그 관계를 완성합니다.',
      '한 줄 정리 : 쉼표는 병렬 요소를 나누고, 마지막 and / or는 같은 수준의 목록이 어디까지인지 보여 줍니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52-c1',
        prompt: '같은 수준으로 나열된 것은?',
        sentence: 'I bought apples, oranges, bananas, and grapes.',
        options: ['bought와 apples', '네 개의 과일 명사', 'I와 grapes', 'commas와 and'],
        correctIndex: 1,
        explanation: '네 명사가 모두 bought의 목적어 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'd52-c2',
        prompt: '병렬관계가 가장 자연스러운 것은?',
        options: [
          'She likes reading and swimming.',
          'She likes reading and to swim.',
          'She likes read and swimming.',
          'She likes to reading and swim.',
        ],
        sentence: 'She likes ___ and ___.',
        correctIndex: 0,
        explanation: 'reading과 swimming이 같은 형태·역할로 병렬됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52-c3',
        prompt: '여러 항목의 마지막에 and / or를 쓰는 주요 이유는?',
        sentence: 'apples, oranges, bananas, and grapes',
        options: [
          '문장을 그저 더 길고 복잡하게 보이도록 만들기 위해',
          '병렬 목록의 마지막 연결과 범위를 보여 주기 위해',
          '사이에 있는 쉼표를 모두 없애고 항목을 붙이기 위해',
          '나열한 과일 전체를 문장의 주어 자리로 만들기 위해',
        ],
        correctIndex: 1,
        explanation: '마지막 접속사가 같은 수준의 항목들이 어디까지 이어지는지 보여 줍니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 절과 절을 연결할 때 · 각 절의 뼈대는 남아 있다',
    paragraphs: [
      '<<My brother likes soccer, but I like basketball.>>  →  앞절 My brother–likes–soccer / 뒤절 I–like–basketball.',
      '<<She opened the window, and fresh air came in.>>  →  두 절은 and로 연결되어도 각각 자기 주어와 핵심 동사를 유지합니다.',
      '접속사가 문장을 길게 만들더라도 앞뒤의 주어·동사 관계는 사라지지 않습니다. 접속사를 기준으로 두 덩어리를 나누고 각각의 뼈대를 찾으면 구조가 다시 보입니다.',
      '한 줄 정리 : 절과 절이 연결되어도 각 절의 주어와 동사는 그대로 유지됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 상관접속사 · 두 요소를 짝으로 묶다',
    paragraphs: [
      '일부 접속 표현은 두 부분이 한 쌍으로 움직입니다. 학교 문법에서는 이런 표현을 상관접속사라고 부릅니다.',
      '<<both A and B>> A와 B 둘 다  <<She likes both reading and swimming.>>',
      '<<either A or B>> A 또는 B 둘 중 하나  <<You can choose either tea or coffee.>>',
      '<<neither A nor B>> A도 B도 아님  <<He likes neither tea nor coffee.>>',
      '<<not only A but also B>> A뿐만 아니라 B도  <<She is not only kind but also patient.>>',
      '숙어로만 외우지 말고 A와 B에 무엇이 들어가고 두 요소가 같은 역할을 하는지 확인합니다. reading / swimming은 같은 목적어 자리, kind / patient는 같은 주격보어 자리입니다.',
      '한 줄 정리 : 상관접속사도 결국 A와 B를 같은 수준의 병렬관계로 묶는 표현입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52-d1',
        prompt: 'both A and B의 의미는?',
        sentence: 'both A and B',
        options: ['A 또는 B', 'A와 B 둘 다', 'A도 B도 아님', 'A 때문에 B'],
        correctIndex: 1,
        explanation: 'both ... and ...는 두 요소를 모두 포함합니다.',
      ),
      GrammarMcProblem(
        id: 'd52-d2',
        prompt: 'tea와 coffee의 관계는?',
        sentence: 'either tea or coffee',
        options: ['서로 다른 문장형식', '같은 선택 자리의 대등한 명사', '주어와 보어', '원인과 결과'],
        correctIndex: 1,
        explanation: '둘 다 choose 등의 같은 목적어/선택 자리에서 연결될 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52-d3',
        prompt: '병렬되는 것은?',
        sentence: 'not only kind but also patient',
        options: ['not only와 patient', 'kind와 patient', 'but와 also', '주어와 동사'],
        correctIndex: 1,
        explanation: '두 형용사가 같은 보어 자리에서 병렬됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8. 등위접속사를 볼 때 무엇을 먼저 판단할까?',
    paragraphs: [
      'and / but / or가 보인다고 바로 앞뒤 한 단어만 묶으면 안 됩니다. 실제 병렬 범위가 단어인지, 구인지, 절인지 확인해야 합니다.',
      '<<He bought a red shirt and black shoes.>>  →  a red shirt / black shoes : 명사구 전체가 병렬됩니다.',
      '<<He opened the door and walked into the room.>>  →  opened the door / walked into the room : 동사구가 같은 주어 He에 연결됩니다.',
      '① 접속사 또는 상관접속사 표현을 찾습니다.\n'
          '② 왼쪽과 오른쪽에서 무엇이 연결되는지 확인합니다. → 단어 / 구 / 절\n'
          '③ 두 요소가 같은 역할과 같은 수준에 있는지 봅니다.\n'
          '④ 같은 주어·동사 등 공통 부분이 있다면 무엇이 생략되어 있는지 확인합니다.\n'
          '⑤ and / but / or / so / for / yet / nor가 추가·대비·선택·결과·이유 중 어떤 관계인지 봅니다.\n'
          '⑥ 여러 요소가 쉼표로 나열되면 마지막 and / or까지 확인해 병렬 범위를 찾습니다.\n'
          '⑦ both A and B에서는 A와 B의 형태와 역할이 맞는지 확인합니다.',
      '한 줄 정리 : 접속사 → 병렬 범위 → 같은 역할 → 생략된 공통 부분 → 의미 관계 순서로 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '등위접속사는 같은 수준의 단어·구·절을 연결하면서 추가·대비·선택·결과의 관계를 보여 줍니다.',
      '병렬되는 요소가 같은 역할을 공유하면 반복되는 주어·동사 등을 줄일 수 있고, 여러 요소를 나열할 때는 쉼표와 마지막 and / or가 병렬 범위를 보여 줍니다.',
      '상관접속사도 숙어가 아니라 A와 B를 같은 자리에 놓는 같은 원리입니다.',
      '다음 단원 접속사2에서는 병렬 범위와 생략 가능 여부를 더 정확히 가릅니다.',
    ],
  ),
];
