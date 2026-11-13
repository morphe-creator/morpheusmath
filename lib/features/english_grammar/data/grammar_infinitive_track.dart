import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-21 to부정사1 · B-21B to부정사2 · B-21C to부정사3 · B-21D to부정사4 · B-21E to부정사5
/// 원고: Downloads/35–39_to부정사*_내용정리_개정최종본.docx
/// 맵 unitIndex 39–43 · IDs: E-GR-B-21 / B-21B / B-21C / B-21D / B-21E
/// Word 번호 35–39 ≠ 앱 맵. Word 헤더의 B-22~B-25는 접속사 ID와 겹치지 않게 쓰지 않음.

const grammarInfinitiveLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-21-T',
    unitIndex: 38,
    kind: GrammarNodeKind.theory,
    titleKo: '38 to부정사1',
    subtitleKo: 'to + 동사원형 · 행동을 하나의 덩어리로 연결하기',
    goalKo:
        'to + 동사원형이 행동 하나를 덩어리로 만들어 마음·희망·계획·결정이나 목적에 잇는 형태임을 이해합니다. '
        '전치사 to와 구분하고, 안쪽 동사 성질이 남아 있음을 봅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-21-P',
    unitIndex: 38,
    kind: GrammarNodeKind.practice,
    titleKo: '38 연습문제',
    subtitleKo: '마음·목적 작문',
    goalKo: 'want/hope/plan/decide와 목적의 to V로 짧은 문장을 세웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-21B-T',
    unitIndex: 39,
    kind: GrammarNodeKind.theory,
    titleKo: '39 to부정사2',
    subtitleKo: '같은 to V · 문장에서 맡는 세 가지 역할',
    goalKo: '같은 to V라도 명사 역할·앞 명사 설명·행동·상태에 정보를 더하는 일이 다름을, 하는 일과 앞뒤 관계로 구분합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-21B-P',
    unitIndex: 39,
    kind: GrammarNodeKind.practice,
    titleKo: '39 연습문제',
    subtitleKo: '역할과 관계 작문',
    goalKo: '명사적·형용사적·부사적 용법을 하는 일로 구분해 문장을 세웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-21C-T',
    unitIndex: 40,
    kind: GrammarNodeKind.theory,
    titleKo: '40 to부정사3',
    subtitleKo: '동명사와 to부정사 · 같은 행동을 다르게 바라보기',
    goalKo:
        '현재분사·동명사·to부정사를 쓰임으로 구분하고, 동사별 결합과 stop/remember/forget/try, '
        '의문사 + to V를 관계로 읽습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-21C-P',
    unitIndex: 40,
    kind: GrammarNodeKind.practice,
    titleKo: '40 연습문제',
    subtitleKo: '결합·의미 차이 작문',
    goalKo: 'enjoy/decide, stop doing vs to do, 의문사 + to V로 문장을 세웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-21D-T',
    unitIndex: 41,
    kind: GrammarNodeKind.theory,
    titleKo: '41 to부정사4',
    subtitleKo: 'It과 to부정사 · 긴 행동 내용을 자연스럽게 배치하기',
    goalKo: '가주어·가목적어 it, for + 사람 + to V, of와 for의 평가 대상 차이를 역할과 앞뒤 관계로 이해합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-21D-P',
    unitIndex: 41,
    kind: GrammarNodeKind.practice,
    titleKo: '41 연습문제',
    subtitleKo: 'it · for · of 작문',
    goalKo: 'It … to V, for/of + 사람, 가목적어 it으로 문장을 세웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-21E-T',
    unitIndex: 42,
    kind: GrammarNodeKind.theory,
    titleKo: '42 to부정사5',
    subtitleKo: '숙어적 표현 · 자주 함께 쓰이는 to부정사 구조',
    goalKo:
        'too … to, enough to, in order to/so as to, be ready/willing/likely/sure to, '
        'be about to를 앞 의미와 to V의 관계로 읽습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-21E-P',
    unitIndex: 42,
    kind: GrammarNodeKind.practice,
    titleKo: '42 연습문제',
    subtitleKo: '정도·목적·상태 작문',
    goalKo: 'too/enough, 목적 표현, be + 형용사 + to, be about to로 문장을 세웁니다.',
  ),
];

// ─── B-21 to부정사1 ───────────────────────────────────────────────

const b21Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: 'to부정사',
    definition: 'to + 동사원형으로 행동 하나를 덩어리로 만들어 다른 말과 연결하는 형태입니다. I want to swim',
  ),
  GrammarGlossaryEntry(
    term: '전치사 to',
    definition:
        '장소·방향·관계 등을 나타내며 뒤에 명사·동명사가 옴입니다. go to the park / look forward to swimming',
  ),
  GrammarGlossaryEntry(
    term: '목적의 to부정사',
    definition: '앞 행동에 ‘왜?’라고 물었을 때 답이 되는 to V입니다. I went out to buy bread',
  ),
];

const b21Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      'to부정사의 기본 형태가 to + 동사원형임을 이해합니다.',
      'to부정사가 마음·희망·계획·결정이 가리키는 행동을 이어 주는 경우가 많음을 이해합니다.',
      '앞의 행동을 왜 했는지, 즉 목적을 나타낼 때 to부정사가 쓰일 수 있음을 이해합니다.',
      '동명사와 to부정사가 모두 행동을 하나의 덩어리로 만들지만, 바라보는 의미의 방향이 다를 수 있음을 이해합니다.',
      'to부정사의 to와 전치사 to를 구분하고, 안쪽에는 동사의 성질이 남아 목적어·부사·전치사구가 함께 올 수 있음을 이해합니다.',
      '한 줄 정리 : to + 동사원형은 행동 하나를 덩어리로 만들어 다른 말과 연결합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '영어에서는 한 마음이나 행동 뒤에 또 다른 행동을 이어 말해야 할 때가 많습니다. to부정사는 그 행동을 to + 동사원형의 형태로 묶어 앞말과 연결합니다.',
      '<<I want to swim.>>  →  나는 수영하고 싶다. want가 가리키는 행동이 to swim입니다.',
      '<<I went outside to get some air.>>  →  나는 바람을 쐬려고 밖에 나갔다. to get some air가 밖에 나간 목적을 알려 줍니다.',
      '같은 to부정사도 문장 속 관계에 따라 “~하는 것”, “~할”, “~하려고”처럼 자연스럽게 해석될 수 있습니다. 중요한 것은 번역 하나를 외우는 것이 아니라, to V가 앞말과 어떤 관계를 만드는지 보는 것입니다.',
      '한 줄 정리 : to부정사는 미래시제가 아니라, 행동을 하나의 덩어리로 만들어 앞말과 관계를 만드는 형태입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 기본 형태는 to + 동사원형',
    paragraphs: [
      'to부정사의 기본 형태는 to + 동사원형입니다. 동사원형은 시제나 주어에 따라 모양이 바뀌기 전의 기본 형태입니다.',
      'to swim / to eat / to study / to help처럼 형태는 같고, 문장 속에서 “수영하는 것 / 수영할 / 수영하려고”처럼 자연스러운 해석이 달라질 수 있습니다.',
      '<<I want to study.>>  →  나는 공부하고 싶다. to study는 내가 하고 싶은 행동입니다.',
      '<<I went to the library to study.>>  →  나는 공부하려고 도서관에 갔다. to study는 도서관에 간 목적입니다.',
      '두 문장의 to study는 형태가 같지만, 앞말과 맺는 관계가 다르기 때문에 한국어 해석도 달라집니다.',
      '한 줄 정리 : to + 원형의 뜻을 먼저 외우지 말고, 앞말과 어떤 관계인지 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 마음·희망·계획·결정이 가리키는 행동',
    paragraphs: [
      '무엇을 하고 싶은지, 무엇을 바라는지, 무엇을 계획하거나 결정했는지를 이어 말할 때 to부정사가 자주 쓰입니다. 이때 to부정사는 단순히 ‘미래’가 아니라, 앞의 마음이나 생각이 어떤 행동을 내용으로 삼는지 보여 줍니다.',
      '<<I want to swim.>>  →  나는 수영하고 싶다. want의 내용이 to swim입니다.',
      '<<She hopes to win.>>  →  그녀는 이기기를 바란다. 이미 이겼다는 뜻이 아닙니다.',
      '<<We plan to travel next month.>>  →  우리는 다음 달에 여행할 계획이다. / <<He decided to leave early.>>  →  그는 일찍 떠나기로 결정했다.',
      'want, hope, plan, decide는 의미가 서로 다르지만, 모두 뒤의 to V가 앞동사의 구체적인 행동 내용을 보여 준다는 공통점이 있습니다.',
      '한 줄 정리 : want / hope / plan / decide 뒤의 to V는 그 마음이나 생각이 가리키는 행동을 보여 줍니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 앞의 행동을 왜 했는가 · 목적',
    paragraphs: [
      'to부정사는 앞에서 이미 나온 행동 뒤에 붙어 그 행동의 목적을 설명할 수도 있습니다. 이때는 앞의 행동에 ‘왜?’라고 물어보면 관계가 잘 보입니다.',
      '<<I went out to buy bread.>>  →  나는 빵을 사려고 밖에 나갔다. 왜 나갔는가? → 빵을 사려고',
      '<<She came to help me.>>  →  그녀는 나를 도우려고 왔다. / <<We stopped to rest.>>  →  우리는 쉬려고 멈췄다.',
      '<<He went to the park to play soccer.>>  →  그는 축구를 하려고 공원에 갔다.',
      '목적의 to부정사는 앞 행동을 한 이유를 덧붙입니다. 그래서 한국어로는 ‘~하려고’, ‘~하기 위해’처럼 자연스럽게 해석되는 경우가 많습니다.',
      '한 줄 정리 : 앞의 행동에 ‘왜?’라고 물었을 때 to V가 답이 되면 목적 관계로 읽을 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 동명사와 to부정사의 의미 차이',
    paragraphs: [
      '동명사와 to부정사는 모두 동사의 행동을 하나의 덩어리로 만들어 문장에 넣을 수 있습니다. 하지만 자주 나타나는 의미의 방향에는 차이가 있습니다.',
      '동명사는 행동을 활동·경험·사실처럼 바라보는 경우가 많고, to부정사는 행동을 목표·의도·선택처럼 바라보는 경우가 많습니다.',
      '<<I enjoy swimming.>>  →  나는 수영하는 것을 즐긴다. 수영이라는 활동 자체를 즐깁니다.',
      '<<I want to swim.>>  →  나는 수영하고 싶다. 수영하겠다는 마음이 그 행동을 향합니다.',
      '이 차이는 이해를 돕는 대표 이미지입니다. ‘동명사는 항상 이미 한 일’, ‘to부정사는 항상 앞으로 할 일’처럼 절대 규칙으로 외우면 안 됩니다.',
      '한 줄 정리 : 동명사는 활동 자체를, to부정사는 목표·의도처럼 향하는 행동을 나타내는 경우가 많습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. to가 보인다고 항상 to부정사는 아닙니다',
    paragraphs: [
      '영어의 to에는 서로 다른 역할이 있습니다. to부정사를 만드는 to도 있고, 장소·방향·관계 등을 나타내는 전치사 to도 있습니다.',
      '<<I want to swim.>>  →  to부정사의 to + 동사원형 swim.',
      '<<I went to the park.>>  →  전치사 to + 명사 the park.',
      '<<I look forward to swimming.>>  →  전치사 to + 동명사 swimming.',
      '<<I went to the park to swim.>>  →  첫 to는 전치사, 둘째 to는 to부정사입니다. swimming을 뒤에 쓴다고 해서 앞의 to가 자동으로 전치사로 바뀌지는 않습니다.',
      '한 줄 정리 : to의 역할을 먼저 확인합니다. to부정사라면 to + 원형, 전치사 to라면 뒤에 명사·동명사가 올 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. to부정사 안쪽에는 동사의 성질이 남아 있습니다',
    paragraphs: [
      'to부정사는 문장 속에서 하나의 덩어리로 움직이지만, 그 안에 있는 동사는 여전히 동사의 성질을 가지고 있습니다.',
      'to read a book → read → a book이라는 목적어 관계가 남아 있습니다.',
      'to speak English well → speak → English, well → speak 관계가 남아 있습니다.',
      '<<I want to read this book carefully.>>  →  나는 이 책을 주의 깊게 읽고 싶다. 바깥에서는 want → [to read this book carefully], 안쪽에서는 read → this book, carefully → read입니다.',
      '한 줄 정리 : to V는 하나의 덩어리이지만, V는 여전히 목적어·부사·전치사구를 데리고 올 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① to 뒤에 동사원형이 있는가? → to부정사인지 확인합니다.',
      '② 앞말이 원함·희망·계획·결정을 나타내는가? → 그 마음이나 생각이 가리키는 행동인지 봅니다.',
      '③ 앞에 이미 하나의 행동이 있는가? → to V가 ‘왜?’에 답하며 목적을 나타내는지 봅니다.',
      '④ to가 전치사일 가능성은 없는가? → 뒤에 명사나 동명사가 오는지 확인합니다.',
      '⑤ to V 안쪽의 동사가 목적어·부사·전치사구를 필요로 하는지 확인한 뒤, 전체 문장을 자연스러운 한국어로 연결합니다.',
      '한 줄 정리 : 형태 → 앞말과의 관계 → to의 역할 → 안쪽 동사 구조 → 자연스러운 의미의 순서로 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 기본 형태',
    paragraphs: ['to + 동사원형의 자리를 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21-a1',
        prompt: 'to부정사의 기본 형태로 알맞은 것은?',
        sentence: 'to swim',
        options: ['to + 동사원형', 'to + 과거형', 'to + 현재분사만', 'to + 과거분사만'],
        correctIndex: 0,
        explanation: 'to부정사의 기본 형태는 to + 동사원형입니다.',
      ),
      GrammarMcProblem(
        id: 'b21-a2',
        prompt: 'to study가 나타내는 것에 가장 가까운 것은?',
        sentence: 'I want to study.',
        options: ['원하는 행동', '이미 끝난 과거 사실', 'study가 명사를 꾸미는 말', '수동태'],
        correctIndex: 0,
        explanation: 'want가 가리키는 행동이 to study입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b21-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'to부정사는 동사의 뜻은 남지만 문장의 시제를 직접 만들지는 않는다.',
        correctIsO: true,
        explanation: 'to부정사는 동사의 뜻을 가지지만 문장의 시제를 담당하는 핵심 동사는 아닙니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 마음과 생각이 가리키는 행동',
    paragraphs: ['앞동사가 가리키는 행동을 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21-b1',
        prompt: 'to win은?',
        sentence: 'She hopes to win.',
        options: ['바라는 행동', '이미 끝난 결과', '전치사구', '현재분사'],
        correctIndex: 0,
        explanation: 'hope가 가리키는 행동입니다.',
      ),
      GrammarMcProblem(
        id: 'b21-b2',
        prompt: 'to travel은?',
        sentence: 'We plan to travel.',
        options: ['계획한 행동', '여행한 장소', '수동태', '과거시제'],
        correctIndex: 0,
        explanation: 'plan이 가리키는 행동입니다.',
      ),
      GrammarMcProblem(
        id: 'b21-b3',
        prompt: 'to leave는?',
        sentence: 'He decided to leave.',
        options: ['결정한 내용', 'leave를 꾸미는 형용사', '전치사의 목적어', '진행형'],
        correctIndex: 0,
        explanation: 'decide가 가리키는 행동입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 목적',
    paragraphs: ['앞 행동에 ‘왜?’라고 물어봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21-c1',
        prompt: 'to buy bread는?',
        sentence: 'I went out to buy bread.',
        options: ['밖에 나간 목적', '빵의 상태', '과거완료', '수동태'],
        correctIndex: 0,
        explanation: '왜 나갔는가에 답합니다.',
      ),
      GrammarMcProblem(
        id: 'b21-c2',
        prompt: 'to rest는?',
        sentence: 'We stopped to rest.',
        options: ['멈춘 목적', '멈춘 대상', '현재분사', '과거분사'],
        correctIndex: 0,
        explanation: '왜 멈췄는가에 답합니다.',
      ),
      GrammarMcProblem(
        id: 'b21-c3',
        prompt: '목적의 to부정사를 찾을 때 가장 도움이 되는 질문은?',
        sentence: 'I went out to buy bread.',
        options: ['언제?', '왜?', '누구의?', '몇 개?'],
        correctIndex: 1,
        explanation: '앞의 행동을 왜 했는지 물으면 목적 관계가 잘 보입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · 전치사 to와 구분',
    paragraphs: ['to 뒤에 무엇이 오는지 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21-d1',
        prompt: 'to는?',
        sentence: 'I went to the park.',
        options: ['전치사', 'to부정사', '조동사', '과거분사'],
        correctIndex: 0,
        explanation: '뒤에 명사 the park가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'b21-d2',
        prompt: 'to는?',
        sentence: 'I want to swim.',
        options: ['방향을 나타내는 전치사', '동사원형 앞의 to부정사', '절을 잇는 접속사', '과거를 만드는 말'],
        correctIndex: 1,
        explanation: '뒤에 동사원형 swim이 옵니다.',
      ),
      GrammarMcProblem(
        id: 'b21-d3',
        prompt: 'to는?',
        sentence: 'I look forward to swimming.',
        options: ['전치사', 'to부정사', '조동사', '진행형'],
        correctIndex: 0,
        explanation: 'look forward to의 to는 전치사입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b21-d4',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'swimming을 뒤에 쓰면 앞의 to가 자동으로 전치사가 된다.',
        correctIsO: false,
        explanation: 'to의 역할은 문장 구조에 따라 정해집니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 E · 동명사와 비교',
    paragraphs: ['대표 이미지이지 절대 규칙이 아닙니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21-e1',
        prompt: '두 문장의 대표적인 의미 차이로 알맞은 것은?',
        sentence: 'I enjoy swimming. / I want to swim.',
        options: [
          '앞은 활동 자체, 뒤는 마음이 향하는 행동',
          '두 문장 모두 앞으로 할 미래 행동만을 나타낸다',
          'swimming과 to swim이 둘 다 현재분사이다',
          '앞은 수동태이고 뒤는 능동태로 바뀐 문장이다',
        ],
        correctIndex: 0,
        explanation: '동명사는 활동 자체, to부정사는 목표·의도 쪽 이미지가 자주 나타납니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b21-e2',
        prompt: '다음 설명은 맞을까요?',
        sentence: '동명사는 항상 이미 한 일이고, to부정사는 항상 미래의 일이다.',
        correctIsO: false,
        explanation: '이는 절대 규칙이 아닙니다.',
      ),
      GrammarMcProblem(
        id: 'b21-e3',
        prompt: 'a book은?',
        sentence: 'to read a book',
        options: ['read의 목적어', 'to의 목적어', '현재분사', '조동사'],
        correctIndex: 0,
        explanation: 'to부정사 안에서도 read의 목적어 관계가 유지됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      'to부정사는 to + 동사원형으로 행동 하나를 덩어리로 만들어 다른 말과 연결합니다. 마음이나 생각이 가리키는 행동, 또는 앞 행동의 목적을 나타내는 경우가 많으며, 안쪽에는 원래 동사의 성질이 남아 있습니다.',
    ],
  ),
];

// ─── B-21B to부정사2 ──────────────────────────────────────────────

const b21bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '명사적 용법',
    definition:
        'to V 덩어리 자체가 주어·목적어·보어처럼 명사 자리를 차지합니다. To learn English takes time',
  ),
  GrammarGlossaryEntry(
    term: '형용사적 용법',
    definition: 'to V가 앞 명사를 뒤에서 설명합니다. homework to do → do homework',
  ),
  GrammarGlossaryEntry(
    term: '부사적 용법',
    definition: 'to V가 앞의 행동·상태에 목적·감정의 이유·판단의 근거를 더합니다. I went out to buy milk',
  ),
];

const b21bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '같은 to + 동사원형 덩어리가 문장에서 명사·형용사·부사와 비슷한 역할을 할 수 있음을 이해합니다.',
      '명사적 용법은 to V 덩어리 자체가 주어·목적어·보어 자리를 차지한다는 점을 이해합니다.',
      '형용사적 용법은 앞의 명사를 설명하며, 그 명사와 to V 안의 동사 사이의 관계를 찾는 것이 중요함을 이해합니다.',
      '부사적 용법은 앞의 행동이나 상태에 목적·감정의 이유·판단의 근거 같은 정보를 더한다는 점을 이해합니다.',
      '세 용법 모두 바깥에서 맡는 역할은 다르지만, to V 안쪽에는 동사의 성질이 남아 있음을 확인합니다.',
      '한 줄 정리 : 같은 to V라도 문장에서 어떤 일을 하고 무엇을 설명하는지에 따라 역할이 달라집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      'to부정사의 모양은 언제나 to + 동사원형이지만, 문장 속에서 맡는 역할은 하나가 아닙니다. 학교 문법에서는 이 역할을 명사적 용법, 형용사적 용법, 부사적 용법으로 나눕니다.',
      '명사적 용법: to V 덩어리 자체가 명사 자리. <<To learn English takes time.>>',
      '형용사적 용법: to V가 앞의 명사를 설명. <<I have homework to do.>>',
      '부사적 용법: to V가 행동·상태에 정보를 더함. <<I went out to buy milk.>>',
      '중요한 것은 해석을 ‘~하는 것 / ~할 / ~하려고’로 기계적으로 외우는 것이 아니라, to V가 문장에서 어느 자리에서 무엇과 관계를 맺는지 보는 것입니다.',
      '한 줄 정리 : 용법의 이름보다 먼저, 하는 일과 앞뒤 관계를 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 명사적 용법 · to V 덩어리 자체가 명사 자리',
    paragraphs: [
      'to부정사 덩어리 전체가 주어·목적어·보어처럼 명사가 들어갈 수 있는 자리를 차지하면 학교 문법에서는 명사적 용법이라고 부릅니다.',
      '주어: <<To learn English takes time.>>  →  무엇이 시간이 걸리는가? → To learn English',
      '목적어: <<I want to learn English.>>  →  to learn English가 want 뒤의 목적어 역할입니다.',
      '보어: <<My dream is to travel the world.>>  →  to travel the world가 dream의 내용을 설명합니다.',
      '명사적 용법에서는 to V가 하나의 큰 덩어리로 들어가지만, 그 안의 동사는 여전히 목적어와 수식어를 가질 수 있습니다. <<To read English books carefully takes time.>>',
      '한 줄 정리 : 명사적 용법 = to V 전체가 명사 자리를 차지합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 형용사적 용법 · 앞의 명사를 설명',
    paragraphs: [
      'to부정사가 앞의 명사를 뒤에서 설명하면 형용사적 용법이라고 부릅니다. 단순히 ‘~할 + 명사’라고 번역하기보다, 앞 명사와 to V 안의 동사 사이에 어떤 관계가 있는지 찾는 것이 중요합니다.',
      '<<I have homework to do.>>  →  do → homework 관계가 숨어 있습니다.',
      '<<I need something to drink.>>  →  drink → something. <<She needs a chair to sit on.>>  →  sit on → a chair.',
      '<<He has a friend to talk to.>>  →  talk to → a friend. 전치사가 필요한 동사는 to부정사 안에서도 그 전치사를 유지합니다.',
      'a chair to sit은 자연스럽지 않고, sit on a chair의 관계가 남아 있으므로 a chair to sit on이 됩니다.',
      '한 줄 정리 : 형용사적 용법 = 앞 명사를 설명하고, 그 명사와 to V 안의 동사 관계를 복원합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 부사적 용법 · 행동이나 상태에 정보를 더함',
    paragraphs: [
      'to부정사가 명사 자리를 차지하거나 명사를 설명하는 것이 아니라, 앞의 행동이나 상태에 이유·목적·판단 같은 정보를 더하면 부사적 용법이라고 부릅니다.',
      '목적: <<I went out to buy milk.>>  →  왜 나갔는가? → 우유를 사려고. <<She came to see me.>>',
      '감정의 이유: <<I am happy to see you.>>  →  왜 기쁜가? → 너를 만나서. <<She was surprised to hear the news.>>',
      '판단의 근거: <<She must be brave to speak in front of so many people.>>  →  to speak…가 판단의 근거입니다.',
      '부사적 용법은 한 가지 뜻만 가지지 않습니다. 목적, 감정의 이유, 판단의 근거처럼 앞의 행동이나 상태와 어떤 관계를 만드는지에 따라 자연스러운 해석이 달라집니다.',
      '한 줄 정리 : 부사적 용법 = to V가 앞의 행동·상태에 목적·이유·판단 같은 정보를 더합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 세 용법을 자리로 구분하기',
    paragraphs: [
      '<<To read is useful.>>  →  명사적. 무엇이 유용한가?',
      '<<I have a book to read.>>  →  형용사적. 어떤 book인가?',
      '<<I went home to rest.>> / <<I sat down to read.>>  →  부사적. 왜 그 행동을 했는가?',
      '같은 to read라도 문장에서 하는 일이 바뀌면 역할이 달라집니다. to read 자체가 주어인가, book을 설명하는가, 앉은 목적을 설명하는가입니다.',
      '한 줄 정리 : 명사 자리인가 → 명사를 설명하는가 → 행동·상태에 정보를 더하는가 순서로 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 바깥 역할은 달라도 안쪽의 동사 성질은 같습니다',
    paragraphs: [
      '명사적·형용사적·부사적이라는 이름은 to V 덩어리가 바깥 문장에서 하는 역할을 말합니다. 하지만 to V 안쪽의 동사는 어느 용법에서도 동사의 성질을 유지합니다.',
      '명사적: <<To solve this problem quickly is difficult.>>  →  solve → this problem / quickly → solve',
      '형용사적: <<I have a problem to solve quickly.>>  →  solve → a problem / quickly → solve',
      '부사적: <<I stayed late to solve this problem.>>  →  solve → this problem',
      '따라서 to부정사를 볼 때는 바깥에서 어떤 역할을 하는지와, 안쪽에서 동사가 어떤 관계를 만드는지를 따로 확인하는 습관이 중요합니다.',
      '한 줄 정리 : 바깥에서는 명사·형용사·부사 역할, 안쪽에서는 여전히 동사 관계.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① to + 동사원형 덩어리를 하나로 묶습니다.',
      '② to V 전체가 주어·목적어·보어 같은 명사 자리에 있는지 봅니다.',
      '③ 아니라면 앞의 명사를 설명하는지 봅니다.',
      '④ 둘 다 아니라면 앞의 행동·상태에 목적·이유·판단 등의 정보를 더하는지 봅니다.',
      '⑤ to V 안쪽에서 동사가 목적어·전치사·부사를 어떻게 데리고 있는지 확인한 뒤, 문장 전체를 자연스러운 한국어로 읽습니다.',
      '한 줄 정리 : 큰 역할 → 설명 대상 → 추가 정보 → 안쪽 동사 관계의 순서로 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 명사적 용법',
    paragraphs: ['to V 전체가 어느 자리인지 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21b-a1',
        prompt: 'To learn English의 역할은?',
        sentence: 'To learn English takes time.',
        options: ['주어', 'English를 꾸미는 형용사', '목적의 부사', '전치사구'],
        correctIndex: 0,
        explanation: 'to V 전체가 문장의 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'b21b-a2',
        prompt: 'to travel the world는?',
        sentence: 'My dream is to travel the world.',
        options: ['dream의 내용을 설명하는 보어', '목적의 부사', 'world를 꾸미는 현재분사', '전치사구'],
        correctIndex: 0,
        explanation: 'dream이 무엇인지 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b21b-a3',
        prompt: 'to learn English는 학교 문법에서?',
        sentence: 'I want to learn English.',
        options: ['명사적 용법', '형용사적 용법', '부사적 용법', '과거분사'],
        correctIndex: 0,
        explanation: 'want의 내용이 되는 목적어 역할로 분류합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 형용사적 용법',
    paragraphs: ['앞 명사와 안쪽 동사 관계를 복원합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21b-b1',
        prompt: 'to do는?',
        sentence: 'I have homework to do.',
        options: ['homework를 설명', 'have를 꾸미는 목적', '문장의 주어', '과거시제'],
        correctIndex: 0,
        explanation: '어떤 homework인지 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b21b-b2',
        prompt: 'something to drink의 숨은 관계로 알맞은 것은?',
        sentence: 'I need something to drink.',
        options: [
          'drink something',
          'something drinks',
          'drink to something',
          'something is drinking',
        ],
        correctIndex: 0,
        explanation: 'drink의 대상이 something입니다.',
      ),
      GrammarMcProblem(
        id: 'b21b-b3',
        prompt: 'a chair to sit on에서 on이 필요한 이유는?',
        sentence: 'She needs a chair to sit on.',
        options: [
          '원래 sit on a chair라는 관계가 있기 때문',
          'to 다음에는 항상 전치사가 필요하기 때문',
          'chair가 동사이기 때문',
          '수동태이기 때문',
        ],
        correctIndex: 0,
        explanation: '원래 동사의 전치사 관계가 남습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 부사적 용법',
    paragraphs: ['앞 행동·상태에 무엇을 더하는지 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21b-c1',
        prompt: 'to buy milk는?',
        sentence: 'I went out to buy milk.',
        options: ['나간 목적', 'milk를 설명하는 형용사', '문장의 주어', '과거형'],
        correctIndex: 0,
        explanation: '왜 나갔는가에 답합니다.',
      ),
      GrammarMcProblem(
        id: 'b21b-c2',
        prompt: 'to see you는?',
        sentence: 'I am happy to see you.',
        options: ['기쁜 이유', 'you를 꾸미는 형용사', '주어', '진행형'],
        correctIndex: 0,
        explanation: '왜 기쁜가에 답합니다.',
      ),
      GrammarMcProblem(
        id: 'b21b-c3',
        prompt: '부사적 용법에 대한 설명으로 알맞은 것은?',
        sentence: 'I went out to buy milk.',
        options: [
          'to V가 행동·상태에 추가 정보를 더함',
          'to V는 언제나 바로 앞의 명사만 꾸민다',
          'to V는 문장에서 언제나 주어 자리만 맡는다',
          'to V는 그 자체로 미래 시제를 표시한다',
        ],
        correctIndex: 0,
        explanation: '목적·감정의 이유·판단 등 여러 관계를 더할 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · 세 용법 비교',
    paragraphs: ['같은 to read라도, 문장에서 하는 일이 다릅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21b-d1',
        prompt: 'to read는?',
        sentence: 'To read is useful.',
        options: ['명사적', '형용사적', '부사적', '전치사'],
        correctIndex: 0,
        explanation: 'to read 자체가 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'b21b-d2',
        prompt: 'to read는?',
        sentence: 'I have a book to read.',
        options: ['명사적', '형용사적', '부사적', '조동사'],
        correctIndex: 1,
        explanation: 'book을 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b21b-d3',
        prompt: 'to read는?',
        sentence: 'I sat down to read.',
        options: ['명사적', '형용사적', '부사적', '과거분사'],
        correctIndex: 2,
        explanation: '앉은 목적을 설명합니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b21b-d4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '용법이 달라지면 to V 안쪽의 동사 성질도 사라진다.',
        correctIsO: false,
        explanation: '어느 용법이든 안쪽 동사는 목적어·부사·전치사 관계를 유지할 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '같은 to V라도 문장에서 명사처럼 쓰이면 명사적 용법, 앞 명사를 설명하면 형용사적 용법, 행동·상태에 목적·이유·판단 같은 정보를 더하면 부사적 용법입니다. 바깥에서 하는 일이 달라도 안쪽의 동사 성질은 그대로 남아 있습니다.',
    ],
  ),
];

// ─── B-21C to부정사3 ──────────────────────────────────────────────

const b21cGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '동사별 결합',
    definition: 'enjoy/finish 등은 동명사, want/hope/decide 등은 to부정사를 자주 취하는 습관입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'stop doing / stop to do',
    definition:
        'doing은 그 행동 자체를 중단, to do는 멈춘 목적입니다. He stopped smoking / He stopped to smoke',
  ),
  GrammarGlossaryEntry(
    term: '의문사 + to V',
    definition: '무엇을/어디서/어떻게 할지라는 내용을 하나의 덩어리로 묶음입니다. what to do / how to use it',
  ),
];

const b21cTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '현재분사·동명사·to부정사는 모두 동사에서 출발하지만, 문장에서 맡는 자리와 바라보는 의미가 다름을 이해합니다.',
      '어떤 동사는 뒤에 동명사를, 어떤 동사는 to부정사를 자연스럽게 이어 쓰는 결합 습관이 있음을 이해합니다.',
      'stop / remember / forget / try처럼 동명사와 to부정사가 모두 가능하지만 의미가 달라지는 대표 표현을 관계로 구분합니다.',
      'what to do, how to use it처럼 의문사 + to부정사가 ‘무엇을 할지 / 어떻게 할지’라는 내용을 만든다는 점을 이해합니다.',
      '형태를 단순 암기하기보다 앞 동사의 의미, 뒤 행동과의 시간·의도 관계, 문장에서 하는 일을 함께 판단합니다.',
      '한 줄 정리 : 형태가 비슷해도 하는 일과 의미 관계가 다르면 문법 역할도 달라집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '동사의 행동은 여러 방식으로 문장에 들어갈 수 있습니다. -ing가 명사를 설명하면 현재분사, -ing 덩어리 자체가 명사 자리에 들어가면 동명사, to + 동사원형이 다른 말에 행동을 연결하면 to부정사입니다.',
      '현재분사: <<a student studying English>>  →  영어를 공부하고 있는 학생. 명사를 설명.',
      '동명사: <<Studying English is useful.>>  →  영어를 공부하는 것은 유용하다. 행동을 하나의 활동·사실처럼 다룸.',
      'to부정사: <<I want to study English.>>  →  나는 영어를 공부하고 싶다. 마음·목표·의도가 향하는 행동을 연결.',
      '특히 동명사와 to부정사는 모두 명사 자리에 들어갈 수 있어 겉으로 비슷해 보입니다. 그러나 앞동사와 결합하는 방식과, 행동을 바라보는 의미가 다를 수 있습니다.',
      '한 줄 정리 : 현재분사·동명사·to부정사는 모양보다 자리와 의미 관계로 구분합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 현재분사 · 동명사 · to부정사를 한 번에 가르기',
    paragraphs: [
      '<<I saw a boy running in the park.>>  →  나는 공원에서 달리고 있는 소년을 보았다. running이 boy를 설명하므로 현재분사입니다.',
      '<<Running in the park is fun.>>  →  공원에서 달리는 것은 재미있다. Running in the park 전체가 주어이므로 동명사입니다.',
      '<<I want to run in the park.>>  →  나는 공원에서 달리고 싶다. to run in the park가 want가 가리키는 행동입니다.',
      '세 표현 모두 run이라는 동사에서 출발하지만, 하나는 명사를 설명하고, 하나는 활동 자체를 명사 자리에서 다루며, 하나는 마음이 향하는 행동을 연결합니다.',
      '한 줄 정리 : 명사 설명인가 → 행동 자체를 명사처럼 다루는가 → to V로 다른 말에 행동을 연결하는가를 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 동사마다 뒤에 자연스럽게 이어지는 형태가 다릅니다',
    paragraphs: [
      '영어 동사는 뒤에 오는 행동을 모두 같은 형태로 받지 않습니다. 어떤 동사는 동명사를, 어떤 동사는 to부정사를 자연스럽게 이어 쓰는 경향이 있습니다.',
      '동명사를 자주 취하는 동사: enjoy, finish, avoid, mind, practice. <<I enjoy reading.>> <<She finished doing her homework.>>',
      'to부정사를 자주 취하는 동사: want, hope, plan, decide, promise, refuse. <<I want to leave.>> <<She decided to study harder.>>',
      '동명사와 to부정사의 대표 이미지는 도움을 주지만, 그것만으로 모든 동사의 결합을 예측할 수는 없습니다.',
      '한 줄 정리 : 의미를 이해하되, 동사별 결합 습관도 함께 익힙니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 둘 다 가능하지만 의미가 달라지는 대표 표현',
    paragraphs: [
      '일부 동사는 뒤에 동명사와 to부정사를 모두 쓸 수 있습니다. 이때는 형태 선택이 단순 문법 문제가 아니라, 앞 행동과 뒤 행동의 관계를 바꿉니다.',
      'stop: <<He stopped smoking.>> 담배 피우는 것을 그만두었다. / <<He stopped to smoke.>> 담배를 피우려고 멈췄다.',
      'remember: <<I remember meeting her.>> 이미 있었던 만남. / <<Remember to call her.>> 해야 할 행동을 잊지 마라.',
      'forget: <<I will never forget meeting you.>> 경험의 기억. / <<I forgot to lock the door.>> 해야 할 행동을 실행하지 않음.',
      'try: <<Try restarting the computer.>> 방법으로 시험. / <<I tried to restart the computer.>> 해내려고 노력.',
      '한 줄 정리 : 같은 동사라도 doing과 to do가 앞뒤 행동의 관계를 바꿀 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 의미 차이는 시간만으로 설명하지 않습니다',
    paragraphs: [
      '동명사는 활동·경험·사실을 하나의 대상으로 다루는 경우가 많고, to부정사는 목표·의도·해야 할 행동을 바라보는 경우가 많습니다. 하지만 이를 “동명사 = 과거, to부정사 = 미래”라고 단순화하면 정확하지 않습니다.',
      '<<I like reading before bed.>>  →  현재의 습관도 동명사로 표현할 수 있습니다.',
      '<<I like to read before bed.>>  →  일반적인 선택·습관을 to부정사로 표현할 수도 있습니다.',
      '두 형태가 모두 가능한 동사도 있고, 차이가 아주 작거나 문맥에 따라 달라지는 경우도 있습니다.',
      '한 줄 정리 : 동명사와 to부정사의 차이는 ‘과거/미래’가 아니라, 앞동사와 뒤 행동의 의미 관계로 판단합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 의문사 + to부정사 · 어떤 행동을 할지',
    paragraphs: [
      '의문사와 to부정사가 함께 쓰이면 “무엇을 할지, 어디로 갈지, 어떻게 할지”처럼 아직 정해지지 않은 행동의 내용을 간단히 나타낼 수 있습니다.',
      '<<I don\'t know what to do.>>  →  나는 무엇을 해야 할지 모르겠다.',
      '<<Tell me how to use this app.>>  →  이 앱을 어떻게 사용하는지 알려 줘. how가 방법을 나타냅니다.',
      '<<She decided where to go.>>  →  어디로 갈지. <<We need to decide when to leave.>>  →  언제 떠날지.',
      '의문사 + to V 전체는 문장에서 하나의 내용 덩어리로 움직입니다. 단순히 의문문을 만드는 것이 아니라 “무엇을/어디서/어떻게 할지”라는 내용을 나타냅니다.',
      '한 줄 정리 : 의문사 + to V = 필요한 정보 + 할 행동을 하나의 내용으로 묶습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① -ing인가 to V인가를 보고 형태를 확인합니다.',
      '② -ing라면 명사를 설명하는 현재분사인지, 명사 자리에 들어간 동명사인지 봅니다.',
      '③ 앞동사가 뒤의 행동을 어떤 형태로 이어 쓰는지 확인합니다.',
      '④ doing과 to do가 모두 가능하다면, 두 행동 사이의 의미 관계가 달라지는지 봅니다.',
      '⑤ 의문사 + to V라면 무엇을/어디서/어떻게 할지라는 하나의 내용 덩어리로 읽고, 전체 문맥에서 가장 자연스러운 의미를 선택합니다.',
      '한 줄 정리 : 형태 → 하는 일 → 앞 동사의 결합 → 두 행동의 의미 관계 → 전체 문맥의 순서로 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 세 형태 구분',
    paragraphs: ['모양보다 자리를 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21c-a1',
        prompt: 'studying의 역할은?',
        sentence: 'a student studying English',
        options: [
          'student를 설명하는 현재분사',
          '이 덩어리 전체의 주어로 쓰인 동명사',
          'to가 생략된 to부정사 형태이다',
          '이미 끝난 공부를 나타내는 과거형',
        ],
        correctIndex: 0,
        explanation: 'studying English가 student를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b21c-a2',
        prompt: 'Studying English는?',
        sentence: 'Studying English is useful.',
        options: ['주어 역할의 동명사', '현재분사 수식', 'to부정사', '전치사구'],
        correctIndex: 0,
        explanation: '전체가 문장의 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'b21c-a3',
        prompt: 'to study English는?',
        sentence: 'I want to study English.',
        options: ['want가 가리키는 행동', 'student를 꾸미는 분사', '과거형', '수동태'],
        correctIndex: 0,
        explanation: '마음이 향하는 행동입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 동사별 결합',
    paragraphs: ['앞동사가 어떤 형태를 이어 쓰는지 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21c-b1',
        prompt: '자연스러운 문장은?',
        sentence: 'enjoy + 뒤 행동',
        options: [
          'I enjoy to read.',
          'I enjoy reading.',
          'I enjoy read.',
          'I enjoy to reading.',
        ],
        correctIndex: 1,
        explanation: 'enjoy는 동명사를 목적어로 자주 취합니다.',
      ),
      GrammarMcProblem(
        id: 'b21c-b2',
        prompt: '자연스러운 문장은?',
        sentence: 'decide + 뒤 행동',
        options: [
          'She decided studying harder.',
          'She decided to study harder.',
          'She decided study harder.',
          'She decided to studying harder.',
        ],
        correctIndex: 1,
        explanation: 'decide는 to부정사를 자주 취합니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b21c-b3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '모든 동사의 뒤 행동 형태를 하나의 의미 규칙만으로 완전히 예측할 수 있다.',
        correctIsO: false,
        explanation: '동사별 결합 습관도 함께 익혀야 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 의미가 달라지는 경우',
    paragraphs: ['doing과 to do가 만드는 관계를 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21c-c1',
        prompt: 'He stopped smoking.의 뜻으로 알맞은 것은?',
        sentence: 'He stopped smoking.',
        options: [
          '담배를 피우려고 멈췄다',
          '담배 피우는 것을 그만두었다',
          '담배를 피우려고 노력했다',
          '담배 피운 일을 기억했다',
        ],
        correctIndex: 1,
        explanation: 'smoking이라는 행동 자체를 중단했습니다.',
      ),
      GrammarMcProblem(
        id: 'b21c-c2',
        prompt: 'He stopped to smoke.의 뜻으로 알맞은 것은?',
        sentence: 'He stopped to smoke.',
        options: [
          '담배 피우는 것을 그만두었다',
          '담배를 피우려고 멈췄다',
          '담배 피운 것을 잊었다',
          '담배를 피워 보았다',
        ],
        correctIndex: 1,
        explanation: '멈춘 목적이 to smoke입니다.',
      ),
      GrammarMcProblem(
        id: 'b21c-c3',
        prompt: 'I forgot to lock the door.의 의미는?',
        sentence: 'I forgot to lock the door.',
        options: [
          '문을 잠갔던 기억을 잊었다',
          '문을 잠그는 것을 깜빡했다',
          '문을 잠가 보았다',
          '문을 잠그는 것을 그만두었다',
        ],
        correctIndex: 1,
        explanation: '해야 할 행동을 기억하지 못했습니다.',
      ),
      GrammarMcProblem(
        id: 'b21c-c4',
        prompt: 'Try restarting the computer.의 의미에 가까운 것은?',
        sentence: 'Try restarting the computer.',
        options: [
          '다시 시작하려고 애써라',
          '해결 방법으로 다시 시작해 봐라',
          '다시 시작한 일을 기억해라',
          '다시 시작하는 것을 멈춰라',
        ],
        correctIndex: 1,
        explanation: 'try doing은 방법을 시험하는 이미지입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · 의문사 + to V',
    paragraphs: ['필요한 정보와 할 행동을 하나의 내용으로 묶습니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21c-d1',
        prompt: 'what to do는?',
        sentence: 'I don\'t know what to do.',
        options: [
          '무엇을 해야 할지라는 내용',
          '앞의 명사를 꾸미는 현재분사 수식이다',
          '이미 끝난 과거의 시제를 나타낸다',
          'do가 당하는 수동태 구조이다',
        ],
        correctIndex: 0,
        explanation: '의문사 + to V가 하나의 내용 덩어리를 만듭니다.',
      ),
      GrammarMcProblem(
        id: 'b21c-d2',
        prompt: 'how는?',
        sentence: 'Tell me how to use this app.',
        options: ['방법', '시간', '장소', '사람'],
        correctIndex: 0,
        explanation: 'how가 어떻게 사용할지를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b21c-d3',
        prompt: 'where to go는?',
        sentence: 'She decided where to go.',
        options: ['어디로 갈지', '언제 갈지', '왜 갔는지', '이미 갔던 장소'],
        correctIndex: 0,
        explanation: 'where가 장소 정보를 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '동명사와 to부정사는 모두 행동을 문장에 넣는 방법이지만, 앞동사와 결합하는 방식과 행동을 바라보는 의미가 다를 수 있습니다. 둘 다 가능한 경우에는 doing과 to do가 만드는 관계 차이를 읽습니다.',
    ],
  ),
];

// ─── B-21D to부정사4 ──────────────────────────────────────────────

const b21dGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '가주어 it',
    definition:
        '주어 자리를 먼저 채우고, 실제 내용인 to V를 뒤에 두는 it입니다. It is difficult to solve this problem',
  ),
  GrammarGlossaryEntry(
    term: 'for + 사람 + to V',
    definition:
        '그 사람이 to V의 행동 주체입니다. It is difficult for me to solve this problem',
  ),
  GrammarGlossaryEntry(
    term: 'of + 사람 + to V',
    definition: '형용사가 그 사람의 태도·성질을 평가합니다. It was kind of you to help me',
  ),
  GrammarGlossaryEntry(
    term: '가목적어 it',
    definition:
        '목적어 자리를 먼저 채우고 실제 to V를 뒤에 둡니다. I find it difficult to understand this book',
  ),
];

const b21dTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '긴 to부정사 주어를 문장 뒤에 두고 앞자리에 it을 놓는 It … to V 구조를 이해합니다.',
      '가주어 it과 뒤의 to부정사가 각각 어떤 역할을 하는지 자리와 의미로 설명합니다.',
      'for + 사람 + to V가 to부정사의 행동 주체를 나타내는 구조임을 이해합니다.',
      'of + 사람 + to V에서는 형용사가 그 사람의 태도·성질을 평가한다는 점을 for와 구분합니다.',
      'find / think / make 등의 구조에서 가목적어 it을 사용해 긴 to부정사 내용을 뒤에 둘 수 있음을 이해합니다.',
      '한 줄 정리 : 긴 to V 내용을 뒤에 두고 it을 앞자리에 놓으면 문장의 중심 구조가 먼저 보입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      'to부정사 덩어리가 주어나 목적어가 되면 매우 길어질 수 있습니다. 영어는 이런 긴 내용을 문장 뒤에 두고, 앞의 필요한 자리를 it으로 먼저 채우는 구조를 자주 사용합니다.',
      '<<To learn a new language takes time.>>  →  긴 to부정사 주어가 문장 앞에 있습니다.',
      '<<It takes time to learn a new language.>>  →  it이 주어 자리를 먼저 채우고 실제 내용인 to learn a new language가 뒤에 옵니다.',
      '두 문장은 기본 의미가 비슷하지만, 두 번째 문장은 짧은 it으로 문장의 뼈대를 먼저 보여 준 뒤 긴 내용을 뒤에서 제시합니다.',
      '한 줄 정리 : it은 자리를 먼저 채우고, 뒤의 to V가 실제 행동 내용을 보여 줄 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. It … to V · 긴 주어를 뒤로 보내기',
    paragraphs: [
      'to V 전체가 주어 역할을 할 수 있지만, 길어지면 문장 앞부분이 무거워질 수 있습니다. 그래서 영어는 it을 주어 자리에 두고 to V를 뒤에 놓는 표현을 매우 자주 사용합니다.',
      '<<To solve this problem is difficult.>>  →  to solve this problem 전체가 주어입니다.',
      '<<It is difficult to solve this problem.>>  →  it이 앞의 주어 자리를 채우고, to solve this problem이 실제 판단 내용을 보여 줍니다.',
      '학교 문법에서는 앞의 it을 가주어, 뒤의 to부정사를 진주어라고 부릅니다. 용어보다 중요한 것은 it 자체가 구체적인 사물을 가리키는 것이 아니라 문장 구조를 먼저 세우는 역할을 한다는 점입니다.',
      '한 줄 정리 : 가주어 it = 주어 자리를 먼저 채움 / 진주어 to V = 실제 행동 내용.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. for + 사람 + to V · 누가 그 행동을 하는가',
    paragraphs: [
      'to부정사만으로는 그 행동을 누가 하는지 문맥상 분명하지 않을 때가 있습니다. 이때 for + 사람을 넣어 to V의 행동 주체를 나타낼 수 있습니다.',
      '<<It is difficult to solve this problem.>>  →  누가 푸는지는 문맥에 맡겨져 있습니다.',
      '<<It is difficult for me to solve this problem.>>  →  for me가 solve의 행동 주체를 나타냅니다.',
      '<<It is important for students to get enough sleep.>>  →  students가 get enough sleep의 행동 주체입니다.',
      'for + 사람은 “그 사람에게 어렵다”라고만 해석하는 것이 아니라, 뒤의 to V를 실제로 하는 사람이 누구인지 보여 주는 역할이 핵심입니다.',
      '한 줄 정리 : for + 사람 + to V = 그 사람이 V하는 것.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. for와 of의 차이 · 무엇을 평가하는가',
    paragraphs: [
      'for와 of가 모두 사람 앞에 올 수 있지만 의미 관계는 다릅니다. 판단할 때는 형용사가 행동·상황을 평가하는지, 그 행동을 한 사람의 성질·태도를 평가하는지 봅니다.',
      'for · 행동이나 상황을 평가: <<It is hard for me to wake up early.>>  →  hard는 일찍 일어나는 행동의 어려움을 말합니다.',
      'of · 사람의 태도나 성질을 평가: <<It was kind of you to help me.>>  →  kind라는 평가는 help라는 행동을 한 you에게 돌아갑니다.',
      '<<It was rude of him to interrupt her.>>  →  rude가 him의 태도를 평가합니다. kind, nice, polite, rude, careless, foolish처럼 사람의 태도·성질을 평가하는 형용사와 자주 어울립니다.',
      '한 줄 정리 : for = 행동·상황 평가 / of = 그 행동에서 드러난 사람의 성질·태도 평가.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 가목적어 it · 긴 목적어를 뒤에 두기',
    paragraphs: [
      '긴 to V가 목적어 역할을 할 때도 비슷한 원리가 나타납니다. 목적어 자리에 it을 먼저 두고, 실제 내용인 to V를 뒤에 놓을 수 있습니다.',
      '<<I find it difficult to understand this book.>>  →  뼈대는 find + 목적어 + 목적격보어. I find it difficult를 먼저 세우고, 뒤의 to V가 무엇이 어려운지 설명합니다.',
      '<<She thinks it important to keep promises.>>  →  it이 목적어 자리, important가 목적격보어, to keep promises가 실제 내용입니다.',
      '<<The new app makes it easy to review vocabulary.>>  →  it이 목적어 자리를 채우고 to review vocabulary가 실제 행동 내용입니다.',
      '학교 문법에서는 이런 it을 가목적어라고 부릅니다. 핵심은 it이 특별한 사물을 뜻하는 것이 아니라, 긴 목적어 내용을 뒤에 놓기 위해 앞의 목적어 자리를 먼저 채운다는 점입니다.',
      '한 줄 정리 : 가목적어 it = 목적어 자리를 먼저 채우고, 실제 to V 내용을 뒤에 둡니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 가주어와 가목적어를 구분하기',
    paragraphs: [
      '<<It is important to study.>>  →  it은 주어 자리, 뒤 to V는 실제 주어 내용.',
      '<<It is hard for me to study at night.>>  →  it은 주어 자리, for me가 행동 주체인 실제 주어 내용.',
      '<<I find it hard to study at night.>>  →  it은 목적어 자리, 실제 목적어 내용.',
      '가주어인지 가목적어인지는 it의 모양으로 구분하지 않습니다. it이 문장의 주어 자리에 있는지, 동사 뒤 목적어 자리에 있는지를 먼저 확인합니다.',
      '한 줄 정리 : it의 이름은 모양이 아니라 자리로 결정합니다: 주어 자리면 가주어, 목적어 자리면 가목적어.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① it이 주어 자리인가, 동사 뒤 목적어 자리인가를 확인합니다.',
      '② 뒤의 to V가 실제로 어떤 행동 내용을 나타내는지 찾습니다.',
      '③ for + 사람이 있다면 그 사람이 to V의 행동 주체인지 확인합니다.',
      '④ of + 사람이 있다면 형용사가 그 사람의 태도·성질을 평가하는지 봅니다.',
      '⑤ 가목적어 구조라면 목적격보어와 실제 to V 내용을 함께 묶어 읽고, 전체 문장을 자연스러운 한국어 한 줄로 정리합니다.',
      '한 줄 정리 : 자리 → 행동 주체 → 평가 대상 → 실제 to V 내용의 순서로 판단합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 가주어 it',
    paragraphs: ['it이 주어 자리를 먼저 채우는지 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21d-a1',
        prompt: 'it의 역할은?',
        sentence: 'It is difficult to solve this problem.',
        options: ['가주어', '일반 대명사로 특정 물건을 가리킴', '목적어', '접속사'],
        correctIndex: 0,
        explanation: '뒤의 to solve this problem이 실제 판단 내용입니다.',
      ),
      GrammarMcProblem(
        id: 'b21d-a2',
        prompt: '두 문장의 관계로 알맞은 것은?',
        sentence:
            'To solve this problem is difficult. / It is difficult to solve this problem.',
        options: [
          '기본 의미가 비슷하고 긴 주어를 뒤로 보낸 표현',
          '앞은 능동태이고 뒤는 같은 내용의 수동태 관계이다',
          '앞은 현재 시제이고 뒤는 과거 시제로 바꾼 관계',
          '두 문장은 서로 뜻이 완전히 다른 별개의 표현이다',
        ],
        correctIndex: 0,
        explanation: 'it이 주어 자리를 먼저 채웁니다.',
      ),
      GrammarMcProblem(
        id: 'b21d-a3',
        prompt: '가주어 it을 판단할 때 가장 먼저 볼 것은?',
        sentence: 'It is difficult to solve this problem.',
        options: [
          'it의 철자가 맞는지부터 확인한다',
          'it이 주어 자리에 있는가',
          'to의 발음이 약한지 센지만 듣는다',
          '뒤 형용사가 긴지 짧은지만 본다',
        ],
        correctIndex: 1,
        explanation: '문법 역할은 자리로 판단합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · for와 of',
    paragraphs: ['무엇을 평가하는지, 누가 행동하는지를 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21d-b1',
        prompt: 'for me는?',
        sentence: 'It is difficult for me to solve it.',
        options: ['solve의 행동 주체', 'difficult를 꾸미는 부사만', '목적어', '과거분사'],
        correctIndex: 0,
        explanation: 'me가 solve하는 사람입니다.',
      ),
      GrammarMcProblem(
        id: 'b21d-b2',
        prompt: 'kind가 평가하는 쪽은?',
        sentence: 'It was kind of you to help me.',
        options: ['you의 태도·성질', 'help의 난이도', 'me의 성격', '과거시제'],
        correctIndex: 0,
        explanation: '도와준 행동에서 you의 친절함을 평가합니다.',
      ),
      GrammarMcProblem(
        id: 'b21d-b3',
        prompt: 'for와 of의 대표 차이로 알맞은 것은?',
        sentence: 'It is difficult for me / It was kind of you',
        options: [
          'for는 행동·상황 평가, of는 사람의 성질·태도 평가',
          'for와 of는 누구를 평가하든 나타내는 뜻이 언제나 같다',
          'of 뒤에는 사람을 행동의 주체로 절대 놓을 수 없다',
          'for는 뒤 절의 시제를 미래로만 표시하는 문법 표지다',
        ],
        correctIndex: 0,
        explanation: '평가 대상이 다릅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 가목적어 it',
    paragraphs: ['it이 목적어 자리에 있는지 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21d-c1',
        prompt: 'it은?',
        sentence: 'I find it difficult to understand this book.',
        options: ['가목적어', '가주어', '전치사', '현재분사'],
        correctIndex: 0,
        explanation: 'find 뒤 목적어 자리를 먼저 채웁니다.',
      ),
      GrammarMcProblem(
        id: 'b21d-c2',
        prompt: 'difficult의 역할은?',
        sentence: 'I find it difficult to understand this book.',
        options: ['목적격보어', '주어', '전치사', '과거형'],
        correctIndex: 0,
        explanation: 'find + O + C 구조에서 it을 설명합니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b21d-c3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '가주어와 가목적어는 it의 모양으로 구분한다.',
        correctIsO: false,
        explanation: 'it이 어느 자리에 있는지를 봐야 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · 전체 구조',
    paragraphs: ['자리 → 행동 주체 → 평가 대상 → 실제 to V를 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21d-d1',
        prompt: 'to sleep enough의 행동 주체는?',
        sentence: 'It is important for students to sleep enough.',
        options: ['students', 'it', 'important', 'enough'],
        correctIndex: 0,
        explanation: 'for students가 to V의 행동 주체입니다.',
      ),
      GrammarMcProblem(
        id: 'b21d-d2',
        prompt: 'careless가 평가하는 것은?',
        sentence: 'It was careless of him to lose the key.',
        options: ['him의 태도·성질', 'key의 상태', 'lose의 시제', 'it이라는 물건'],
        correctIndex: 0,
        explanation: '열쇠를 잃은 행동에서 그의 부주의함을 평가합니다.',
      ),
      GrammarMcProblem(
        id: 'b21d-d3',
        prompt: 'it은?',
        sentence: 'I find it hard for beginners to understand this rule.',
        options: [
          'find의 목적어 자리를 채우는 가목적어',
          '이 문장 전체에서 주어 자리를 맡는 말이다',
          'hard 앞의 전치사가 요구하는 목적어이다',
          '문장 속의 실제 사람을 직접 가리키는 대명사',
        ],
        correctIndex: 0,
        explanation: '실제 내용은 뒤의 to understand this rule입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      'It … to V 구조는 긴 행동 내용을 뒤에 두고, it으로 필요한 위치를 먼저 채우는 방법입니다. for는 to V의 행동 주체를 나타낼 수 있고, of는 그 행동에서 드러난 사람의 태도·성질을 평가할 때 쓰입니다. it의 역할은 모양이 아니라, 주어로 쓰였는지 목적어로 쓰였는지를 보고 판단합니다.',
    ],
  ),
];

// ─── B-21E to부정사5 ──────────────────────────────────────────────

const b21eGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: 'too … to V',
    definition: '정도가 지나쳐 V의 실현을 어렵게 만듭니다. too tired to walk',
  ),
  GrammarGlossaryEntry(
    term: 'enough to V',
    definition: '필요한 정도에 도달해 행동이 가능해짐입니다. old enough to drive',
  ),
  GrammarGlossaryEntry(
    term: 'in order to / so as to',
    definition: '목적의 to부정사를 더 분명하게 나타냅니다. in order to catch the bus',
  ),
  GrammarGlossaryEntry(
    term: 'be about to V',
    definition: 'V가 바로 일어나기 직전의 상태입니다. The train is about to leave',
  ),
];

const b21eTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      'to부정사가 형용사·부사·상태 표현과 자주 결합해 익숙한 의미 구조를 만든다는 점을 이해합니다.',
      'too … to V와 enough to V가 정도와 가능·불가능을 어떻게 연결하는지 이해합니다.',
      'in order to V와 so as to V가 목적을 더 분명하게 나타내는 표현임을 이해합니다.',
      'be ready to / be willing to / be likely to / be sure to에서 앞의 상태·판단과 to V의 관계를 이해합니다.',
      'be about to V가 어떤 행동이 막 일어나려는 가까운 시점을 나타냄을 이해합니다.',
      '한 줄 정리 : 숙어적 표현도 결국 앞의 형용사·부사·상태 표현과 to V가 자주 결합해 굳어진 관계입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      'to부정사는 특정 형용사·부사·상태 표현과 자주 함께 쓰입니다. 학교 문법에서는 이런 구조를 숙어적 표현으로 묶어 배우기도 합니다. 하지만 뜻을 통째로 암기하기보다 앞부분이 어떤 의미를 만들고, to V가 어떤 행동을 연결하는지 보면 훨씬 이해하기 쉽습니다.',
      '<<He is too tired to walk.>>  →  그는 너무 피곤해서 걸을 수 없다. too tired라는 지나친 정도가 walk를 어렵게 만듭니다.',
      '<<She is old enough to drive.>>  →  그녀는 운전할 수 있을 만큼 충분히 나이가 들었다.',
      '<<She is ready to leave.>>  →  그녀는 떠날 준비가 되어 있다. ready라는 상태가 to leave라는 행동과 연결됩니다.',
      '한 줄 정리 : 숙어적 표현 = 앞의 의미 + to V의 행동 관계.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. too … to V · 너무 ~해서 V할 수 없다',
    paragraphs: [
      'too는 필요한 정도를 넘어서거나 지나친 상태를 나타냅니다. 뒤의 to V는 그 결과 하기 어려워지거나 불가능해지는 행동을 보여 줍니다.',
      '<<He is too tired to walk.>>  →  피곤한 정도가 너무 커서 걷기 어렵습니다.',
      '<<The box is too heavy to carry.>>  →  무게가 지나쳐 carry가 어렵습니다.',
      '<<The water is too hot to drink.>>  →  뜨거운 정도가 drink를 어렵게 만듭니다.',
      'too 자체가 ‘할 수 없다’라는 뜻은 아닙니다. ‘정도가 지나치다’는 의미가 to V와 연결되면서 자연스럽게 불가능·곤란의 의미가 만들어집니다.',
      '한 줄 정리 : too … to V = 정도가 지나쳐 V의 실현을 어렵게 만드는 관계.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 형용사/부사 + enough to V',
    paragraphs: [
      'enough는 어떤 행동이 가능해지는 데 필요한 정도에 도달했음을 나타냅니다. 그래서 too … to V와 반대 방향의 이미지를 만들 수 있습니다.',
      '<<She is old enough to drive.>>  →  나이의 정도가 운전 가능한 기준에 도달했습니다.',
      '<<He is strong enough to lift the box.>>  →  힘의 정도가 lift를 가능하게 합니다.',
      '<<She spoke slowly enough to be understood.>>  →  말하는 속도가 이해될 수 있는 정도에 맞았습니다.',
      'too tired to walk는 정도가 지나쳐 행동이 어렵고, strong enough to lift it은 필요한 정도에 도달해 행동이 가능합니다.',
      '한 줄 정리 : too는 기준을 지나쳐 행동이 어려워지고, enough는 필요한 기준에 도달해 행동이 가능해집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. in order to V / so as to V · 목적을 더 분명하게',
    paragraphs: [
      '기본 to부정사만으로도 목적을 나타낼 수 있지만, in order to V와 so as to V는 ‘~하기 위해’라는 목적을 더 분명하게 표현합니다.',
      '<<I left early to catch the bus.>>  →  기본 목적의 to부정사입니다.',
      '<<I left early in order to catch the bus.>>  →  목적 관계를 더 분명하게 드러냅니다.',
      '<<She spoke quietly so as not to wake the baby.>>  →  so as not to V는 부정 목적입니다.',
      '부정 목적은 in order not to V, so as not to V처럼 not을 to V 앞에 두는 형태가 일반적입니다.',
      '한 줄 정리 : in order to / so as to는 목적의 to부정사를 더 분명하게 나타냅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. be + 형용사 + to V · 상태·의지·가능성과 연결',
    paragraphs: [
      '일부 형용사는 be동사와 함께 상태나 판단을 나타내고, 뒤의 to V가 그 상태가 향하는 행동을 구체적으로 보여 줍니다.',
      'be ready to V: <<We are ready to start.>>  →  시작할 준비가 되어 있다.',
      'be willing to V: <<She is willing to help.>>  →  기꺼이 도우려고 한다.',
      'be likely to V: <<It is likely to rain tonight.>>  →  오늘 밤 비가 올 가능성이 높다.',
      'be sure to V: <<He is sure to come.>> 틀림없이 올 것이다. / <<Be sure to lock the door.>> 반드시 문을 잠가라.',
      '한 줄 정리 : be + 형용사 + to V에서는 형용사의 상태·판단이 to V의 행동과 연결됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. be about to V · 막 V하려고 하다',
    paragraphs: [
      'be about to V는 어떤 행동이 아주 가까운 시점에 일어나려는 상태를 나타냅니다. 일반적인 미래보다 ‘막 ~하려는 참’이라는 임박한 이미지가 강합니다.',
      '<<The train is about to leave.>>  →  기차가 막 출발하려고 한다. 출발 직전의 상태입니다.',
      '<<I was about to call you.>>  →  나는 막 너에게 전화하려던 참이었다.',
      '<<The game is about to begin.>>  →  경기가 막 시작하려고 한다.',
      '한 줄 정리 : be about to V = V가 바로 일어나기 직전의 상태.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① to V 앞에 too / enough / in order / so as / be + 형용사 / be about 같은 표현이 있는지 확인합니다.',
      '② 앞부분이 정도, 목적, 준비, 의지, 가능성, 확신, 임박 중 무엇을 나타내는지 봅니다.',
      '③ to V가 그 앞의 의미와 어떤 행동 관계를 만드는지 확인합니다.',
      '④ 부정 목적이라면 in order not to / so as not to의 형태를 확인합니다.',
      '⑤ 문장 전체를 자연스러운 한국어로 연결합니다.',
      '한 줄 정리 : 앞 표현의 의미 → to V와의 관계 → 전체 문장의 자연스러운 의미 순서로 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · too / enough',
    paragraphs: ['지나친 정도와 필요한 정도를 가릅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21e-a1',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'He is too tired to walk.',
        options: [
          '그는 걸을 만큼 충분히 피곤하다',
          '그는 너무 피곤해서 걸을 수 없다',
          '그는 걸으려고 피곤하다',
          '그는 걸 준비가 되어 있다',
        ],
        correctIndex: 1,
        explanation: 'too tired라는 지나친 정도가 walk를 어렵게 만듭니다.',
      ),
      GrammarMcProblem(
        id: 'b21e-a2',
        prompt: 'enough가 나타내는 것은?',
        sentence: 'She is old enough to drive.',
        options: ['필요한 정도에 도달함', '정도가 지나침', '미래시제', '수동태'],
        correctIndex: 0,
        explanation: '운전이 가능한 기준에 나이가 도달했음을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b21e-a3',
        prompt: 'too … to V와 enough to V의 대표 차이로 알맞은 것은?',
        sentence: 'too tired to walk / old enough to drive',
        options: [
          'too와 enough는 정도를 나타내도 뜻은 언제나 같다',
          'too는 지나친 정도, enough는 필요한 정도',
          'enough는 문장의 과거 시제를 표시하는 말이다',
          'too는 명사 자리에서만 쓰이는 용법으로 한정된다',
        ],
        correctIndex: 1,
        explanation: '정도와 가능 여부의 방향이 다릅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 목적 표현',
    paragraphs: ['목적을 더 분명하게 나타내는 표현입니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21e-b1',
        prompt: 'in order to V의 의미로 가장 가까운 것은?',
        sentence: 'I left early in order to catch the bus.',
        options: ['V하기 위해', 'V했기 때문에', 'V하고 있는 중', 'V당해서'],
        correctIndex: 0,
        explanation: '목적을 분명하게 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b21e-b2',
        prompt: '의미는?',
        sentence: 'She spoke quietly so as not to wake the baby.',
        options: [
          '아기를 깨웠기 때문에 조용히 말했다',
          '아기를 깨우지 않기 위해 조용히 말했다',
          '아기가 조용히 말하게 했다',
          '아기를 깨울 준비를 했다',
        ],
        correctIndex: 1,
        explanation: 'so as not to V는 부정 목적입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 상태·판단',
    paragraphs: ['형용사의 의미를 먼저 읽고 to V를 붙입니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21e-c1',
        prompt: 'ready가 나타내는 것은?',
        sentence: 'We are ready to start.',
        options: ['준비 상태', '과거 경험', '수동태', '장소'],
        correctIndex: 0,
        explanation: 'to start가 준비된 행동입니다.',
      ),
      GrammarMcProblem(
        id: 'b21e-c2',
        prompt: 'willing의 의미는?',
        sentence: 'She is willing to help.',
        options: ['기꺼이 하려는 의지', '너무 어려움', '가능성이 낮음', '막 일어나려는 상태'],
        correctIndex: 0,
        explanation: '도우려는 의지·태도를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b21e-c3',
        prompt: 'likely는?',
        sentence: 'It is likely to rain tonight.',
        options: ['가능성 판단', '준비 상태', '목적', '과거시제'],
        correctIndex: 0,
        explanation: '비가 올 가능성이 높다는 판단입니다.',
      ),
      GrammarMcProblem(
        id: 'b21e-c4',
        prompt: '의미로 가장 자연스러운 것은?',
        sentence: 'Be sure to lock the door.',
        options: [
          '문이 잠길 가능성이 높다',
          '반드시 문을 잠가라',
          '문을 잠글 만큼 충분하다',
          '문을 잠그지 않기 위해',
        ],
        correctIndex: 1,
        explanation: '명령문에서 반드시 하라는 뜻입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · be about to',
    paragraphs: ['막 일어나려는 임박한 행동을 봅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b21e-d1',
        prompt: '의미는?',
        sentence: 'The train is about to leave.',
        options: [
          '기차가 막 출발하려고 한다',
          '기차가 출발하기에는 너무 늦었다',
          '기차가 출발할 만큼 충분히 빠르다',
          '기차가 출발한 적이 있다',
        ],
        correctIndex: 0,
        explanation: '출발 직전의 임박한 상태입니다.',
      ),
      GrammarMcProblem(
        id: 'b21e-d2',
        prompt: 'be about to V가 가장 잘 나타내는 것은?',
        sentence: 'The train is about to leave.',
        options: [
          '아주 가까운 시점의 행동',
          '오래전부터 반복해 온 습관을 나타낸다',
          '이미 끝나 버린 완료된 과거의 일',
          'leave가 당하는 수동태 구조',
        ],
        correctIndex: 0,
        explanation: '곧, 막 일어나려는 행동을 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      'to부정사의 숙어적 표현은 새로운 문법이 아니라, 정도·목적·준비·의지·가능성·확신·임박 같은 앞의 의미와 to V의 행동이 자주 결합해 굳어진 구조입니다. 앞부분의 의미를 먼저 읽으면 표현 전체도 자연스럽게 이해할 수 있습니다.',
    ],
  ),
];
