import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-20 동명사1 · B-20B 동명사2 · B-20C 동명사3
/// 원고: Downloads/32·33·34_동명사1·2·3_내용정리_최종본.docx
/// 맵 unitIndex 36 / 37 / 38 · IDs: E-GR-B-20 / B-20B / B-20C

const grammarGerundLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-20-T',
    unitIndex: 35,
    kind: GrammarNodeKind.theory,
    titleKo: '35 동명사1',
    subtitleKo: '같은 -ing, 다른 자리 · 동사를 명사 자리에 올리기',
    goalKo:
        '현재분사·진행형·동명사가 모두 -ing여도 자리가 다름을 가릅니다. '
        '동명사는 행동을 하나의 것처럼 명사 자리에 올린 형태임을 이해합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-20-P',
    unitIndex: 35,
    kind: GrammarNodeKind.practice,
    titleKo: '35 연습문제',
    subtitleKo: '자리 판단 작문',
    goalKo: '주어 자리 동명사와 현재분사·진행형을 가려 짧은 문장을 세웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-20B-T',
    unitIndex: 36,
    kind: GrammarNodeKind.theory,
    titleKo: '36 동명사2',
    subtitleKo: '명사 자리인데 동사의 성질이 남아 있습니다',
    goalKo:
        '동명사는 바깥에서 명사 자리이지만 안쪽에는 동사의 성질이 남아, '
        '목적어·부사·전치사구를 데리고 올 수 있음을 이해합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-20B-P',
    unitIndex: 36,
    kind: GrammarNodeKind.practice,
    titleKo: '36 연습문제',
    subtitleKo: '문장에서의 역할 · 안쪽 관계 작문',
    goalKo: '동명사구 전체의 자리와 안쪽 목적어·수식을 나눠 문장을 세웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-20C-T',
    unitIndex: 37,
    kind: GrammarNodeKind.theory,
    titleKo: '37 동명사3',
    subtitleKo: '전치사와 동사 뒤에서 만나는 동명사',
    goalKo:
        '전치사 뒤 명사 자리에 동명사가 오는 원리와, '
        'enjoy처럼 동명사를 목적어로 자주 취하는 결합 습관을 가릅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-20C-P',
    unitIndex: 37,
    kind: GrammarNodeKind.practice,
    titleKo: '37 연습문제',
    subtitleKo: '전치사·결합 습관 작문',
    goalKo: '전치사 뒤 동명사와 enjoy/finish 류, look forward to를 가려 문장을 세웁니다.',
  ),
];

// ─── B-20 동명사1 ───────────────────────────────────────────────

const b20Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '동명사',
    definition: '동사를 -ing로 바꾸어, 행동 자체를 하나의 ‘것’처럼 명사 자리에 올린 형태입니다. Swimming is fun',
  ),
  GrammarGlossaryEntry(
    term: '현재분사',
    definition: '명사를 설명하는 -ing. a swimming boy입니다.',
  ),
  GrammarGlossaryEntry(
    term: '진행형',
    definition: 'be + -ing가 한 덩어리로 주어의 일을 말하는 핵심 동사 자리입니다. The boy is swimming',
  ),
];

const b20Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '현재분사와 동명사가 모두 -ing 형태라는 점을 확인합니다.',
      '-ing의 이름은 모양만 보고 정하지 않고, 문장에서 들어간 자리와 역할로 판단합니다.',
      '동명사는 동작이나 행동을 하나의 ‘것’처럼 다루어 명사 자리에 올리는 형태임을 이해합니다.',
      '진행형, 현재분사, 동명사의 차이를 같은 동사로 비교합니다.',
      '이 단원에서는 동명사의 주어 자리를 중심으로 익히고, 목적어·전치사 뒤의 쓰임은 다음 단원에서 확장합니다.',
      '한 줄 정리 : 동명사는 동사를 -ing로 바꾸어 행동 자체를 하나의 ‘것’처럼 명사 자리에 올린 형태입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '분사1에서 현재분사 -ing는 명사를 설명했고, 현재진행에서는 be + -ing가 문장의 핵심 동사 자리에 있었습니다. 이제 같은 -ing가 ‘행동 자체’를 하나의 대상으로 만들어 명사 자리에 들어갈 수 있다는 점을 봅니다.',
      '<<Swimming is fun.>>  →  수영하는 것은 재미있다. Swimming 전체가 문장의 주어 자리입니다.',
      '<<A swimming boy waved at me.>>  →  수영하고 있는 소년이 나에게 손을 흔들었다. swimming은 boy를 설명하는 현재분사입니다.',
      '<<The boy is swimming.>>  →  그 소년은 수영하고 있다. is swimming은 진행형입니다.',
      '한 줄 정리 : 같은 -ing라도 역할은 다릅니다. 모양보다 자리를 먼저 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 왜 동사를 명사처럼 만들까요?',
    paragraphs: [
      '동사는 원래 ‘무슨 일을 한다’를 나타냅니다. 그런데 때로는 그 행동 자체를 이야기의 대상으로 삼고 싶습니다.',
      '<<I swim.>>  →  나는 수영한다. swim은 주어 I의 행동입니다.',
      '<<Swimming is fun.>>  →  수영하는 것은 재미있다. 수영이라는 행동 자체를 ‘하나의 것’처럼 주어 자리에 올렸습니다.',
      '이처럼 동사를 -ing 형태로 바꾸어 명사 자리에 사용할 때 이를 동명사라고 합니다.',
      '한 줄 정리 : 동명사 = 행동을 하나의 ‘것’처럼 만들어 명사 자리에 올린 -ing 형태.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 같은 -ing, 다른 자리',
    paragraphs: [
      '현재분사와 동명사는 형태가 같기 때문에 단어만 떼어 놓고 이름을 정하기 어렵습니다. 문장에서 어디에 들어갔는지를 먼저 확인해야 합니다.',
      '<<The boy is swimming.>>  →  소년이 수영하고 있다. 진행형. 주어의 행동이 진행 중.',
      '<<a swimming boy>>  →  수영하고 있는 소년. 현재분사. boy를 설명.',
      '<<Swimming is fun.>>  →  수영하는 것은 재미있다. 동명사. Swimming 자체가 주어.',
      '한 줄 정리 : 진행형은 동사 핵심, 현재분사는 명사 설명, 동명사는 명사 자리.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 동명사는 문장에서 명사 자리로 움직입니다',
    paragraphs: [
      '<<Reading is useful.>>  →  읽는 것은 유용하다. Reading이 ‘무엇이 유용한가?’에 답하며 주어 자리에 있습니다.',
      '<<Walking is good exercise.>>  →  걷는 것은 좋은 운동이다. Walking 전체가 이야기의 주인공입니다.',
      '<<Cooking can be relaxing.>>  →  요리하는 것은 마음을 편안하게 할 수 있다. Cooking은 행동이지만 바깥에서는 명사처럼 주어 자리에 있습니다.',
      '이 단원에서는 주어 자리를 먼저 익힙니다. 다음 단원에서는 목적어·보어처럼 다른 명사 자리까지 넓힙니다.',
      '한 줄 정리 : 동명사는 행동의 뜻을 가지면서도 문장 바깥에서는 명사 자리를 차지할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 판단 순서',
    paragraphs: [
      '① -ing가 문장의 핵심 동사와 함께 쓰였는가? → be + -ing라면 진행형인지 확인합니다.',
      '② -ing가 바로 옆의 명사를 설명하는가? → 현재분사인지 확인합니다.',
      '③ -ing 덩어리 자체가 주어·목적어 같은 명사 자리에 들어갔는가? → 동명사인지 확인합니다.',
      '④ 모양이 아니라 문장에서 하는 역할로 이름을 정합니다.',
      '한 줄 정리 : -ing를 보면 ‘진행인가? 명사 설명인가? 명사 자리인가?’를 순서대로 묻습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 같은 -ing, 다른 역할',
    paragraphs: [
      '모양보다 자리를 먼저 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b20-a1',
        prompt: 'Swimming의 역할은?',
        sentence: 'Swimming is fun.',
        options: ['진행형', '현재분사', '동명사', '전치사'],
        correctIndex: 2,
        explanation: 'Swimming 전체가 주어 자리에 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b20-a2',
        prompt: 'swimming은?',
        sentence: 'A swimming boy waved at me.',
        options: ['boy를 설명하는 현재분사', '문장의 주어인 동명사', '과거형', '조동사'],
        correctIndex: 0,
        explanation: 'swimming은 바로 뒤의 boy를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b20-a3',
        prompt: 'is swimming은?',
        sentence: 'The boy is swimming.',
        options: ['동명사', '진행형', '명사 수식', '전치사구'],
        correctIndex: 1,
        explanation: 'be + -ing가 문장의 핵심 동사 역할을 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 자리 판단',
    paragraphs: [
      '동명사는 행동을 하나의 것처럼 다룹니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b20-b1',
        prompt: 'Reading이 답하는 질문은?',
        sentence: 'Reading is useful.',
        options: ['무엇이 유용한가?', '어떤 reading인가?', '어디서 읽는가?', '누가 읽었나?'],
        correctIndex: 0,
        explanation: 'Reading이 문장의 주어입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b20-b2',
        prompt: '다음 설명은 맞을까요?',
        sentence: '-ing는 모양만 보면 동명사인지 현재분사인지 바로 알 수 있다.',
        correctIsO: false,
        explanation: '형태는 같으므로 자리와 역할을 봐야 합니다.',
      ),
      GrammarMcProblem(
        id: 'b20-b3',
        prompt: '동명사의 핵심 이미지로 가장 알맞은 것은?',
        sentence: 'Swimming is fun.',
        options: ['행동을 하나의 ‘것’처럼 다룸', '과거시간 표시', '수동태 표시', '명사를 꾸미는 것만 가능'],
        correctIndex: 0,
        explanation: '동작을 명사 자리에서 다룰 수 있게 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '동명사는 동사를 -ing로 바꾸어 행동 자체를 하나의 ‘것’처럼 명사 자리에 올린 형태입니다.',
    ],
  ),
];

// ─── B-20B 동명사2 ──────────────────────────────────────────────

const b20bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '동명사구',
    definition: '동명사에 목적어·부사·전치사구가 붙은 덩어리. 바깥에서는 하나의 명사 자리입니다. reading English books quietly',
  ),
  GrammarGlossaryEntry(
    term: '문장에서의 역할',
    definition: '동명사구 전체가 주어·목적어·보어처럼 문장에서 차지하는 자리입니다.',
  ),
  GrammarGlossaryEntry(
    term: '안쪽 동사 관계',
    definition: '원래 동사가 목적어·부사·전치사구를 유지하는 관계입니다. reading → books',
  ),
];

const b20bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '동명사가 바깥에서는 명사 자리에 들어가지만, 안쪽에는 동사의 성질이 남아 있음을 이해합니다.',
      '원래 동사가 목적어를 요구하면 동명사 뒤에도 목적어가 올 수 있음을 이해합니다.',
      '동명사 뒤에 부사와 전치사구가 붙어 행동의 방법·장소 같은 이미지를 더할 수 있음을 확인합니다.',
      '동명사 덩어리 전체가 주어·목적어·보어 자리에 들어갈 수 있음을 익힙니다.',
      '긴 동명사구도 ‘문장에서의 역할’과 ‘안쪽 동사 관계’를 나누어 읽습니다.',
      '한 줄 정리 : 동명사는 바깥에서는 명사처럼 자리를 차지하지만, 안쪽에는 원래 동사의 목적어·수식 관계가 남아 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '동명사는 명사 자리에 들어가지만 완전히 평범한 명사로 바뀌는 것은 아닙니다. 안쪽에는 원래 동사의 성질이 남아 있어서 목적어를 데리고 오거나, 부사·전치사구의 설명을 받을 수 있습니다.',
      '<<Reading books is fun.>>  →  책을 읽는 것은 재미있다. [Reading books] 전체는 주어지만, 안에서는 read → books 관계가 남아 있습니다.',
      '<<Reading books quietly is relaxing.>>  →  조용히 책을 읽는 것은 마음을 편안하게 한다. quietly는 reading을 꾸밉니다.',
      '한 줄 정리 : 바깥에서는 명사 자리, 안쪽에서는 동사 성질.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 목적어를 데리고 올 수 있습니다',
    paragraphs: [
      '<<I read books.>>  →  나는 책을 읽는다. read는 books라는 대상을 가집니다.',
      '<<Reading books is fun.>>  →  책을 읽는 것은 재미있다. read가 동명사가 되어도 books는 여전히 읽는 대상입니다.',
      '<<Solving problems is interesting.>>  →  문제를 푸는 것은 흥미롭다. solve가 원래 문제를 대상으로 가지므로 solving problems가 자연스럽습니다.',
      '즉 동명사로 바뀌었다고 해서 원래 동사가 요구하던 핵심 관계까지 사라지는 것은 아닙니다.',
      '한 줄 정리 : 동명사는 명사 자리로 가도 원래 동사의 목적어 관계를 유지할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 부사와 전치사구도 함께 올 수 있습니다',
    paragraphs: [
      '<<Reading slowly helps me understand.>>  →  천천히 읽는 것은 내가 이해하는 데 도움이 된다. slowly가 reading의 방법을 설명합니다.',
      '<<Swimming in the river can be dangerous.>>  →  강에서 수영하는 것은 위험할 수 있다. in the river가 수영하는 장소 이미지를 더합니다.',
      '<<Studying with friends is enjoyable.>>  →  친구들과 공부하는 것은 즐겁다. with friends가 누구와 공부하는지 더합니다.',
      '동명사구가 길어져도 전체는 하나의 명사 자리로 움직일 수 있습니다.',
      '한 줄 정리 : 동명사 안쪽에는 목적어·부사·전치사구가 붙어 작은 동사 구조를 만들 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 동명사 덩어리는 여러 명사 자리에 들어갑니다',
    paragraphs: [
      '주어 자리: <<Reading English books is useful.>>  →  영어책을 읽는 것은 유용하다. [Reading English books] 전체가 주어입니다.',
      '목적어 자리: <<I enjoy reading English books.>>  →  나는 영어책 읽는 것을 즐긴다. enjoy가 무엇을 즐기는지 묻고, [reading English books]가 목적어입니다.',
      '보어 자리: <<My hobby is reading English books.>>  →  내 취미는 영어책 읽기이다. reading English books가 hobby가 무엇인지 설명합니다.',
      '세 문장에서 안쪽 구조 read → English books는 그대로지만, 바깥에서 차지하는 자리가 달라집니다.',
      '한 줄 정리 : 동명사구 전체는 명사 자리로 움직이고, 안쪽 동사 관계는 유지됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 바깥 구조와 안쪽 구조를 나누어 읽기',
    paragraphs: [
      '<<I enjoy reading English books quietly.>>  →  나는 영어책을 조용히 읽는 것을 즐긴다.',
      '바깥: I → enjoy → [reading English books quietly] / 안쪽: reading → books, quietly → reading',
      '긴 문장을 볼 때는 동명사구 전체를 먼저 하나의 덩어리로 묶고, 그 안에서 동사가 무엇을 대상으로 가지는지 다시 확인합니다.',
      '바깥 질문: 이 동명사구 전체가 주어인가, 목적어인가, 보어인가?',
      '안쪽 질문: 원래 동사는 무엇을 요구하는가? 목적어·부사·전치사구가 붙었는가?',
      '한 줄 정리 : 먼저 큰 자리, 그다음 동명사 안쪽의 작은 동사 구조를 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 동사의 성질이 남아 있습니다',
    paragraphs: [
      '안쪽 관계를 읽습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b20b-a1',
        prompt: 'books의 역할로 가장 알맞은 것은?',
        sentence: 'Reading books is fun.',
        options: ['reading의 대상', '문장의 주어', '전치사', '조동사'],
        correctIndex: 0,
        explanation: '동명사 안쪽에서 read → books 관계가 남습니다.',
      ),
      GrammarMcProblem(
        id: 'b20b-a2',
        prompt: 'in the river는?',
        sentence: 'Swimming in the river can be dangerous.',
        options: ['수영의 장소 이미지를 더함', '문장 전체의 주어 역할을 맡는다', '수영을 수식하는 과거분사구이다', '동명사의 목적어로만 쓰일 수 있다'],
        correctIndex: 0,
        explanation: '전치사구가 동명사의 행동을 설명합니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b20b-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '동명사가 되면 원래 동사의 목적어 관계는 모두 사라진다.',
        correctIsO: false,
        explanation: '원래 동사의 성질이 남아 목적어를 데리고 올 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 문장에서의 역할',
    paragraphs: [
      '덩어리 전체가 어느 자리인지 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b20b-b1',
        prompt: '[reading English books] 전체의 역할은?',
        sentence: 'I enjoy reading English books.',
        options: ['enjoy의 목적어', '문장의 주어', '현재분사 수식', '전치사구'],
        correctIndex: 0,
        explanation: '무엇을 즐기는지 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b20b-b2',
        prompt: 'reading books는?',
        sentence: 'My hobby is reading books.',
        options: ['주격보어', '과거형', '진행형', '전치사'],
        correctIndex: 0,
        explanation: '취미가 무엇인지 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b20b-b3',
        prompt: 'quietly는?',
        sentence: 'Reading books quietly is relaxing.',
        options: ['reading의 방법을 설명', 'books의 복수표시', '수동태', '주어'],
        correctIndex: 0,
        explanation: '동명사 안쪽에서 부사가 동작을 꾸밉니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '동명사는 바깥에서는 명사처럼 자리를 차지하지만, 안쪽에는 원래 동사의 목적어·수식 관계가 남아 있습니다.',
    ],
  ),
];

// ─── B-20C 동명사3 ──────────────────────────────────────────────

const b20cGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '전치사 뒤 동명사',
    definition: '전치사 뒤에는 명사 역할이 옵니다. 행동을 넣고 싶으면 동명사. good at solving problems',
  ),
  GrammarGlossaryEntry(
    term: '전치사 to',
    definition: 'look forward to처럼 전치사인 to. 뒤에 명사 또는 동명사입니다. to seeing',
  ),
  GrammarGlossaryEntry(
    term: '결합 습관',
    definition: 'enjoy, finish, avoid처럼 목적어로 동명사를 자주 취하는 동사 묶음. 모든 동사가 -ing만 받는 것은 아닙니다.',
  ),
];

const b20cTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '전치사 뒤에는 명사 역할의 말이 오며, 행동을 넣고 싶을 때 동명사를 사용할 수 있음을 이해합니다.',
      'at, in, about, for, without, to 등의 전치사와 동명사가 결합하는 구조를 읽습니다.',
      'look forward to seeing처럼 to가 전치사일 때 -ing가 자연스러운 이유를 이해합니다.',
      'enjoy, finish, avoid, mind, keep, practice, give up처럼 동명사를 목적어로 자주 취하는 동사를 대표적으로 익힙니다.',
      '모든 동사가 같은 방식으로 -ing를 받는 것은 아니며, 일부 결합은 영어의 사용 습관으로 익혀야 함을 이해합니다.',
      '한 줄 정리 : 동명사는 명사 자리로 들어가므로 전치사 뒤에 올 수 있고, 일부 동사 뒤에서는 영어의 결합 습관에 따라 목적어로 자주 사용됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '동명사는 명사 자리에 들어갈 수 있기 때문에 전치사 뒤에서도 자연스럽게 사용할 수 있습니다. 또한 어떤 동사들은 뒤에 행동을 목적어로 놓을 때 -ing 형태를 자주 요구합니다. 이 단원에서는 원리로 설명할 수 있는 부분과, 영어의 결합 습관으로 익혀야 하는 부분을 나눠 봅니다.',
      '<<She is good at solving problems.>>  →  그녀는 문제 푸는 것을 잘한다. at 뒤 명사 자리 + solving problems',
      '<<I enjoy reading books.>>  →  나는 책 읽는 것을 즐긴다. enjoy가 동명사구를 목적어로 취합니다.',
      '한 줄 정리 : 전치사 뒤는 명사 자리, 일부 동사 뒤는 영어의 결합 습관에 따라 동명사가 옵니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 전치사 뒤에서 행동을 말하고 싶다면',
    paragraphs: [
      '<<She is good at math.>>  →  그녀는 수학을 잘한다. at 뒤에 명사 math가 옵니다.',
      '<<She is good at solving problems.>>  →  그녀는 문제 푸는 것을 잘한다. 행동을 넣기 위해 solving problems를 명사 자리로 사용합니다.',
      '핵심은 ‘at + -ing 공식’을 외우는 것이 아니라, 전치사 뒤에 명사 역할이 필요하다는 원리입니다.',
      '한 줄 정리 : 전치사 뒤 명사 자리 + 행동 → 동명사.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 자주 만나는 전치사 + 동명사',
    paragraphs: [
      '전치사마다 기본 이미지가 다르지만, 공통점은 뒤에 명사 역할을 하는 동명사구가 들어간다는 것입니다.',
      'at: <<She is good at solving problems.>>  →  어떤 일에 능숙함.',
      'in: <<He is interested in learning English.>>  →  관심이 머무는 대상.',
      'about: <<We talked about changing the plan.>>  →  이야기의 주제.',
      'for: <<Thank you for helping me.>>  →  이유·관련 대상.',
      'without: <<He left without saying goodbye.>>  →  그 행동 없이.',
      '한 줄 정리 : 전치사의 의미는 유지되고, 동명사구가 그 전치사의 대상 자리에 들어갑니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. to 뒤에 -ing가 오는 경우가 있습니다',
    paragraphs: [
      '<<I want to study.>>  →  나는 공부하고 싶다. 여기서 to는 to부정사의 일부입니다.',
      '<<I look forward to seeing you.>>  →  나는 너를 만나기를 기대한다. 여기서 to는 전치사이므로 뒤에 명사 역할이 필요하고 seeing이 옵니다.',
      '따라서 ‘to 다음에는 항상 동사원형’이라고 외우면 이런 문장에서 막힙니다. 먼저 그 to가 무엇인지 확인해야 합니다.',
      'to부정사의 to → 뒤에 동사원형. 전치사 to → 뒤에 명사 또는 동명사.',
      '한 줄 정리 : to의 모양은 같아도 역할이 다릅니다. 전치사 to 뒤에는 동명사가 올 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 동명사를 목적어로 자주 취하는 동사',
    paragraphs: [
      '이 부분은 전치사 뒤의 명사 자리처럼 하나의 규칙만으로 전부 예측하기 어렵습니다. 영어 동사마다 뒤에 어떤 형태를 자연스럽게 이어 쓰는지 결합 습관이 있기 때문입니다.',
      'enjoy: <<I enjoy reading.>>  →  즐기다.',
      'finish: <<She finished doing her homework.>>  →  끝내다.',
      'avoid: <<He avoided answering the question.>>  →  피하다.',
      'mind: <<Do you mind opening the window?>>  →  꺼리다.',
      'keep: <<Keep trying.>>  →  계속하다.',
      'practice: <<She practices speaking English.>>  →  연습하다.',
      'give up: <<He gave up smoking.>>  →  포기하다.',
      '대표 동사를 묶음으로 익히되, ‘왜 모든 동사가 -ing를 받지 않는가?’를 이상한 예외로 보지 않습니다.',
      '한 줄 정리 : 전치사 뒤 -ing는 자리 원리, 특정 동사 뒤 -ing는 결합 습관도 함께 익힙니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 판단 순서',
    paragraphs: [
      '① -ing 앞에 전치사가 있는가? → 전치사 뒤 명사 자리인지 봅니다.',
      '② to가 보이면 to부정사의 to인지 전치사 to인지 확인합니다.',
      '③ 앞의 동사가 enjoy, finish, avoid처럼 동명사를 자주 목적어로 취하는 동사인지 확인합니다.',
      '④ 동명사구 안쪽에 목적어·부사·전치사구가 더 있는지도 함께 읽습니다.',
      '한 줄 정리 : 전치사인지 → to의 역할은 무엇인지 → 앞 동사의 결합 습관은 무엇인지 순서대로 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 전치사 뒤 동명사',
    paragraphs: [
      '전치사 뒤는 명사 자리입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b20c-a1',
        prompt: 'solving problems가 오는 이유로 가장 알맞은 것은?',
        sentence: 'She is good at solving problems.',
        options: ['전치사 뒤 명사 자리라서', '과거시제 문장이라서', '수동태 문장이라서', 'to부정사 자리라서'],
        correctIndex: 0,
        explanation: '행동을 명사 자리로 넣기 위해 동명사를 씁니다.',
      ),
      GrammarMcProblem(
        id: 'b20c-a2',
        prompt: 'saying goodbye는?',
        sentence: 'He left without saying goodbye.',
        options: ['without 목적어', '진행의 -ing', '동사의 과거', '문장 주어'],
        correctIndex: 0,
        explanation: '전치사 without 뒤에 동명사구가 옵니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b20c-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '전치사 뒤에 행동을 넣고 싶다면 동명사를 사용할 수 있다.',
        correctIsO: true,
        explanation: '동명사가 명사 역할을 하기 때문입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · to와 동명사',
    paragraphs: [
      '같은 to라도 역할이 다릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b20c-b1',
        prompt: 'to는?',
        sentence: 'I look forward to seeing you.',
        options: ['전치사', 'to부정사 표지', '조동사', '과거형'],
        correctIndex: 0,
        explanation: '따라서 뒤에 seeing 같은 동명사가 올 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b20c-b2',
        prompt: 'to 뒤에 study가 오는 이유는?',
        sentence: 'I want to study.',
        options: ['to가 전치사라서 뒤에 명사 study가 와서', 'to부정사이기 때문에 동사원형이 와서', 'want to study가 수동태로 쓰여서', 'study가 이 자리에서 과거분사로 쓰여서'],
        correctIndex: 1,
        explanation: '두 to는 역할이 다릅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 동사별 결합',
    paragraphs: [
      '모든 동사가 -ing만 받는 것은 아닙니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b20c-c1',
        prompt: 'reading books는?',
        sentence: 'I enjoy reading books.',
        options: ['enjoy의 목적어', '현재분사 수식', '진행형', '전치사구'],
        correctIndex: 0,
        explanation: 'enjoy는 동명사를 목적어로 자주 취합니다.',
      ),
      GrammarMcProblem(
        id: 'b20c-c2',
        prompt: 'answering the question은?',
        sentence: 'He avoided answering the question.',
        options: ['목적어', '주어', '수동태', '과거형'],
        correctIndex: 0,
        explanation: 'avoid 뒤에 동명사구가 옵니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b20c-c3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '모든 영어 동사는 목적어로 -ing만 사용한다.',
        correctIsO: false,
        explanation: '동사마다 뒤에 이어지는 형태의 결합 습관이 다릅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '동명사는 명사 자리로 들어가므로 전치사 뒤에 올 수 있고, 일부 동사 뒤에서는 영어의 결합 습관에 따라 목적어로 자주 사용됩니다.',
    ],
  ),
];
