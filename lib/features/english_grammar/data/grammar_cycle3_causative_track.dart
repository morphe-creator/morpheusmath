import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// D-46 사역동사1 · D-47 사역동사2 · D-48 사역동사3 · D-48B 사역동사4
/// 원고: Downloads/40–43_사역동사*_내용정리_개정최종본.docx
/// 맵 unitIndex 120–123 · IDs: E-GR-D-46 / D-47 / D-48 / D-48B
/// 지각동사1–3은 grammar_perception_track.dart (D-49 / D-49B / D-49C, 맵 124–126).

const grammarCycle3CausativeLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-46-T',
    unitIndex: 43,
    kind: GrammarNodeKind.theory,
    titleKo: '43 사역동사1',
    subtitleKo: '목적어가 하는 행동을 붙이다 · 왜 동사원형을 쓸까?',
    goalKo:
        '사역동사는 주어가 목적어의 행동에 영향을 주어 목적어가 어떤 행동을 하게 만드는 관계임을 이해합니다. '
        '시제는 앞의 사역동사가 맡고, 목적어의 행동은 동사원형 목적격보어로 나타냅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-46-P',
    unitIndex: 43,
    kind: GrammarNodeKind.practice,
    titleKo: '43 연습문제',
    subtitleKo: '목적어가 하는 행동 작문',
    goalKo: 'make + 목적어 + 동사원형과 make + 목적어 + 형용사를 가려 문장을 세웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-47-T',
    unitIndex: 44,
    kind: GrammarNodeKind.theory,
    titleKo: '44 사역동사2',
    subtitleKo: 'make · let · have · 같은 구조, 다른 영향 방식',
    goalKo:
        'make / let / have는 목적어 + 동사원형 구조는 같지만, '
        '원인·압력 / 허락 / 지시·부탁·역할 부여의 관계가 다름을 읽습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-47-P',
    unitIndex: 44,
    kind: GrammarNodeKind.practice,
    titleKo: '44 연습문제',
    subtitleKo: 'make · let · have 작문',
    goalKo: '같은 행동이라도 관여 방식에 맞는 사역동사를 골라 문장을 세웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-48-T',
    unitIndex: 45,
    kind: GrammarNodeKind.theory,
    titleKo: '45 사역동사3',
    subtitleKo: '사역 구조의 확장 · 하게 하다와 되게 하다',
    goalKo:
        'get + O + to V, help + O + (to) V, have/get + O + p.p., '
        'make의 수동 be made to V에서 목적어가 행동하는 쪽인지 받는 쪽인지 가릅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-48-P',
    unitIndex: 45,
    kind: GrammarNodeKind.practice,
    titleKo: '45 연습문제',
    subtitleKo: '하게 하다 · 되게 하다 작문',
    goalKo: '목적어가 뒤 행동을 하는지 받는지 보고 get/help/p.p./수동 문장을 세웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-48B-T',
    unitIndex: 46,
    kind: GrammarNodeKind.theory,
    titleKo: '46 사역동사4',
    subtitleKo: '총정리 · 목적어가 행동하는가, 행동을 받는가',
    goalKo:
        'make / let / have / get / help를 한 원리로 정리하고, '
        '목적어 뒤 형태와 O가 행동하는 쪽인지 받는 쪽인지를 먼저 판단합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-48B-P',
    unitIndex: 46,
    kind: GrammarNodeKind.practice,
    titleKo: '46 연습문제',
    subtitleKo: '행동하는가 · 받는가 작문',
    goalKo: 'V / to V / p.p.와 능동·수동을 가려 사역 문장을 세웁니다.',
  ),
];

// ─── D-46 사역동사1 ───────────────────────────────────────────────

const d46Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '사역동사',
    definition: '주어가 목적어의 행동에 영향을 주어, 목적어가 어떤 행동을 하게 만드는 동사입니다. I made him clean the room',
  ),
  GrammarGlossaryEntry(
    term: '원형부정사',
    definition: 'to 없이 동사원형만 쓴 형태. 사역 구조에서 목적어가 하는 행동입니다. make him clean',
  ),
  GrammarGlossaryEntry(
    term: '목적격보어',
    definition: '목적어를 보충 설명하는 말. 형용사는 상태, 동사원형은 행동입니다. made me sad / made me cry',
  ),
];

const d46Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '사역동사가 주어의 행동만 말하는 것이 아니라, 목적어가 어떤 행동을 하도록 만드는 관계를 나타냄을 이해합니다.',
      '일반 문장과 사역 구조를 비교하여 목적어 뒤에 또 하나의 동사가 필요한 이유를 이해합니다.',
      '사역동사 뒤의 동사원형이 독립된 핵심 동사가 아니라, 목적어가 하는 행동을 나타내는 목적격보어임을 이해합니다.',
      '문장의 시제와 주어 일치는 앞의 사역동사가 담당하고, 뒤의 동사원형은 시제가 없는 형태로 행동 내용만 나타냄을 이해합니다.',
      '목적어가 바깥에서는 사역동사의 목적어이면서, 안쪽에서는 뒤 행동의 의미상 주체가 되는 관계를 읽고, make의 일반 쓰임과 사역 구조를 구분합니다.',
      '한 줄 정리 : 사역 구조는 “누가 → 누구에게 → 무엇을 하게 하는가”를 한 문장 안에 나타냅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '보통 한 문장에서는 주어가 핵심 동사의 행동을 합니다. <<He cleans the room.>>  →  He가 직접 clean합니다.',
      '다른 사람이 어떤 행동을 하도록 만들고 싶다면, 한 문장 안에 두 사람의 관계와 두 행동의 관계를 함께 넣어야 합니다.',
      '<<I made him clean the room.>>  →  나는 그에게 방을 청소하게 했다. I가 made의 주어이고, 실제 clean의 행동은 him이 합니다.',
      '이 문장의 핵심 동사는 made입니다. clean은 새로운 독립 문장의 핵심 동사가 아니라, 목적어 him이 어떤 행동을 하게 되었는지를 보여 줍니다.',
      '한 줄 정리 : 사역동사 = 주어가 목적어의 행동에 영향을 주어, 목적어가 어떤 행동을 하게 만드는 동사.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 일반 문장과 사역 문장은 무엇이 다를까?',
    paragraphs: [
      '일반 문장: <<He cleans the room.>>  →  He → cleans → the room. He가 직접 행동합니다.',
      '사역 문장: <<I make him clean the room.>>  →  I → make → him → clean → the room. I가 원인이 되고 him이 clean합니다.',
      '사역 문장에서는 I가 주어이고 make가 핵심 동사입니다. him은 make의 목적어지만, 동시에 clean이라는 행동을 실제로 하는 대상입니다.',
      '<<The teacher made us stay after school.>>  →  us는 made의 목적어이면서 stay의 행동 주체입니다.',
      '<<The joke made everyone laugh.>>  →  everyone이 실제로 laugh합니다.',
      '한 줄 정리 : 일반 문장에서는 주어가 직접 행동하고, 사역 문장에서는 목적어가 뒤의 행동을 하게 됩니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd46-a1',
        prompt: '문장의 핵심 동사는?',
        sentence: 'I made him clean the room.',
        options: ['made', 'him', 'clean', 'room'],
        correctIndex: 0,
        explanation: '시제는 made가 나타내며 문장의 핵심 동사입니다.',
      ),
      GrammarMcProblem(
        id: 'd46-a2',
        prompt: '실제로 clean하는 사람은?',
        sentence: 'I made him clean the room.',
        options: ['I', 'him', 'the room', 'made'],
        correctIndex: 1,
        explanation: 'him은 made의 목적어이면서 clean의 의미상 주체입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd46-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '사역 문장에서는 주어가 뒤의 모든 행동을 직접 한다.',
        correctIsO: false,
        explanation: '뒤 동사원형의 행동은 목적어가 하는 경우가 핵심입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 왜 목적어 뒤에 또 동사가 올까?',
    paragraphs: [
      '사역동사는 “누구에게 영향을 주었는가?”만 말하면 의미가 충분하지 않은 경우가 많습니다. 그 목적어가 결국 무엇을 하게 되었는지까지 이어야 사건이 완성됩니다.',
      '<<I made him wait.>>  →  wait가 him이 하게 된 행동을 구체적으로 보여 줍니다.',
      '바깥 관계 I → made → him / 안쪽 행동 him → wait. She → made → me / me → apologize.',
      '목적어 him, me는 바깥에서는 made의 목적어이지만, 안쪽에서는 wait, apologize를 하는 주체입니다.',
      '한 줄 정리 : 목적어 뒤의 동사는 “그 목적어가 무엇을 하는가”를 보여 줍니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 왜 동사원형을 사용할까?',
    paragraphs: [
      '독립된 문장의 핵심 동사는 시제와 주어에 따라 형태가 바뀝니다. <<He cleans the room.>> / <<He cleaned the room.>>',
      '사역 문장에서는 문장의 시제와 주어 일치를 앞의 사역동사가 담당합니다.',
      '<<I make him clean the room.>>  →  현재의 핵심 동사는 make. <<I made him clean the room.>>  →  과거는 made. clean은 그대로입니다.',
      '<<She makes him clean the room.>>  →  3인칭 단수 표지는 makes에 붙고, clean에는 붙지 않습니다.',
      '학교 문법에서는 to 없이 동사원형만 쓰인 형태를 원형부정사라고 부릅니다. 먼저 “목적어가 하는 행동을 동사원형으로 붙인다”는 관계를 이해한 뒤 용어를 붙이면 됩니다.',
      '한 줄 정리 : 문장의 시제는 사역동사가 담당하고, 목적어의 행동은 시제가 없는 동사원형으로 나타냅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd46-b1',
        prompt: '3인칭 단수 -s가 붙는 곳은?',
        sentence: 'She makes him clean the room.',
        options: ['makes', 'him', 'clean', 'room'],
        correctIndex: 0,
        explanation: '문장의 시제·주어 일치는 핵심 동사 makes가 담당합니다.',
      ),
      GrammarMcProblem(
        id: 'd46-b2',
        prompt: '과거를 나타내는 말은?',
        sentence: 'I made him clean the room.',
        options: ['made', 'clean', 'him', 'room'],
        correctIndex: 0,
        explanation: '과거 정보는 made에 표시됩니다.',
      ),
      GrammarMcProblem(
        id: 'd46-b3',
        prompt: '사역동사 뒤의 동사원형에 대한 설명으로 알맞은 것은?',
        sentence: 'I make him clean the room.',
        options: [
          '사역동사 뒤라도 독립된 핵심 동사라서 자체 시제를 가진다',
          '목적어가 하는 행동 내용을 나타내는 시제 없는 형태이다',
          'clean이 him 앞의 명사를 항상 꾸미는 말이다',
          'clean이 이미 받은 일을 나타내는 과거분사이다',
        ],
        correctIndex: 1,
        explanation: '동사원형은 목적어의 행동 내용이며 독립된 시제 동사가 아닙니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 목적격보어 · 목적어가 어떤 행동을 하는지 설명',
    paragraphs: [
      '5형식은 목적어 뒤에 목적어를 설명하는 말이 오는 구조입니다. 사역동사의 동사원형도 같은 목적격보어 자리에서 목적어의 행동을 설명합니다.',
      '<<The news made me sad.>>  →  sad가 목적어 me의 상태를 설명합니다.',
      '<<The news made me cry.>>  →  cry가 목적어 me가 하게 된 행동을 설명합니다.',
      '<<She made him clean the room.>>  →  clean the room이 him이 하는 행동입니다.',
      '형용사가 오면 목적어의 상태를, 동사원형이 오면 목적어가 하는 행동을 보여 줍니다. 중요한 공통점은 둘 다 목적어에 대한 정보를 보충한다는 것입니다.',
      '한 줄 정리 : 목적격보어는 목적어를 보충 설명하고, 동사원형 목적보어는 목적어가 하는 행동을 나타냅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd46-c1',
        prompt: 'sad의 역할은?',
        sentence: 'The news made me sad.',
        options: ['목적격보어', '문장 주어', '목적어', '핵심 동사'],
        correctIndex: 0,
        explanation: 'sad가 목적어 me의 상태를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd46-c2',
        prompt: 'cry의 역할은?',
        sentence: 'The news made me cry.',
        options: ['목적격보어', '문장 주어', '동사 과거형', '장소 전치사'],
        correctIndex: 0,
        explanation: 'cry는 목적어 me가 하게 된 행동을 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd46-c3',
        prompt: '목적어와 동사원형의 안쪽 관계로 알맞은 것은?',
        sentence: 'The teacher made us read the book.',
        options: ['teacher → read', 'us → read', 'book → read', 'made → book'],
        correctIndex: 1,
        explanation: '실제 read의 행동 주체는 us입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. make의 일반적인 쓰임과 사역 구조',
    paragraphs: [
      'make를 보면 무조건 사역동사라고 판단하면 안 됩니다. 같은 make라도 뒤에 어떤 구조가 이어지는지에 따라 의미와 문장형식이 달라집니다.',
      'make + 명사: <<She made a cake.>>  →  무언가를 만들다. 목적어 뒤에 별도의 보어가 없습니다.',
      'make + 목적어 + 형용사: <<The song made me happy.>>  →  O가 어떤 상태가 되게 함.',
      'make + 목적어 + 동사원형: <<She made me clean the room.>>  →  O가 어떤 행동을 하게 함.',
      '한 줄 정리 : 같은 make라도 뒤 구조가 달라지면 “만들다 / 상태가 되게 하다 / 행동하게 하다”의 관계가 달라집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 목적어가 바깥에서는 목적어, 안쪽에서는 행동의 주체',
    paragraphs: [
      '<<The teacher made us read the book.>>  →  바깥: teacher → made → us / 안쪽: us → read → the book',
      '<<My mother made me wash the dishes.>>  →  바깥: mother → made → me / 안쪽: me → wash → the dishes',
      'us와 me는 문장 전체에서 사역동사의 목적어입니다. 동시에 read와 wash라는 뒤 행동의 의미상 주체입니다.',
      '뒤의 동사도 원래 동사의 성질을 유지합니다. <<She made him speak English slowly.>>  →  speak → English, slowly → speak',
      '한 줄 정리 : 사역 구조 안에서도 뒤 동사는 원래의 목적어·부사 관계를 그대로 유지합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① 문장의 핵심 동사를 찾습니다. → make / made / makes처럼 시제를 가진 동사가 무엇인지 봅니다.',
      '② 그 핵심 동사의 목적어를 찾습니다. → 누가 영향을 받는 대상인지 확인합니다.',
      '③ 목적어 뒤에 동사원형이 있는지 봅니다. → 목적어가 하게 되는 행동인지 확인합니다.',
      '④ 목적어와 동사원형 사이에 “O가 V한다”는 안쪽 행동 관계가 성립하는지 확인합니다.',
      '⑤ 뒤 동사 안에 목적어·부사·전치사구가 더 있다면 원래 동사의 관계대로 묶고, 주어가 직접 행동한 문장인지 사역 구조인지 정리합니다.',
      '한 줄 정리 : 핵심 동사 → 목적어 → 목적어가 하는 행동 → 안쪽 동사 관계 순서로 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · make의 구조',
    paragraphs: [
      '앞에서 본 자리를 한 번에 확인해 봅시다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd46-d1',
        prompt: 'make는?',
        sentence: 'She made a cake.',
        options: ['케이크를 만들었다', '케이크가 행동하게 했다', 'a cake가 목적격보어이다', '동사원형 목적보어를 가진다'],
        correctIndex: 0,
        explanation: 'a cake는 make의 목적어이고 별도의 행동 보어가 없습니다.',
      ),
      GrammarMcProblem(
        id: 'd46-d2',
        prompt: 'happy는?',
        sentence: 'The song made me happy.',
        options: ['me의 상태', 'me가 하는 행동', '핵심 동사', '주어'],
        correctIndex: 0,
        explanation: '형용사 happy가 me의 상태를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd46-d3',
        prompt: 'clean the room은?',
        sentence: 'She made me clean the room.',
        options: ['me가 하는 행동', 'She의 상태', 'room의 상태', '과거시제'],
        correctIndex: 0,
        explanation: '목적어 me가 하게 된 행동입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '사역동사는 주어가 목적어의 행동에 영향을 주어 목적어가 어떤 행동을 하게 만드는 관계를 나타냅니다. 문장의 시제와 주어 일치는 앞의 사역동사가 맡고, 목적어가 하게 되는 행동은 동사원형 목적격보어로 나타냅니다.',
    ],
  ),
];

// ─── D-47 사역동사2 ───────────────────────────────────────────────

const d47Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: 'make + O + V',
    definition: '주어가 원인이 되어 O가 V하게 됨. 사람 요구뿐 아니라 사건·환경도 원인입니다. The joke made everyone laugh',
  ),
  GrammarGlossaryEntry(
    term: 'let + O + V',
    definition: 'O가 V하도록 허락하거나 막지 않습니다. My mother let me go out',
  ),
  GrammarGlossaryEntry(
    term: 'have + O + V',
    definition: 'O에게 V라는 일을 시키거나 부탁하거나 맡김입니다. I had him check the computer',
  ),
];

const d47Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      'make / let / have가 모두 목적어 + 동사원형 구조를 만들 수 있지만, 주어가 목적어의 행동에 관여하는 방식은 서로 다름을 이해합니다.',
      'make는 목적어가 행동하게 되는 원인·압력, let은 허락·허용, have는 지시·부탁·역할 부여의 관계를 나타내는 대표적인 차이를 읽습니다.',
      '같은 상황을 make / let / have로 바꾸었을 때 의미가 어떻게 달라지는지 문맥으로 판단합니다.',
      'make와 have가 일반적인 동사로 쓰일 때와 사역 구조로 쓰일 때를 뒤에 오는 자리로 구분합니다.',
      '시제와 주어 일치는 make / let / have가 담당하고, 목적어가 하는 행동은 동사원형으로 유지됩니다. 목적어가 대명사일 때 목적격을 사용합니다.',
      '한 줄 정리 : make / let / have는 구조는 비슷하지만, 주어가 목적어의 행동에 영향을 주는 방식이 다릅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '사역 구조의 기본 틀은 같습니다. 주어가 사역동사로 목적어에 영향을 주고, 목적어 뒤의 동사원형이 그 목적어가 하게 되는 행동을 나타냅니다.',
      'make: <<The teacher made us stay.>>  →  원인이 되거나 압력을 주어 하게 만들다.',
      'let: <<The teacher let us leave.>>  →  하도록 허락하거나 막지 않다.',
      'have: <<The teacher had us read the passage.>>  →  시키거나 부탁하거나 역할을 맡기다.',
      '세 문장 모두 us가 목적어이고 stay / leave / read가 us가 하는 행동입니다. 차이는 앞의 make / let / have가 그 행동에 어떤 관계를 만드는지에 있습니다.',
      '한 줄 정리 : 같은 O + 동사원형이라도 make / let / have가 만드는 관계를 읽어야 합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. make · 원인이 되어 행동하게 만들다',
    paragraphs: [
      'make의 사역 구조는 주어가 원인이 되어 목적어가 어떤 행동을 하게 되는 관계를 나타냅니다. 반드시 사람이 의도적으로 시켜야만 하는 것은 아닙니다.',
      '<<The teacher made us stay after school.>>  →  선생님의 요구나 압력 때문에 us가 stay하게 됩니다.',
      '<<My parents made me apologize.>>  →  부모님의 요구로 me가 apologize합니다.',
      '<<The joke made everyone laugh.>>  →  농담이 원인이 되어 everyone이 laugh합니다. 누군가가 명령한 상황은 아닙니다.',
      '<<The cold wind made me shiver.>>  →  찬 바람이 원인이 되어 me가 shiver합니다.',
      '한 줄 정리 : make + O + V = 주어가 원인이 되어 O가 V하게 됩니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd47-a1',
        prompt: 'make의 관계로 가장 알맞은 것은?',
        sentence: 'The joke made everyone laugh.',
        options: [
          '농담이 everyone의 웃음을 허락해 준 관계이다',
          '농담이 원인이 되어 everyone이 웃게 되었다',
          'everyone에게 웃는 일을 역할로 맡긴 관계이다',
          'everyone이 그 농담을 직접 만들어 낸 관계이다',
        ],
        correctIndex: 1,
        explanation: '사건이나 사물도 make의 원인이 될 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. let · 하도록 허락하거나 막지 않다',
    paragraphs: [
      'let은 목적어가 하려는 행동을 허락하거나, 그 행동을 막지 않고 가능하게 두는 관계를 나타냅니다. make처럼 행동을 밀어붙이는 이미지와는 방향이 다릅니다.',
      '<<My mother let me go out.>>  →  me가 go out할 수 있도록 허락했습니다.',
      '<<The teacher let us use a dictionary.>>  →  us가 use할 수 있도록 막지 않았습니다.',
      '<<Let me explain.>>  →  상대에게 자신의 explain 행동을 허락해 달라고 하는 자주 쓰이는 표현입니다.',
      '<<Do not let the dog run outside.>>  →  let을 부정하면 목적어가 그 행동을 하지 못하도록 막는 의미가 됩니다.',
      '한 줄 정리 : let + O + V = O가 V하도록 허락하거나 막지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd47-a2',
        prompt: 'let은?',
        sentence: 'My mother let me go out.',
        options: ['밖에 나가도록 허락했다', '강제로 밖에 나가게 했다', '밖에 나가는 일을 업무로 맡겼다', '밖에 나간 일을 기억했다'],
        correctIndex: 0,
        explanation: 'let은 허락·허용의 관계입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. have · 시키다, 부탁하다, 맡기다',
    paragraphs: [
      'have의 사역 구조는 주어가 목적어에게 어떤 일을 하도록 지시하거나 부탁하거나 역할을 맡기는 관계를 나타냅니다.',
      '<<I had him check the computer.>>  →  him에게 check라는 일을 맡기거나 지시했습니다.',
      '<<The teacher had us read the passage aloud.>>  →  수업에서 us에게 read라는 일을 하도록 지시했습니다.',
      '<<She had her assistant send the email.>>  →  assistant에게 send라는 업무를 맡겼습니다.',
      'have는 make처럼 강한 압력을 반드시 뜻하지 않고, let처럼 단순히 허락하는 것도 아닙니다. 주어가 일을 정하고 목적어가 그 일을 수행하도록 마련하는 이미지가 중심입니다.',
      '한 줄 정리 : have + O + V = 주어가 O에게 V라는 일을 시키거나 부탁하거나 맡깁니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd47-a3',
        prompt: 'have는?',
        sentence: 'I had him check the computer.',
        options: ['컴퓨터를 소유했다', 'him에게 확인하는 일을 시키거나 맡겼다', 'him이 확인하는 것을 금지했다', 'him을 컴퓨터처럼 만들었다'],
        correctIndex: 1,
        explanation: 'have + O + V는 O에게 V라는 일을 하도록 지시·부탁·배정하는 관계입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 같은 상황에서 make / let / have를 비교하기',
    paragraphs: [
      '세 동사는 같은 O + 동사원형 구조를 사용해도 상황의 관계를 다르게 만듭니다.',
      '<<The coach made him run.>>  →  원인·압력. 코치는 그를 뛰게 했다.',
      '<<The coach let him run.>>  →  허락. 코치는 그가 뛰도록 허락했다.',
      '<<The coach had him run.>>  →  지시·훈련 과제 부여. 코치는 그에게 뛰게 했다 / 뛰라고 시켰다.',
      '한국어로 세 문장이 모두 “~하게 했다”처럼 번역될 수 있기 때문에 번역만으로는 차이가 흐려질 수 있습니다. 영어에서는 주어가 목적어의 행동에 관여하는 방식이 핵심입니다.',
      '한 줄 정리 : make = 원인·압력 / let = 허락 / have = 지시·부탁·역할 부여.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd47-b1',
        prompt: '의미에 가장 가까운 것은?',
        sentence: 'She made me stay.',
        options: ['내가 남는 것을 허락했다', '내가 남도록 원인·압력을 주었다', '나에게 남아 있는 차를 주었다', '내가 남는 것을 막았다'],
        correctIndex: 1,
        explanation: 'make는 목적어가 행동하게 되는 원인·압력을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd47-b2',
        prompt: '의미에 가장 가까운 것은?',
        sentence: 'She let me stay.',
        options: ['내가 남는 것을 허락했다', '반드시 남도록 강제했다', '남는 일을 업무로 배정했다', '내가 그녀를 남게 했다'],
        correctIndex: 0,
        explanation: 'let은 허락의 관계입니다.',
      ),
      GrammarMcProblem(
        id: 'd47-b3',
        prompt: '의미에 가장 가까운 것은?',
        sentence: 'She had me stay.',
        options: ['나에게 남아 있으라고 지시하거나 요청했다', '내가 남는 것을 단지 허락했다', '내가 그녀를 남게 했다', 'stay가 과거형이다'],
        correctIndex: 0,
        explanation: 'have는 지시·부탁·역할 부여의 관계가 중심입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 일반적인 쓰임과 사역 구조를 뒤 자리로 구분하기',
    paragraphs: [
      '같은 단어라도 항상 사역동사로 쓰이는 것은 아닙니다. 번역보다 뒤에 어떤 자리가 이어지는지 먼저 봅니다.',
      'make: <<She made a cake.>> 만들다. <<The news made me sad.>> 상태. <<She made me wait.>> 행동하게 하다.',
      'have: <<I have a car.>> 소유. <<We had lunch at noon.>> 식사. <<I had him wash the car.>> 시키다.',
      'let은 기본 의미 자체가 “허락하다, ~하게 두다”이므로 목적어 + 동사원형 구조와 매우 자연스럽게 연결됩니다. <<Let me use your phone.>>',
      '한 줄 정리 : 동사의 뜻만 보지 말고, 뒤에 O만 오는지 / O + 상태가 오는지 / O + 동사원형이 오는지 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd47-c1',
        prompt: 'make는?',
        sentence: 'She made a cake.',
        options: ['케이크를 만들다', '케이크가 행동하게 하다', '목적어 + 동사원형 사역 구조', '허락하다'],
        correctIndex: 0,
        explanation: '뒤에 a cake라는 목적어만 오는 일반적인 make입니다.',
      ),
      GrammarMcProblem(
        id: 'd47-c2',
        prompt: 'have는?',
        sentence: 'I have a car.',
        options: ['소유 관계', '사역 관계', '허락 관계', '목적격보어 관계'],
        correctIndex: 0,
        explanation: 'car를 소유한다는 일반적인 have입니다.',
      ),
      GrammarMcProblem(
        id: 'd47-c3',
        prompt: '사역 구조를 만드는 부분은?',
        sentence: 'I had him wash the car.',
        options: ['had + him + wash', 'wash + the car만', 'I + car', 'him + the car만'],
        correctIndex: 0,
        explanation: 'had가 핵심 동사, him이 목적어, wash가 목적격보어입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 형태는 달라져도 뒤의 동사원형은 유지됩니다',
    paragraphs: [
      '사역 구조에서 시제와 주어 일치는 앞의 사역동사가 담당합니다. 목적어 뒤의 행동은 동사원형으로 유지됩니다.',
      '<<She makes me wait.>> / <<She made me wait.>>  →  wait 그대로.',
      '<<He lets me use it.>> / <<He let me use it.>>  →  use 그대로. let은 현재형과 과거형의 모양이 같습니다.',
      '<<She has him check it.>> / <<She had him check it.>>  →  check 그대로.',
      '특히 let은 원형·현재형·과거형이 모두 let이므로 형태만 보고 시제를 정할 수 없습니다. yesterday, every day 같은 시간 표현이나 문맥을 함께 확인합니다.',
      '한 줄 정리 : 시제·주어 일치는 make / let / have가 담당하고, O가 하는 행동은 동사원형으로 둡니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 목적어 자리이므로 목적격을 사용합니다',
    paragraphs: [
      '사역동사 뒤의 사람은 문장 전체에서 목적어 자리입니다. 따라서 대명사를 쓸 때는 me / him / her / us / them을 사용합니다.',
      '<<She made me wait.>>  <<I let him go.>>  <<We had her check it.>>',
      '<<The teacher made us read.>>  <<She let them play.>>',
      '목적격이지만 안쪽 행동 관계에서는 그 목적어가 뒤 동사의 의미상 주체가 됩니다. <<She let him go.>>에서 him은 let의 목적어이면서 go하는 사람입니다.',
      '한 줄 정리 : 바깥에서는 목적어이므로 목적격, 안쪽에서는 뒤 행동의 의미상 주체입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① 문장의 핵심 사역동사가 make / let / have 중 무엇인지 찾습니다.',
      '② 목적어가 누구인지 확인합니다. 대명사라면 목적격 형태인지 봅니다.',
      '③ 목적어 뒤의 동사원형을 찾아 “O가 V한다”는 안쪽 행동 관계를 만듭니다.',
      '④ 주어가 그 행동을 일으키는 원인인지(make), 허락하는지(let), 지시·부탁·역할을 주는지(have) 판단합니다.',
      '⑤ 시제와 주어 일치는 앞의 사역동사에서 확인하고, 번역 하나에 맞추기보다 전체 상황에서 가장 자연스러운 관계를 선택합니다.',
      '한 줄 정리 : 핵심 동사 → 목적어 → O가 하는 행동 → 주어의 관여 방식 순서로 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 형태와 목적격',
    paragraphs: [
      '앞에서 본 자리를 한 번에 확인해 봅시다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd47-d1',
        prompt: '자연스러운 문장은?',
        sentence: '기다리게 하다',
        options: ['She made he wait.', 'She made him wait.', 'She made him waits.', 'She made him waited.'],
        correctIndex: 1,
        explanation: '사역동사 뒤는 목적어 자리이므로 him, 뒤 행동은 동사원형 wait입니다.',
      ),
      GrammarMcProblem(
        id: 'd47-d2',
        prompt: '3인칭 단수 형태가 나타나는 곳은?',
        sentence: 'She has him check it.',
        options: ['has', 'him', 'check', 'it'],
        correctIndex: 0,
        explanation: '주어 일치는 핵심 동사 has가 담당합니다.',
      ),
      GrammarMcProblem(
        id: 'd47-d3',
        prompt: '과거를 판단하는 데 가장 도움이 되는 것은?',
        sentence: 'He let me use it yesterday.',
        options: ['let의 -ed', 'yesterday와 문맥', 'use의 과거형', 'me의 형태'],
        correctIndex: 1,
        explanation: 'let은 현재형과 과거형의 모양이 같으므로 문맥과 시간 표현을 봅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      'make / let / have는 모두 목적어 뒤에 동사원형을 붙여 “O가 V한다”는 행동 관계를 만들 수 있습니다. make는 그 행동의 원인이 되거나 압력을 주고, let은 행동을 허락하며, have는 일을 시키거나 부탁하거나 맡깁니다. 같은 구조라도 주어가 행동에 관여하는 방식이 다릅니다.',
    ],
  ),
];

// ─── D-48 사역동사3 ───────────────────────────────────────────────

const d48Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: 'get + O + to V',
    definition: 'O가 V하도록 만들거나 설득·유도합니다. I got him to help me',
  ),
  GrammarGlossaryEntry(
    term: 'have/get + O + p.p.',
    definition: 'O가 뒤 행동을 받는 대상입니다. I had my hair cut / I got my phone repaired',
  ),
  GrammarGlossaryEntry(
    term: 'be made to V',
    definition: 'make + O + V의 수동형입니다. He was made to wait',
  ),
];

const d48Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      'make / let / have + 목적어 + 동사원형에서 배운 사역 관계가 다른 형태로도 확장될 수 있음을 이해합니다.',
      'get + 목적어 + to부정사가 목적어가 행동하도록 만들거나 설득·유도하는 관계임을 이해합니다.',
      'help + 목적어 + (to) 동사원형에서 to가 있거나 없어도 목적어가 뒤 행동의 의미상 주어라는 관계는 같음을 이해합니다.',
      'have / get + 목적어 + 과거분사에서는 목적어가 뒤 행동을 하는 쪽이 아니라, 그 행동을 받는 쪽임을 이해합니다.',
      'make의 능동 사역 구조가 수동태가 되면 동사원형 대신 to부정사가 쓰인다는 문법적 변화를 확인합니다.',
      '한 줄 정리 : 사역 구조를 볼 때 가장 먼저 확인할 것은 목적어가 뒤 행동의 주체인지, 대상인지입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '사역동사1·2에서는 목적어가 직접 행동하는 구조를 중심으로 보았습니다. <<I made him clean the room.>>에서는 him이 clean의 행동 주체입니다.',
      '<<I made him repair the computer.>>  →  him → repair. 목적어가 뒤 행동을 직접 합니다.',
      '<<I had the computer repaired.>>  →  the computer는 repair를 하는 것이 아니라 수리를 받습니다.',
      '두 문장은 모두 주어가 어떤 일이 이루어지도록 관여하지만, 목적어와 뒤 동사의 관계가 반대입니다.',
      '한 줄 정리 : 목적어가 V합니다 → 능동 관계 / 목적어가 V되는 일을 받는다 → 수동·결과 관계.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. get + 목적어 + to V · 목적어가 행동하도록 만들다',
    paragraphs: [
      'get + 목적어 + to V 구조에서는 목적어가 어떤 행동을 하도록 만들거나 설득·유도하는 관계를 나타낼 수 있습니다.',
      '<<I got him to help me.>>  →  him이 help의 행동 주체입니다.',
      '<<She got her brother to carry the box.>>  →  her brother → carry the box.',
      'make + O + 동사원형과 비교하면 get은 목적어를 설득하거나 유도해서 행동하게 만드는 이미지가 자주 나타납니다. 형태도 다릅니다. make의 능동은 동사원형, get 뒤에서는 to부정사입니다.',
      '한 줄 정리 : get + O + to V = O가 V하도록 만들거나 유도합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd48-a1',
        prompt: '실제 help하는 사람은?',
        sentence: 'I got him to help me.',
        options: ['I', 'him', 'me', 'get'],
        correctIndex: 1,
        explanation: 'him이 help의 의미상 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd48-a2',
        prompt: 'get 사역 구조로 알맞은 것은?',
        sentence: 'I got him to help me.',
        options: ['get + O + V', 'get + O + to V', 'get + O + V-ing만', 'get + to + O + V'],
        correctIndex: 1,
        explanation: '목적어가 행동하게 하는 get은 get + O + to V를 사용합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. help + 목적어 + (to) V · 행동을 돕다',
    paragraphs: [
      'help는 목적어가 어떤 행동을 하는 것을 돕는 관계를 나타냅니다. 뒤 동사는 동사원형도 가능하고 to부정사도 가능합니다.',
      '<<She helped me carry the box.>> / <<She helped me to carry the box.>>  →  to가 있어도 기본 관계는 같습니다. me → carry.',
      '<<This app helps students understand grammar.>>  →  students → understand grammar.',
      'help 뒤에서 to를 쓰느냐 생략하느냐는 기본 의미를 크게 바꾸지 않습니다. 중요한 것은 목적어가 뒤 행동의 의미상 주어라는 점입니다.',
      '한 줄 정리 : help + O + (to) V에서는 to의 유무보다 O가 V하는 관계가 핵심입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd48-a3',
        prompt: '두 문장에 대한 설명으로 알맞은 것은?',
        sentence: 'She helped me carry the box. / She helped me to carry the box.',
        options: ['둘 다 가능하며 기본 관계는 같다', '동사원형만 쓴 첫 문장만 올바른 구조이다', 'to가 있는 둘째 문장만 올바른 구조이다', '두 문장은 행동을 하는 주어가 서로 다르다'],
        correctIndex: 0,
        explanation: 'help 뒤에서는 목적어 + 동사원형과 목적어 + to V가 모두 가능합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. have / get + 목적어 + p.p. · 목적어가 행동을 받다',
    paragraphs: [
      'have와 get은 목적어 뒤에 과거분사를 둘 수도 있습니다. 이때는 목적어가 뒤 행동을 직접 하는 것이 아니라, 그 행동을 받는 쪽에 놓입니다.',
      '<<I had my hair cut.>>  →  my hair는 cut하는 주체가 아니라 잘리는 대상입니다.',
      '<<I got my phone repaired.>>  →  my phone은 repair를 하는 것이 아니라 수리를 받습니다.',
      '<<I had him repair the bike.>>  →  him이 V함. <<I had the bike repaired.>>  →  the bike가 V되는 일을 받음.',
      '한 줄 정리 : 동사원형/to V이면 목적어가 행동하는 쪽, p.p.이면 목적어가 그 행동을 받는 쪽인지 먼저 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd48-b1',
        prompt: 'cut의 행동을 받는 대상은?',
        sentence: 'I had my hair cut.',
        options: ['I', 'my hair', 'had', '생략된 사람만'],
        correctIndex: 1,
        explanation: 'my hair가 잘리는 대상입니다.',
      ),
      GrammarMcProblem(
        id: 'd48-b2',
        prompt: '의미로 가장 가까운 것은?',
        sentence: 'I got my phone repaired.',
        options: ['내가 휴대전화를 직접 수리했다', '휴대전화가 나를 수리했다', '나는 휴대전화를 수리받았다', '나는 휴대전화에게 수리하라고 말했다'],
        correctIndex: 2,
        explanation: 'my phone이 repair되는 대상입니다.',
      ),
      GrammarMcProblem(
        id: 'd48-c1',
        prompt: 'him은?',
        sentence: 'I had him repair the bike.',
        options: ['repair의 행동 주체', 'repair되는 대상', '과거분사', '전치사 목적어'],
        correctIndex: 0,
        explanation: 'him → repair 관계입니다.',
      ),
      GrammarMcProblem(
        id: 'd48-c2',
        prompt: 'the bike는?',
        sentence: 'I had the bike repaired.',
        options: ['repair의 행동 주체', 'repair되는 대상', '핵심 동사', '사역동사'],
        correctIndex: 1,
        explanation: 'the bike가 수리되는 대상입니다.',
      ),
      GrammarMcProblem(
        id: 'd48-c3',
        prompt: '목적어가 뒤 행동을 받는 구조는?',
        sentence: '구조를 고르세요.',
        options: ['get him to repair it', 'help him repair it', 'have him repair it', 'get it repaired'],
        correctIndex: 3,
        explanation: 'it이 repair되는 대상입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. have / get + O + p.p.가 항상 “부탁해서 받다”만 뜻하지는 않습니다',
    paragraphs: [
      'have/get + O + p.p.는 서비스를 맡기는 상황에서 매우 자주 쓰이지만, 문맥에 따라 원하지 않은 일을 겪었다는 뜻도 나타낼 수 있습니다.',
      '<<I had my car repaired yesterday.>>  →  의도적으로 수리를 맡긴 상황입니다.',
      '<<He had his wallet stolen.>>  →  원해서 시킨 일이 아니라 좋지 않은 일을 겪은 상황입니다.',
      '<<She got her bag stolen on the train.>>  →  get + O + p.p.도 문맥에 따라 겪은 일을 나타낼 수 있습니다.',
      '공통점은 목적어가 과거분사가 나타내는 행동·변화의 대상이라는 것입니다. 의도적으로 일을 맡겼는지, 우연히 겪었는지는 문맥으로 판단합니다.',
      '한 줄 정리 : have/get + O + p.p.의 공통 핵심은 O가 p.p.의 대상이라는 점입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd48-b3',
        prompt: '설명으로 알맞은 것은?',
        sentence: 'He had his wallet stolen.',
        options: ['반드시 도둑에게 훔쳐 달라고 부탁했다', '지갑을 도난당한 일을 겪었다', '그가 직접 지갑을 훔쳤다', 'wallet이 steal의 주체다'],
        correctIndex: 1,
        explanation: 'have + O + p.p.는 원하지 않은 일을 겪은 의미도 가능합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. make의 수동태 · 동사원형이 to부정사로 바뀌는 구조',
    paragraphs: [
      '능동: <<The teacher made us stay after school.>>  →  made + us + stay',
      '수동: <<We were made to stay after school.>>  →  were made + to stay. 능동문의 목적어 us가 수동문의 주어가 됩니다.',
      '중요한 변화는 동사원형 stay가 수동 구조에서는 to stay가 된다는 점입니다. make의 능동 사역은 bare infinitive, make의 수동은 to부정사입니다.',
      '<<They made him wait.>>  →  <<He was made to wait.>>',
      '한 줄 정리 : make + O + V의 수동형은 O + be made + to V.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. let과 have는 make처럼 그대로 수동태로 바꾸지 않습니다',
    paragraphs: [
      '사역동사라고 해서 모든 동사가 같은 방식으로 수동태가 되는 것은 아닙니다.',
      '<<They let me leave early.>>  →  능동에서 let + O + 동사원형.',
      '<<I was allowed to leave early.>>  →  수동 의미에서는 보통 be allowed to V를 사용합니다.',
      'I was let to leave early 같은 형태는 일반적인 학습 문장으로 쓰지 않습니다. I had him repair the bike를 He was had to repair the bike처럼 바꾸지도 않습니다.',
      '한 줄 정리 : make는 be made to V, let의 수동 의미는 보통 be allowed to V로 표현합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① 핵심 동사가 make / let / have / get / help 중 무엇인지 찾습니다.',
      '② 목적어가 누구 또는 무엇인지 확인합니다.',
      '③ 목적어 뒤가 동사원형, to V, p.p. 중 어떤 형태인지 봅니다.',
      '④ 목적어가 뒤 행동을 직접 하는 주체인지, 그 행동을 받는 대상인지 판단합니다.',
      '⑤ get + O + to V라면 설득·유도인지, have/get + O + p.p.라면 서비스를 받거나 일을 겪는지, make 수동이면 be made to V인지 확인합니다.',
      '한 줄 정리 : 동사 → 목적어 → 뒤 형태 → 목적어와 행동의 관계 → 문맥의 순서로 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · make의 수동태',
    paragraphs: [
      '앞에서 본 관계를 한 번에 확인해 봅시다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd48-d1',
        prompt: '자연스러운 수동태는?',
        sentence: 'They made him wait.',
        options: ['He was made wait.', 'He was made to wait.', 'He made to wait.', 'He was made waiting.'],
        correctIndex: 1,
        explanation: 'make의 수동 구조에서는 to부정사를 사용합니다.',
      ),
      GrammarMcProblem(
        id: 'd48-d2',
        prompt: 'stay의 형태는?',
        sentence: 'The teacher made us stay.',
        options: ['동사원형', 'to부정사', '과거분사', '동명사'],
        correctIndex: 0,
        explanation: '능동 사역 make 뒤에서는 목적어 + 동사원형입니다.',
      ),
      GrammarMcProblem(
        id: 'd48-d3',
        prompt: '수동 의미로 자연스러운 표현은?',
        sentence: 'They let me leave early.',
        options: [
          'I was let to leave early.',
          'I was allowed to leave early.',
          'I was let leave early.',
          'I was allowed leave early.',
        ],
        correctIndex: 1,
        explanation: 'let의 수동 의미는 보통 be allowed to V로 표현합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '사역 구조는 모두 같은 공식이 아닙니다. get + O + to V와 help + O + (to) V에서는 목적어가 뒤 행동의 주체이고, have/get + O + p.p.에서는 목적어가 그 행동을 받는 대상입니다. make가 수동태가 되면 be made + to V 구조를 사용합니다.',
    ],
  ),
];

// ─── D-48B 사역동사4 ──────────────────────────────────────────────

const d48bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '능동 관계',
    definition: '목적어 뒤가 V / to V이면 O가 그 행동의 의미상 주체입니다. I made him clean the room',
  ),
  GrammarGlossaryEntry(
    term: '수동·결과 관계',
    definition: '목적어 뒤가 p.p.이면 O가 그 행동을 받는 대상입니다. I had the room cleaned',
  ),
  GrammarGlossaryEntry(
    term: '관여 방식',
    definition: 'make 원인·압력 / let 허락 / have 지시·맡김 / get 설득·유도 / help 도움입니다.',
  ),
];

const d48bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      'make / let / have / get / help의 사역 구조를 하나의 공통 원리로 정리합니다.',
      '목적어 뒤의 형태가 동사원형, to부정사, 과거분사 중 무엇인지 보고 목적어와 뒤 행동의 관계를 판단합니다.',
      '목적어가 뒤 행동의 의미상 주체인지, 그 행동을 받는 대상인지 구분합니다.',
      'make / let / have의 의미 차이와 get / help의 확장 구조를 문맥 속에서 비교합니다.',
      'have / get + O + p.p.와 make의 수동태를 능동 사역 구조와 연결해 이해하고, 공식 목록보다 핵심 동사 → 목적어 → 뒤 형태 → 행동 관계의 순서로 판단합니다.',
      '한 줄 정리 : 사역 구조의 핵심은 “주어가 목적어의 행동·상태에 어떤 방식으로 관여하는가”입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '사역동사는 모양이 하나가 아닙니다. 어떤 문장에서는 목적어가 직접 행동하고, 어떤 문장에서는 목적어가 행동을 받습니다.',
      '<<I made him clean the room.>>  →  him이 clean의 행동 주체입니다.',
      '<<I had the room cleaned.>>  →  the room은 clean의 행동 주체가 아니라 청소되는 대상입니다.',
      '두 문장 모두 주어가 어떤 일이 이루어지도록 관여하지만, 목적어와 뒤 동사의 관계는 반대입니다.',
      '한 줄 정리 : O가 V합니다면 능동 관계, O가 p.p.의 행동을 받는다면 수동·결과 관계입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 사역동사 전체 지도',
    paragraphs: [
      'make + O + V: 주어가 원인이 되어 O가 V함. 하게 만들다.',
      'let + O + V: 주어가 O의 V를 허락함. 하게 두다.',
      'have + O + V: 주어가 O에게 V를 시키거나 맡김. get + O + to V: 설득·유도. help + O + (to) V: 돕다.',
      'have/get + O + p.p.: O가 p.p.의 행동을 받음. ~되게 하다 / ~받다.',
      '가장 먼저 볼 것은 사역동사의 이름이 아니라 목적어와 뒤 동사의 관계입니다. V/to V가 오면 목적어가 행동하는 쪽인지, p.p.가 오면 목적어가 행동을 받는 쪽인지 확인합니다.',
      '한 줄 정리 : 형태를 먼저 분류하고, 그다음 주어가 목적어의 행동에 어떤 방식으로 관여하는지 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 목적어 + V / to V · 목적어가 행동하는 구조',
    paragraphs: [
      '동사원형이나 to부정사가 목적어 뒤에 올 때는 목적어가 그 행동의 의미상 주체가 되는 경우가 중심입니다.',
      '<<She made me apologize.>>  →  me → apologize. <<My parents let me stay out late.>>  →  me → stay.',
      '<<I had him check the report.>> / <<I got him to check the report.>>  →  him → check. 형태만 to가 다릅니다.',
      '<<She helped me (to) carry the box.>>  →  me → carry. to의 유무와 관계없이 안쪽 관계는 같습니다.',
      '한 줄 정리 : O + V / to V에서는 먼저 “O가 V합니다”는 안쪽 행동 관계를 만듭니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd48b-a1',
        prompt: 'him과 clean의 관계는?',
        sentence: 'I made him clean the room.',
        options: ['him이 clean한다', 'him이 clean되는 대상이다', 'clean이 him을 꾸미는 형용사이다', '둘은 관계가 없다'],
        correctIndex: 0,
        explanation: 'him이 clean의 의미상 주체입니다.',
      ),
      GrammarMcProblem(
        id: 'd48b-a3',
        prompt: 'get + O + to V의 대표 관계로 알맞은 것은?',
        sentence: 'I got him to check the report.',
        options: ['O가 V하도록 설득·유도함', 'O가 V되는 일을 받음', 'O가 V하는 것을 허락만 함', 'O가 이미 V했다'],
        correctIndex: 0,
        explanation: 'get은 O가 행동하도록 만들거나 유도하는 관계를 자주 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd48b-a4',
        prompt: 'help + O + (to) V에 대한 설명으로 알맞은 것은?',
        sentence: 'She helped me carry the box.',
        options: [
          'help 뒤에서는 to가 빠지면 문장이 성립하지 않는다',
          'help 뒤에서는 to를 쓰면 오히려 틀린 문장이 된다',
          'to의 유무 모두 가능하며 O가 V하는 관계가 핵심',
          'O는 행동을 하는 쪽이 아니라 V의 대상일 뿐이다',
        ],
        correctIndex: 2,
        explanation: 'help에서는 동사원형과 to부정사가 모두 가능합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. make / let / have / get / help · 같은 행동, 다른 관여 방식',
    paragraphs: [
      '같은 목적어와 같은 행동을 두고도 앞의 동사가 달라지면 주어의 관여 방식이 달라집니다.',
      '<<The teacher made him stay.>> 원인·압력. <<The teacher let him stay.>> 허락.',
      '<<The teacher had him stay.>> 지시·역할 부여. <<The teacher got him to stay.>> 설득·유도.',
      '<<The teacher helped him (to) stay calm.>> 행동·상태 유지를 도움.',
      '한국어로는 여러 문장이 “~하게 했다”처럼 비슷하게 번역될 수 있습니다. 번역 하나만 보고 고르기보다 “원인인가, 허락인가, 지시인가, 설득인가, 도움인가?”를 문맥에서 판단합니다.',
      '한 줄 정리 : make = 원인 / let = 허락 / have = 지시·맡김 / get = 설득·유도 / help = 도움.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd48b-b1',
        prompt: 'make의 핵심 이미지는?',
        sentence: 'The noise made the baby cry.',
        options: ['허락', '원인', '도움', '소유'],
        correctIndex: 1,
        explanation: '소음이 아기가 울게 된 원인입니다.',
      ),
      GrammarMcProblem(
        id: 'd48b-b2',
        prompt: 'let은?',
        sentence: 'My parents let me go out.',
        options: ['허락', '강한 압력', '서비스 의뢰', '결과 상태'],
        correctIndex: 0,
        explanation: '나가는 행동을 허락합니다.',
      ),
      GrammarMcProblem(
        id: 'd48b-b3',
        prompt: 'have는?',
        sentence: 'I had him check the report.',
        options: ['소유', '지시·부탁·역할 부여', '허락', '결과 수동'],
        correctIndex: 1,
        explanation: '그에게 확인하는 일을 맡긴 관계입니다.',
      ),
      GrammarMcProblem(
        id: 'd48b-b4',
        prompt: 'get은?',
        sentence: 'I got him to join the team.',
        options: ['설득·유도', '소유', '수동태', '허락만 함'],
        correctIndex: 0,
        explanation: '그가 팀에 들어오도록 이끈 관계입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 목적어 + p.p. · 목적어가 행동을 받는 구조',
    paragraphs: [
      'have / get 뒤에 목적어 + 과거분사가 오면 목적어가 직접 행동하는 쪽이 아니라, 그 행동을 받는 대상이 됩니다.',
      '<<I had my hair cut.>>  →  my hair는 cut되는 대상. <<We got the computer repaired.>>  →  the computer는 repair되는 대상.',
      '<<He had his wallet stolen.>>  →  원하지 않은 일을 겪은 상황. wallet이 steal되는 대상입니다.',
      '<<I had him wash the car.>> 사람이 행동의 주체. <<I had the car washed.>> 사물이 행동의 대상.',
      '한 줄 정리 : 사람 + V/to V는 사람이 행동하는 관계, 사물 + p.p.는 사물이 행동을 받는 관계가 대표적입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd48b-a2',
        prompt: 'the room의 역할은?',
        sentence: 'I had the room cleaned.',
        options: ['clean의 행동 주체', 'clean의 행동을 받는 대상', 'have의 주어', '동사원형'],
        correctIndex: 1,
        explanation: 'the room은 청소되는 대상입니다.',
      ),
      GrammarMcProblem(
        id: 'd48b-c1',
        prompt: '뜻으로 가장 가까운 것은?',
        sentence: 'I got my phone repaired.',
        options: ['내가 직접 휴대폰을 수리했다', '휴대폰을 수리받았다', '휴대폰이 나를 수리했다', '누군가에게 수리하라고 허락했다'],
        correctIndex: 1,
        explanation: 'my phone은 repair되는 대상입니다.',
      ),
      GrammarMcProblem(
        id: 'd48b-c2',
        prompt: '설명으로 알맞은 것은?',
        sentence: 'He had his wallet stolen.',
        options: ['지갑에게 훔치라고 시켰다', '지갑이 훔쳤다', '지갑을 도난당하는 일을 겪었다', '지갑을 직접 훔쳤다'],
        correctIndex: 2,
        explanation: 'wallet은 steal의 대상이며 원하지 않은 일을 겪은 의미입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 능동과 수동 · make는 수동에서 to V',
    paragraphs: [
      '<<They made us wait outside.>>  →  능동 make + O + V.',
      '<<We were made to wait outside.>>  →  수동 be made + to V. 능동문의 목적어가 수동문의 주어가 됩니다.',
      '이 변화는 모든 사역동사에 똑같이 적용되는 공식이 아닙니다.',
      '<<They let us leave early.>>  →  <<We were allowed to leave early.>>  let의 수동 의미는 보통 be allowed to V입니다.',
      '한 줄 정리 : make의 수동은 be made to V, let의 수동 의미는 보통 be allowed to V로 표현합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd48b-c3',
        prompt: '자연스러운 수동형은?',
        sentence: 'They made him wait.',
        options: ['He was made wait.', 'He was made to wait.', 'He was made waiting.', 'He was let to wait.'],
        correctIndex: 1,
        explanation: 'make의 수동 구조에서는 to V를 씁니다.',
      ),
      GrammarMcProblem(
        id: 'd48b-c4',
        prompt: '수동 의미를 자연스럽게 나타낸 것은?',
        sentence: 'They let us leave early.',
        options: [
          'We were let to leave early.',
          'We were allowed to leave early.',
          'We were had leave early.',
          'We were made leave early.',
        ],
        correctIndex: 1,
        explanation: 'let의 수동 의미는 보통 be allowed to V로 표현합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 일반 동사인지 사역 구조인지 뒤 자리를 확인합니다',
    paragraphs: [
      'make, have, get, help는 일반적인 뜻으로도 매우 자주 쓰입니다. 단어 하나만 보고 사역동사라고 판단하지 않습니다.',
      '<<She made a cake.>> 만들다. <<The news made me sad.>> 상태. <<The news made me cry.>> 행동하게 함.',
      '<<I have a car.>> 소유. <<I had him wash the car.>> 맡김. <<I got a new phone.>> 얻다. <<I got him to help me.>> 유도.',
      '시제와 주어 일치는 앞의 사역동사가 담당합니다. <<She makes me laugh.>> / <<She made me laugh.>> 대명사 목적어는 me / him / her / us / them입니다.',
      '한 줄 정리 : 동사의 이름보다 뒤 구조를 먼저 봅니다: O만 있는가, O + 상태인가, O + V/to V/p.p.인가?',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① 문장의 핵심 동사를 찾습니다. → make / let / have / get / help 중 무엇인지 봅니다.',
      '② 목적어를 찾고, ③ 목적어 뒤가 동사원형 / to V / p.p. 중 무엇인지 봅니다.',
      '④ 목적어가 뒤 행동을 직접 하는지, 그 행동을 받는지 판단합니다.',
      '⑤ 목적어가 행동한다면 주어의 관여 방식이 원인·허락·지시·설득·도움 중 무엇인지 봅니다.',
      '⑥ p.p.라면 서비스를 받는 상황인지 원하지 않은 일을 겪는 상황인지, make 수동이면 be made to V인지 확인합니다.',
      '한 줄 정리 : 핵심 동사 → 목적어 → 뒤 형태 → O와 행동의 관계 → 주어의 관여 방식 순서로 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 전체 판단',
    paragraphs: [
      '앞에서 본 관계를 한 번에 확인해 봅시다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd48b-d1',
        prompt: '목적어가 뒤 행동의 주체인 문장은?',
        sentence: '고르세요.',
        options: [
          'I had the car repaired.',
          'I got my hair cut.',
          'I made him wash the car.',
          'He had his bag stolen.',
        ],
        correctIndex: 2,
        explanation: 'him이 wash하는 사람입니다.',
      ),
      GrammarMcProblem(
        id: 'd48b-d2',
        prompt: '목적어가 뒤 행동의 대상인 문장은?',
        sentence: '고르세요.',
        options: [
          'She let me leave.',
          'I had him call me.',
          'We helped her carry the box.',
          'I got the window fixed.',
        ],
        correctIndex: 3,
        explanation: 'the window가 fix되는 대상입니다.',
      ),
      GrammarMcProblem(
        id: 'd48b-d3',
        prompt: '사역 구조를 판단할 때 가장 먼저 해야 할 일로 가장 적절한 것은?',
        sentence: '판단 순서',
        options: [
          '한국어 번역을 먼저 외운다',
          '목적어 뒤 형태와 O-행동 관계를 확인한다',
          '모든 사역동사를 같은 뜻으로 본다',
          'p.p.를 항상 과거시제로 본다',
        ],
        correctIndex: 1,
        explanation: '형태와 관계를 먼저 보면 의미를 정확히 구분할 수 있습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd48b-d4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '사역동사라면 모두 같은 방식으로 수동태가 된다.',
        correctIsO: false,
        explanation: '동사마다 가능한 수동 구조가 다릅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '사역 구조는 주어가 목적어의 행동이나 상태에 관여하는 문장입니다. 목적어 뒤가 V/to V이면 목적어가 행동하는 쪽인지, p.p.이면 그 행동을 받는 쪽인지 먼저 확인하고, 그다음 make·let·have·get·help가 만드는 원인·허락·지시·설득·도움의 차이를 읽습니다.',
    ],
  ),
];

