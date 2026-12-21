import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-12 전치사1 — 수식어구 · 의미 영역 · 기본 전치사 · 동사 결합
/// 상세 원고: docs/english_grammar/prep_track/

const b12Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 수식어구로서의 전치사',
    paragraphs: [
      'B-00에서 문장은 핵심(주어·동사 관계)과 수식어구로 읽었습니다. '
          '전치사구는 그중 대표적인 수식어구입니다.',
      '전치사구는 해석으로 “~에”, “~와 함께”처럼 쓰는 경우가 많아서 '
          '뒤에 명사(대명사)가 와야 하고, 그래서 전치사 + 명사 묶음을 '
          '전치사구라고 부릅니다.',
      '전치사 + 명사(대명사) → 언제·어디·누구와·무엇에 대해 등 '
          '장면을 핵심 뒤에 붙이는 경우가 많습니다.',
      '예) They play in the park. → 핵심 They–play / 수식어구 in the park (어디서)',
      '예) She waited for the bus. → 핵심 She–waited / for the bus 는 장면·대상 쪽 정보',
      '목표: 전치사를 한국어 한 단어로 외우지 않고, '
          '그 단어가 열 수 있는 의미 영역을 넓혀 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 전치사의 의미는 하나가 아니다',
    paragraphs: [
      '한국어로 for 를 “~를 위해”로만 배우기 쉽지만, '
          '영어 for 는 그보다 넓은 의미 영역에서 쓰입니다. '
          '(다른 전치사도 마찬가지로 “한 뜻”에 가두지 않습니다.)',
      '· 목적·의도: I study for the test. (시험을 위해 공부한다)',
      '· 수혜·대상: This gift is for you. (너를 위한 선물)',
      '· 기간: She stayed for three days. (사흘 동안)',
      '· 이유·원인 쪽: He is famous for his songs. (그 노래들로 유명하다)',
      '· 교환·대가: I paid ten dollars for the book. (그 책 값으로 10달러)',
      '문장 핵심과 명사에 따라 해석 영역이 달라집니다. '
          '한 줄 한국어에 가두지 말고, 문장 속 의미 영역을 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 기본적으로 알아 둘 전치사 · 의미 자리',
    paragraphs: [
      '아래는 완벽한 사전이 아니라, “이 전치사가 어떤 의미 자리를 여는가?”를 '
          '묻는 기초 지도입니다.',
      '· in: 공간·시간 안 — The cat sleeps in the box. / We swim in July.',
      '· on: 면·선·요일 등 — A pizza is on the table. / We meet on Monday.',
      '· at: 점·시각 — Wait at the door. / The show starts at 7.',
      '· to: 방향·도달 — Birds fly to the south. / Give it to me.',
      '· from: 출발·출처 — A letter came from grandma. / Juice from oranges.',
      '· with: 함께·도구 — I draw with a purple pen. / I walk with my dog.',
      '· by: 수단·근처·행위자 — Go by bus. / Sit by the window.',
      '· about: ~에 대해 — Talk about space robots. / a book about animals',
      'about은 “약, 대략”의 뜻으로도 쓰입니다. about ten cookies. '
          '이 쓰임은 “~에 대해”와 자리가 다르므로, 문맥이 주제를 말하는지 수량을 어림하는지를 가릅니다.',
      '· of: 소속·내용·부분 — A cup of hot chocolate. / the color of the sky.',
      '암기 목록보다 문장 속 의미 자리를 먼저 잡습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 동사와 잘 붙는 전치사 (이미지로)',
    paragraphs: [
      '동사와 전치사가 자주 붙는 이유는 무작정이 아니라, '
          '동사의 장면과 전치사의 의미 자리가 맞물려서인 경우가 많습니다. '
          '이미지를 떠올리며 차이를 읽습니다.',
      '· look at: 시선을 한 대상에 — She looks at the funny frog on the wall.',
      '· look for: 찾다(목표 쪽) — He looks for his missing sock under the bed.',
      '· look into: 들여다보며 조사하다 — The detective looks into the strange cookie case.',
      '· listen to: 귀를 그쪽으로 — Listen to the rain on the roof.',
      '· wait for: 기다릴 대상 — We wait for the ice-cream truck.',
      '· depend on: 기대어 있는 면 — Plants depend on sunlight.',
      '· think about / of: ~에 대해 생각 / 떠올림 — Think about the plan. / I think of pizza.',
      '· arrive at / in: 점·좁은 곳 vs 넓은 지역 — arrive at the gate / arrive in Busan.',
      '· be good at: 잘하는 분야(점) — She is good at drawing dragons.',
      '· be good for: 이로운 대상 — Milk is good for your bones.',
      '같은 look 이라도 at / for / into 에 따라 장면이 달라집니다. '
          '동사+전치사 조합으로 의미가 갈라지는 경우가 많습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 같이 읽기 · 한 줄 기억',
    paragraphs: [
      'A) They play in the park. → 수식어구 in the park (어디)',
      'B) This book is for you. / She stayed for a week. → for 의 수혜 vs 기간',
      'C) He looked at the map. / looked for keys. / looked into the case. → look 자리 차이',
      'D) She is good at math. / Sleep is good for you. → at vs for',
      'E) We talked about the plan. → about = ~에 대해',
      '한 줄: 전치사 = 수식어구의 대표 부품. '
          '의미 영역 + 동사와 맞물리는 자리를 읽습니다. '
          '07 전치사구에서 전치사구가 형식을 바꾸지 않는다는 점을 배웠고, '
          '이 단원에서 기본 의미 자리와 동사와의 결합까지 살펴보았습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 수식어구와 의미 영역',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b12-a1',
        prompt: '수식어구(전치사구)에 해당하는 것은?',
        sentence: 'They play in the park.',
        options: ['They play', 'in the park', 'They', 'play'],
        correctIndex: 1,
        explanation: '핵심은 They–play입니다. in the park는 전치사+명사로 ‘어디서’를 더하는 수식어구입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-a2',
        prompt: '전치사구가 되려면 보통 무엇이 필요한가?',
        sentence: 'in / on / for …',
        options: [
          '전치사만 있으면 된다',
          '전치사 + 명사(대명사)가 모이는 경우가 많다',
          '항상 동사만 붙인다',
          '과거시제 표지',
        ],
        correctIndex: 1,
        explanation: '전치사 뒤에 명사(대명사)가 모여 전치사구가 되는 경우가 많습니다.',
      ),
      GrammarMcProblem(
        id: 'b12-b1',
        prompt: 'for의 의미 영역에 가장 가까운 것은?',
        sentence: 'She stayed for three days.',
        options: ['목적(~를 위해)', '기간(~동안)', '방향', '시제'],
        correctIndex: 1,
        explanation: 'for three days는 기간의 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-b2',
        prompt: 'for의 의미 영역에 가장 가까운 것은?',
        sentence: 'This present is for you.',
        options: ['기간', '수혜·대상', '출발점', '진리'],
        correctIndex: 1,
        explanation: 'for you는 수혜·대상의 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-b3',
        prompt: 'for의 의미 영역에 가장 가까운 것은?',
        sentence: 'He is famous for his novels.',
        options: ['기간', '이유·원인 쪽(~로 유명)', '임박 미래', '주어'],
        correctIndex: 1,
        explanation: 'famous for는 ‘그것으로 유명하다’는 이유·원인 쪽에 가깝습니다.',
      ),
      GrammarMcProblem(
        id: 'b12-b4',
        prompt: '설명으로 옳은 것은?',
        sentence: '전치사의 의미',
        options: [
          '항상 한국어 한 단어로만 고정한다.',
          '문맥에 따라 여러 의미 영역을 열 수 있다.',
          '전치사는 핵심 동사와 같다.',
          'for만 여러 뜻이고 다른 전치사는 한 뜻뿐이다.',
        ],
        correctIndex: 1,
        explanation: '전치사는 문맥에 따라 여러 의미 영역을 열 수 있으므로, 한 줄 한국어에 가두지 않습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 자리와 동사 결합',
    paragraphs: ['의미 자리와 동사와의 결합을 가려 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b12-c1',
        prompt: '빈칸에 자연스러운 것은? (책상 위 면)',
        sentence: 'The pizza is ___ the table.',
        options: ['in', 'on', 'at', 'for'],
        correctIndex: 1,
        explanation: 'on은 면 위 접촉의 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-c2',
        prompt: '빈칸에 자연스러운 것은? (시각의 점)',
        sentence: "Let's meet ___ 3 o'clock.",
        options: ['on', 'in', 'at', 'of'],
        correctIndex: 2,
        explanation: 'at은 점·시각의 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-c3',
        prompt: '빈칸에 자연스러운 것은? (방향·도달)',
        sentence: 'Birds fly ___ the south in winter.',
        options: ['to', 'from', 'about', 'for'],
        correctIndex: 0,
        explanation: 'fly to는 방향·도달의 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-c4',
        prompt: '빈칸에 자연스러운 것은? (상자 안)',
        sentence: 'The cat sleeps ___ the box.',
        options: ['on', 'in', 'at', 'by'],
        correctIndex: 1,
        explanation: 'in은 공간 안의 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-d1',
        prompt: '시선을 벽에 붙은 개구리에 둘 때 자연스러운 것은?',
        sentence: 'She looked ___ the funny frog on the wall.',
        options: ['for', 'at', 'from', 'of'],
        correctIndex: 1,
        explanation: 'look at은 시선을 한 대상에 두는 결합입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-d2',
        prompt: '잃어버린 양말을 찾을 때 자연스러운 것은?',
        sentence: 'He looked ___ his missing sock under the bed.',
        options: ['at', 'for', 'in', 'by'],
        correctIndex: 1,
        explanation: 'look for는 목표 쪽을 찾는 결합입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-d3',
        prompt: '사건을 조사할 때 자연스러운 것은?',
        sentence: 'The detective looked ___ the strange cookie case.',
        options: ['at', 'for', 'into', 'of'],
        correctIndex: 2,
        explanation: 'look into는 들여다보며 조사하는 결합입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-d5',
        prompt: '용 그리기를 잘한다는 뜻으로 자연스러운 것은?',
        sentence: 'She is good ___ drawing dragons.',
        options: ['for', 'at', 'from', 'into'],
        correctIndex: 1,
        explanation: 'be good at은 잘하는 분야의 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-d6',
        prompt: '뼈에 좋다는 뜻으로 자연스러운 것은?',
        sentence: 'Milk is good ___ your bones.',
        options: ['at', 'for', 'on', 'into'],
        correctIndex: 1,
        explanation: 'be good for는 이로운 대상의 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'b12-about',
        prompt: 'about의 쓰임으로 알맞은 것은?',
        sentence: 'a book about animals / about ten cookies',
        options: [
          '두 표현의 about은 모두 “~에 대해”이다',
          '앞은 주제(~에 대해), 뒤는 수량을 어림하는 “약, 대략”이다',
          '두 표현의 about은 모두 “약, 대략”이다',
          'about은 전치사로 쓸 수 없다',
        ],
        correctIndex: 1,
        explanation: 'a book about animals는 주제이고, about ten cookies는 수량을 어림하는 쓰임입니다.',
      ),
    ],
  ),
];

const b12Practice = <GrammarMcProblem>[
  GrammarMcProblem(
    id: 'b12-1',
    prompt: '수식어구(전치사구)에 해당하는 것은?',
    sentence: 'They play in the park.',
    options: [
      'They play (그들은 논다)',
      'in the park (공원에서)',
      'They (그들)',
      'play (논다)',
    ],
    correctIndex: 1,
    explanation: '핵심 They–play. in the park 는 어디서(전치사+명사 = 수식어구).',
  ),
  GrammarMcProblem(
    id: 'b12-2',
    prompt: '다음 중 전치사구 전체를 고르세요.',
    sentence: 'The keys are on the desk.',
    options: [
      'the keys',
      'on the desk',
      'are on',
      'the desk',
    ],
    correctIndex: 1,
    explanation: 'on과 그 뒤의 명사구 the desk를 함께 묶은 on the desk가 전치사구입니다.',
  ),
  GrammarMcProblem(
    id: 'b12-3',
    prompt: '이 문장에서 for 의 의미 영역에 가장 가까운 것은?',
    sentence: 'She stayed for three days.',
    options: [
      '목적(~를 위해)',
      '기간(~동안)',
      '교환(값으로)',
      '방향(…쪽으로)',
    ],
    correctIndex: 1,
    explanation: 'for three days = 기간 자리. “위해”로만 읽으면 어색합니다.',
  ),
  GrammarMcProblem(
    id: 'b12-4',
    prompt: '이 문장에서 for 의 의미 영역에 가장 가까운 것은?',
    sentence: 'This present is for you.',
    options: [
      '기간',
      '수혜·대상(너를 위한)',
      '출발점(from 자리)',
      '불변의 진리',
    ],
    correctIndex: 1,
    explanation: 'for you = 수혜·대상 자리.',
  ),
  GrammarMcProblem(
    id: 'b12-5',
    prompt: '이 문장에서 for 의 의미 영역에 가장 가까운 것은?',
    sentence: 'He is famous for his novels.',
    options: [
      '기간',
      '이유·원인 쪽(~로 유명)',
      '임박 미래',
      '주어',
    ],
    correctIndex: 1,
    explanation: 'famous for = ~로 유명(이유·근거 자리).',
  ),
  GrammarMcProblem(
    id: 'b12-6',
    prompt: '설명으로 옳은 것은?',
    sentence: '전치사의 의미',
    options: [
      '항상 한국어 한 단어로만 고정한다.',
      '문맥에 따라 여러 의미 영역을 열 수 있다.',
      '전치사는 핵심 동사와 같다.',
      'for 만 여러 뜻이고 다른 전치사는 한 뜻뿐이다.',
    ],
    correctIndex: 1,
    explanation: '한 뜻 암기가 아니라 의미 영역을 넓혀 읽습니다.',
  ),
  GrammarMcProblem(
    id: 'b12-7',
    prompt: '빈칸에 자연스러운 전치사는? (책상 위 면)',
    sentence: 'The pizza is ___ the table.',
    options: ['in', 'on', 'at only as a verb', 'for three days'],
    correctIndex: 1,
    explanation: 'on = 면 위 접촉 자리.',
  ),
  GrammarMcProblem(
    id: 'b12-8',
    prompt: '빈칸에 자연스러운 전치사는? (시선을 그림에)',
    sentence: 'She looked ___ the funny frog on the wall.',
    options: ['for', 'at', 'from', 'of'],
    correctIndex: 1,
    explanation: 'look at = 시선을 점·대상에. at 의 ‘점’ 자리.',
  ),
  GrammarMcProblem(
    id: 'b12-9',
    prompt: '빈칸에 자연스러운 전치사는? (찾다)',
    sentence: 'He looked ___ his missing sock under the bed.',
    options: ['at', 'for', 'in', 'by'],
    correctIndex: 1,
    explanation: 'look for = 찾다. for 의 목표·구하는 쪽 자리.',
  ),
  GrammarMcProblem(
    id: 'b12-10',
    prompt: '빈칸에 자연스러운 전치사는? (조사하다)',
    sentence: 'The detective looked ___ the strange cookie case.',
    options: ['at only', 'for always', 'into', 'of'],
    correctIndex: 2,
    explanation: 'look into = 들여다보며 조사하다.',
  ),
  GrammarMcProblem(
    id: 'b12-11',
    prompt: '동사+전치사 결합으로 알맞은 것은?',
    sentence: '귀를 기울여 듣다',
    options: [
      'listen at',
      'listen to',
      'listen for always only',
      'listen of',
    ],
    correctIndex: 1,
    explanation: 'listen to — to 의 방향·도달 자리와 맞음.',
  ),
  GrammarMcProblem(
    id: 'b12-12',
    prompt: '빈칸에 자연스러운 것은? (잘하는 분야)',
    sentence: 'She is good ___ drawing dragons.',
    options: ['for', 'at', 'from', 'into'],
    correctIndex: 1,
    explanation: 'be good at = ~를 잘한다 (분야·점 자리).',
  ),
  GrammarMcProblem(
    id: 'b12-13',
    prompt: '빈칸에 자연스러운 것은? (이롭다)',
    sentence: 'Milk is good ___ your bones.',
    options: ['at', 'for', 'on only', 'into'],
    correctIndex: 1,
    explanation: 'be good for = ~에 좋다 (이로운 대상).',
  ),
  GrammarMcProblem(
    id: 'b12-14',
    prompt: '결합 이유로 가장 알맞은 것은?',
    sentence: 'wait for the ice-cream truck',
    options: [
      'for 가 습관 현재 전용이라서',
      'wait 의 “기다림”이 for 의 대상·목적 자리와 잘 맞아서',
      'for 가 항상 기간만 뜻해서',
      '전치사는 동사와 무관해서',
    ],
    correctIndex: 1,
    explanation: '동사 장면 + 전치사 자리가 맞물려 자연스러운 결합이 됩니다.',
  ),
];
