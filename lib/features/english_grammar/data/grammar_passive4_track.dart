import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-14C 수동태4 · 조동사가 수동태와 만날 때
/// 원고: Downloads/28_수동태4_내용정리_최종본.docx
/// 맵 unitIndex 28 · IDs: E-GR-B-14C-T / E-GR-B-14C-P

const grammarPassive4Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-14C-T',
    unitIndex: 28,
    kind: GrammarNodeKind.theory,
    titleKo: '28 수동태4',
    subtitleKo: '조동사가 수동태와 만날 때',
    goalKo:
        '조동사는 태도를 더하고 수동태는 대상을 주어로 삼는다는 두 역할을 구분합니다. '
        '조동사 + be + p.p.를 새 공식이 아니라 두 원리가 겹친 결과로 읽습니다. '
        '사물 주어만 보고 수동태라고 하지 않고, 자동사와 타동사 수동을 가릅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-14C-P',
    unitIndex: 28,
    kind: GrammarNodeKind.practice,
    titleKo: '28 연습문제',
    subtitleKo: '조동사 + be + p.p. 작문',
    goalKo: '주어가 대상인지 먼저 판단한 뒤, 조동사 + be + p.p.로 짧은 문장을 세웁니다.',
  ),
];

const b14cGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '조동사 + be + p.p.',
    definition: '태도 층 + 수동. can be repaired, must be finished. 조동사 바로 뒤는 원형입니다. be',
  ),
  GrammarGlossaryEntry(
    term: '가능 can',
    definition: '대상에 그 일이 일어나는 것이 가능합니다. This machine can be repaired',
  ),
  GrammarGlossaryEntry(
    term: '허가·가능성 may',
    definition: '문맥에 따라 허가(사용해도 됨) 또는 가능성(취소될 수도). may be + p.p.입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'must / should',
    definition: 'must는 강한 의무, should는 권고·부드러운 의무. 수동태에서도 세기 차이는 유지됩니다.',
  ),
  GrammarGlossaryEntry(
    term: 'cannot / must not',
    definition: 'cannot be + p.p.는 불가능, must not be + p.p.는 금지. 같은 not이 아닙니다.',
  ),
  GrammarGlossaryEntry(
    term: '자동사 vs 수동',
    definition: 'The door opened는 자동사 변화, The door was opened는 타동사 수동. 사물 주어만으로 가리지 않습니다.',
  ),
];

const b14cTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '조동사가 사건에 태도를 더하고, 수동태가 사건의 대상을 주어로 삼는다는 두 역할을 구분합니다.',
      '조동사 바로 뒤의 첫 동사는 원형이라는 원리와 수동태의 be + p.p.를 연결해 조동사 + be + p.p.를 이해합니다.',
      'can / may / must / should / will이 능동문과 수동문에서도 기본 태도를 유지한다는 점을 확인합니다.',
      'can repair와 can be repaired를 비교하여, be가 자리 채우기가 아니라 주어와 행동의 관계를 바꾸는 핵심임을 이해합니다.',
      '사물이 주어라는 이유만으로 수동태라고 하지 않고, 자동사로 쓰인 동사와 타동사의 수동태를 문맥과 구조로 구분합니다.',
      'cannot be + p.p.와 must not be + p.p.처럼 조동사 부정의 의미 차이를 이해합니다.',
      'by + 행위자는 필요할 때만 붙이며, 영어의 수동 구조를 한국어에서 억지로 수동형으로 옮기지 않습니다.',
      '한 줄 정리 : 조동사는 태도를 더하고 수동태는 대상을 주어로 삼습니다. 둘이 만나면 조동사 + be + p.p.가 됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '수동태3에서는 can be used, must be finished 같은 형태가 어떻게 만들어지는지 구조를 맛보았습니다. 이번에는 그 구조가 실제로 어떤 의미 차이를 만드는지 본격적으로 읽습니다.',
      '특히 “사물이 주어면 수동태” 또는 “한국어로 ~되다라고 번역되면 수동태”처럼 기계적으로 판단하지 않습니다. 먼저 주어가 행동을 하는 쪽인지, 행동의 대상인지, 혹은 동사가 자동사로 쓰였는지를 확인합니다.',
      '핵심 질문 : “주어가 행동하는 쪽인가, 행동의 대상인가?”를 먼저 보고, 그 위에 조동사의 태도를 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 조동사와 수동태는 서로 다른 일을 합니다',
    paragraphs: [
      '<<Workers can repair this machine.>>  →  작업자들은 이 기계를 수리할 수 있습니다.\n'
          '→ can은 “수리할 수 있다”는 가능을 더합니다. machine은 repair의 대상입니다.',
      '<<This machine is repaired by workers.>>  →  이 기계는 작업자들에 의해 수리됩니다.\n'
          '→ 수동태는 기계를 주어로 삼아 대상 쪽에서 사건을 바라봅니다.',
      '<<This machine can be repaired.>>  →  이 기계는 수리할 수 있습니다.\n'
          '→ can = 가능, be repaired = 수동. 두 문법 층이 함께 작동합니다.',
      '한 줄 정리 : 조동사는 태도를, be + p.p.는 수동 관계를 담당합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. be가 빠지면 관계가 달라집니다',
    paragraphs: [
      'be는 수동태 모양을 맞추려고 끼워 넣는 장식이 아닙니다. 조동사 뒤에서 be + p.p.가 있어야 주어가 행동의 대상이라는 관계가 만들어집니다.',
      '<<This machine can repair cars.>>  →  이 기계는 자동차를 수리할 수 있습니다.\n'
          '→ machine이 repair라는 행동을 하는 쪽입니다.',
      '<<This machine can be repaired.>>  →  이 기계는 수리할 수 있습니다.\n'
          '→ machine이 repair라는 행동을 받는 대상입니다.',
      'This machine can repair.처럼 대상이 없이 끝나면, “이 기계가 무언가를 수리할 수 있다”는 능동 의미를 기대하게 되어 어색할 수 있습니다. “이 기계를 수리할 수 있다”가 뜻이라면 can be repaired가 필요합니다.',
      '한 줄 정리 : can + 동사원형은 주어가 행동하는 관계, can + be + p.p.는 주어가 행동의 대상이 되는 관계입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 사물이 주어라고 해서 무조건 수동태는 아닙니다',
    paragraphs: [
      '수동태를 배운 뒤 흔히 생기는 오해가 “사물이 주어면 수동태”라는 생각입니다. 하지만 사물도 자동사의 주어가 될 수 있습니다.',
      '<<The door opened.>>  →  문이 열렸습니다.\n'
          '→ open이 자동사로 쓰여 문 자체에 열린 변화가 일어났다고 말합니다.',
      '<<Someone opened the door.>>  →  누군가가 문을 열었습니다.\n'
          '→ open이 타동사로 쓰이고 the door가 목적어입니다.',
      '<<The door was opened.>>  →  문이 열렸습니다.\n'
          '→ 타동사 open의 목적어였던 the door가 주어가 된 수동태입니다.',
      '한 줄 정리 : 사물 주어 여부가 아니라, 동사가 자동사로 쓰였는지 수동 관계인지 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 조동사가 붙어도 자동사와 수동의 차이는 남습니다',
    paragraphs: [
      '<<The door can open.>>  →  그 문은 열릴 수 있습니다.\n'
          '→ open이 자동사. 문의 구조나 상태상 문 자체가 열리는 것이 가능하다는 이미지입니다.',
      '<<The door can be opened.>>  →  그 문은 열 수 있습니다.\n'
          '→ be opened가 수동. 누군가가 그 문을 여는 것이 가능하다는 이미지입니다.',
      '한국어로는 두 문장이 모두 “열릴 수 있다 / 열 수 있다”처럼 비슷하게 옮겨질 수 있으므로 영어 구조를 직접 확인해야 합니다.',
      '<<The glass broke.>>  →  유리잔이 깨졌습니다.  (자동사)\n'
          '<<The glass was broken.>>  →  유리잔이 깨졌습니다.  (타동사 수동)',
      '<<The door closed.>> / <<The door was closed.>> · '
          '<<The meeting started.>> / <<The meeting was started by the manager.>>',
      '같은 동사가 자동사와 타동사로 모두 쓰일 수 있습니다. “사물이 주어다” 또는 “한국어가 ~되다로 끝난다”만 보고 수동태를 정하지 않습니다.',
      '판단 질문 : “이 주어가 변화의 주체인가, 아니면 누군가의 행동을 받은 대상인가?”',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 왜 조동사 + be + p.p.가 될까요?',
    paragraphs: [
      '조동사 단원에서 “조동사 바로 뒤의 첫 동사는 원형”이라고 배웠습니다. 수동태에는 be + p.p.가 필요하므로 두 원리를 합치면 조동사 + be + p.p.가 됩니다.',
      '<<This machine can be repaired.>>  →  이 기계는 수리할 수 있습니다.\n'
          '→ can + be(원형) + repaired(p.p.)',
      'This machine can repaired. (X)  →  수동태의 be가 빠졌습니다. 그러면 주어가 대상을 받는 관계가 서지 않습니다.',
      'This machine can is repaired. (X)  →  can 바로 뒤에는 현재형 is가 아니라 원형 be가 와야 합니다.',
      '한 줄 정리 : 조동사 + 수동 = 조동사 + 원형 be + p.p.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 능동과 수동에서도 조동사의 태도는 유지됩니다',
    paragraphs: [
      '<<You must finish the work today.>>  →  너는 오늘 그 일을 끝내야 합니다.\n'
          '→ 누가 해야 하는가에 초점. must는 강한 의무입니다.',
      '<<The work must be finished today.>>  →  그 일은 오늘 끝나야 합니다.\n'
          '→ 무엇이 끝나야 하는가에 초점. must의 강한 의무는 그대로입니다.',
      '능동과 수동은 사건을 바라보는 출발점을 바꾸지만, 조동사가 나타내는 기본 태도까지 지우지는 않습니다.',
      '한 줄 정리 : 관점은 달라져도 조동사의 기본 태도는 유지됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. can · may · must · should · will',
    paragraphs: [
      '<<This computer can be used.>>  →  이 컴퓨터는 사용할 수 있습니다.\n'
          '→ can be + p.p. = 대상에 그 일이 일어나는 것이 가능함. 영어는 수동이어도 한국어는 “사용할 수 있습니다”가 더 자연스러울 수 있습니다.',
      '<<This room may be used by students.>>  →  이 방은 학생들이 사용해도 됩니다.  (허가)\n'
          '<<The game may be canceled.>>  →  그 경기는 취소될 수도 있습니다.  (가능성)',
      '<<Seat belts must be worn.>>  →  안전벨트는 반드시 착용해야 합니다.  (강한 의무)\n'
          '<<This medicine should be taken after meals.>>  →  이 약은 식후에 복용하는 것이 좋습니다.  (권고)',
      '<<The results will be announced tomorrow.>>  →  결과는 내일 발표될 것입니다.\n'
          '→ will be + p.p. = 미래에 대상에 일어날 일',
      '한 줄 정리 : 수동의 중심 be + p.p.는 유지하고, 조동사를 바꾸어 태도를 조절합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. could / might · 부정 · 의문 · by',
    paragraphs: [
      'could와 might의 자세한 의미는 31-1 조동사2에서 배웁니다. 여기서는 수동태와 만나도 같은 구조 원리가 유지된다는 것만 확인합니다.',
      '<<The problem could be solved in another way.>>  →  could + be + solved\n'
          '<<The flight might be delayed.>>  →  might + be + delayed',
      '<<The door cannot be opened.>>  →  그 문은 열 수 없습니다.  (불가능)\n'
          '<<The door must not be opened.>>  →  그 문은 열어서는 안 됩니다.  (금지)',
      '<<Can this machine be used here?>>  →  조동사 can을 주어 앞으로 옮기고 be + p.p.는 이어 둡니다.',
      '<<The machine can be repaired.>>는 행위자 없이 완성됩니다. '
          '<<The machine can be repaired by Tom.>>은 Tom이라는 정보가 필요할 때 by를 붙입니다.',
      '한 줄 정리 : cannot = 불가능, must not = 금지. 의문은 조동사를 앞으로, by는 필요할 때만.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 영어 수동을 한국어 수동 모양으로 억지로 옮기지 않습니다',
    paragraphs: [
      '<<This problem can be solved.>>  →  이 문제는 해결할 수 있습니다.\n'
          '→ “해결되어질 수 있습니다”처럼 영어 모양을 억지로 복사하지 않습니다.',
      '<<This medicine should be taken after meals.>>  →  이 약은 식후에 복용하는 것이 좋습니다.',
      '영어에서는 대상이 주어인 수동 구조가 자연스럽더라도, 한국어는 능동적인 표현으로 옮기는 것이 더 자연스러울 수 있습니다. 구조 이해와 번역 모양을 구분합니다.',
      '한 줄 정리 : 영어 구조는 정확히 읽고, 한국어는 자연스럽게 옮깁니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '10. 조동사 수동을 읽고 고르는 순서',
    paragraphs: [
      '1. 사물이 주어라는 이유만으로 수동태라고 결정하지 않습니다.',
      '2. 동사가 자동사로 쓰였는지, 주어가 누군가의 행동을 받은 대상인지 확인합니다.',
      '3. 조동사가 어떤 태도(가능·허가·의무·권고·미래·추측)를 더하는지 봅니다.',
      '4. 수동 관계라면 조동사 바로 뒤에 원형 be가 있는지 확인합니다.',
      '5. 본동사가 과거분사(p.p.)인지 확인합니다.',
      '6. 마지막으로 문장 전체 의미가 상황과 맞는지 확인합니다.',
      '판단 순서 : 자동사/수동 관계 확인 → 조동사 태도 → be → p.p. → 전체 의미',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 조동사와 수동의 두 층',
    paragraphs: [
      '태도를 더하는 말과 수동 관계를 나눕니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14c-a1',
        prompt: 'This machine can be repaired.에서 can이 더하는 의미는?',
        sentence: 'This machine can be repaired.',
        options: ['강한 의무', '가능', '과거', '진행'],
        correctIndex: 1,
        explanation: 'can은 사건에 “할 수 있다”는 가능을 더합니다.',
      ),
      GrammarMcProblem(
        id: 'b14c-a2',
        prompt: '위 문장에서 be repaired가 보여 주는 것은?',
        sentence: 'This machine can be repaired.',
        options: ['능동 관계', '수동 관계', '완료만', '과거시제만'],
        correctIndex: 1,
        explanation: 'be + repaired가 machine을 수리되는 대상으로 읽게 합니다. be가 빠지면 그 관계가 서지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b14c-a3',
        prompt: 'The work must be finished today.의 의미로 가장 알맞은 것은?',
        sentence: 'The work must be finished today.',
        options: ['끝낼 수도 있다', '끝내도 된다', '오늘 반드시 끝나야 한다', '어제 끝났다'],
        correctIndex: 2,
        explanation: 'must는 강한 의무이고, be finished는 일이 끝나는 대상 중심의 수동 구조입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b14c-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '사물이 주어이면 그 문장은 수동태이다.',
        correctIsO: false,
        explanation: '사물도 자동사의 주어가 될 수 있습니다. The door opened처럼 사물 주어 자체는 수동태의 기준이 아닙니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 자동사와 수동태',
    paragraphs: [
      '사물 주어만 보지 않고 동사의 쓰임을 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14c-b1',
        prompt: 'The door can open.에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'The door can open.',
        options: [
          '사물이 주어이므로 반드시 수동태',
          'open이 자동사로 쓰일 수 있다',
          'be가 생략된 틀린 수동태',
          '과거완료',
        ],
        correctIndex: 1,
        explanation: 'open이 자동사로 쓰여 문 자체가 열릴 수 있음을 말합니다.',
      ),
      GrammarMcProblem(
        id: 'b14c-b2',
        prompt: 'The door can be opened.에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'The door can be opened.',
        options: [
          'door가 여는 행동을 한다',
          'be opened가 수동 관계를 만든다',
          'open이 자동사이다',
          '수동태가 아니다',
        ],
        correctIndex: 1,
        explanation: 'can be opened에서는 be + p.p.가 수동 관계를 만듭니다. 누군가가 그 문을 여는 것이 가능하다는 이미지입니다.',
      ),
      GrammarMcProblem(
        id: 'b14c-b3',
        prompt: '다음 중 자동사로 쓰인 문장은?',
        sentence: '자동사 vs 수동',
        options: [
          'The glass broke.',
          'The glass was broken.',
          'The window was repaired.',
          'The letter was written.',
        ],
        correctIndex: 0,
        explanation: 'The glass broke.는 break가 자동사로 쓰였습니다. The glass was broken은 수동 구조입니다.',
      ),
      GrammarMcProblem(
        id: 'b14c-b4',
        prompt: '다음 설명 중 가장 알맞은 것은?',
        sentence: '수동 여부를 어떻게 판단하나',
        options: [
          '한국어가 “~되다”이면 무조건 영어 수동태이다',
          '사물 주어면 무조건 수동태이다',
          '동사의 쓰임과 주어-행동 관계를 확인해야 한다',
          'be가 없으면 모든 문장이 틀리다',
        ],
        correctIndex: 2,
        explanation: '수동 여부는 사물 주어나 한국어 번역 모양이 아니라 동사의 쓰임과 주어-행동 관계로 판단합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 알맞은 조동사',
    paragraphs: [
      '가능·의무·권고·미래를 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14c-c1',
        prompt: '규칙상 안전벨트는 반드시 착용해야 합니다. Seat belts ___ be worn.',
        sentence: 'Seat belts ___ be worn.',
        options: ['can', 'may', 'must', 'might'],
        correctIndex: 2,
        explanation: 'must는 강한 의무입니다. 규칙의 대상이 중요하므로 수동이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b14c-c2',
        prompt: '비행기가 지연될지도 모릅니다. The flight ___ be delayed.',
        sentence: 'The flight ___ be delayed.',
        options: ['must', 'might', 'should', 'will'],
        correctIndex: 1,
        explanation: 'might는 낮은 확신의 가능성을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b14c-c3',
        prompt: '이 기계는 여기에서 사용할 수 있습니다. This machine ___ be used here.',
        sentence: 'This machine ___ be used here.',
        options: ['can', 'must', 'should', 'will'],
        correctIndex: 0,
        explanation: 'can은 사용할 수 있다는 가능을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b14c-c4',
        prompt: '결과는 내일 발표될 것입니다. The results ___ be announced tomorrow.',
        sentence: 'The results ___ be announced tomorrow.',
        options: ['may', 'should', 'will', 'must'],
        correctIndex: 2,
        explanation: 'will be + p.p.는 미래에 대상에 일어날 일을 말합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · 부정과 의문',
    paragraphs: [
      'cannot과 must not, 조동사를 앞으로 보내는 의문을 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14c-d1',
        prompt: 'The door can be opened.의 부정으로 알맞은 것은?',
        sentence: 'The door can be opened.',
        options: [
          'The door does not can be opened.',
          'The door cannot be opened.',
          'The door can not opened.',
          'The door is not can opened.',
        ],
        correctIndex: 1,
        explanation: '조동사 can에 not을 붙입니다. do를 새로 넣지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b14c-d2',
        prompt: 'The door cannot be opened.와 The door must not be opened.의 차이는?',
        sentence: 'cannot vs must not',
        options: [
          '같다',
          '첫째는 불가능, 둘째는 금지',
          '첫째는 과거, 둘째는 미래',
          '첫째만 수동태',
        ],
        correctIndex: 1,
        explanation: 'cannot은 불가능, must not은 금지입니다. 둘 다 수동 구조입니다.',
      ),
      GrammarMcProblem(
        id: 'b14c-d3',
        prompt: 'This machine can be used here.의 의문문은?',
        sentence: 'This machine can be used here.',
        options: [
          'Does this machine can be used here?',
          'Can this machine be used here?',
          'Can be this machine used here?',
          'Is this machine can be used here?',
        ],
        correctIndex: 1,
        explanation: 'can을 주어 앞으로 옮기고 be used는 이어 둡니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '조동사 수동태 = 조동사의 태도 + 대상 중심의 수동 이미지. 형태는 조동사 + be + p.p.입니다.',
      '판단 질문 : “이 주어는 행동하는 쪽인가, 자동사 변화의 주체인가, 행동을 받은 대상인가?” → “그 사건에 어떤 조동사 태도가 더해졌는가?”',
      '다음 단원 예고 · 수동태(심화)5: 자동사 단독에는 옮길 목적어가 없지만, 동사 + 전치사가 대상을 잡으면 전치사는 뒤에 남긴 채 수동으로 말할 수 있습니다.',
    ],
  ),
];

const b14cPractice = <GrammarMcProblem>[];

final b14cPracticeBank = <GrammarPracticeItem>[
  gCompose('b14c-w1', '이 기계는 사용할 수 있습니다.', ['This', 'machine', 'can', 'be', 'used'], '주어 machine은 사용되는 대상. can + be + used. can used가 아닙니다.', distractors: ['is', 'being', 'been']),
  gCompose('b14c-w2', '그 일은 오늘 끝나야 합니다.', ['The', 'work', 'must', 'be', 'finished', 'today'], 'must의 강한 의무는 그대로, 일이 끝나는 대상 쪽 수동.', distractors: ['is', 'being', 'been']),
  gCompose('b14c-w3', '이 약은 식후에 복용하는 것이 좋습니다.', ['This', 'medicine', 'should', 'be', 'taken', 'after', 'meals'], 'should = 권고. be taken이 약을 대상 쪽으로 읽게 합니다.', distractors: ['is', 'being', 'been']),
  gCompose('b14c-w4', '그 결과는 내일 발표될 것입니다.', ['The', 'results', 'will', 'be', 'announced', 'tomorrow'], 'will + be + announced. will announced가 아닙니다.', distractors: ['is', 'being', 'been']),
  gCompose('b14c-w5', '그 경기는 취소될 수도 있습니다.', ['The', 'game', 'may', 'be', 'canceled'], 'may = 가능성. be canceled = 수동.', distractors: ['is', 'being', 'been']),
  gCompose('b14c-w6', '그 비행기는 지연될지도 모릅니다.', ['The', 'flight', 'might', 'be', 'delayed'], 'might + be + delayed. 낮은 확신의 가능성.', distractors: ['must', 'is', 'being']),
  gCompose('b14c-w7', '이 문제는 다른 방법으로 해결할 수도 있습니다.', ['This', 'problem', 'could', 'be', 'solved', 'in', 'another', 'way'], 'could + be + solved.', distractors: ['is', 'being', 'been']),
  gCompose('b14c-w8', '그 문은 열 수 없습니다.', ['The', 'door', 'cannot', 'be', 'opened'], 'cannot be opened = 불가능. can not opened처럼 be를 빼면 수동 관계가 서지 않습니다.', distractors: ['is', 'does', 'been']),
  gCompose('b14c-w9', '그 문은 열어서는 안 됩니다.', ['The', 'door', 'must', 'not', 'be', 'opened'], 'must not = 금지. cannot(불가능)과 다릅니다.', distractors: ['cannot', 'is', 'does']),
  gCompose('b14c-w10', '이 기계는 여기에서 사용할 수 있나요?', ['Can', 'this', 'machine', 'be', 'used', 'here'], 'can을 주어 앞으로. be used는 이어 둡니다. Does can이 아닙니다.', distractors: ['Does', 'Is', 'Was']),
  gCompose('b14c-w11', '이 기계는 수리할 수 있습니다.', ['This', 'machine', 'can', 'be', 'repaired'], 'machine은 수리되는 대상. can repair cars와 관계가 다릅니다.', distractors: ['is', 'being', 'repair']),
  gCompose('b14c-w12', '이 컴퓨터는 사용할 수 있습니다.', ['This', 'computer', 'can', 'be', 'used'], '영어는 수동, 한국어는 “사용할 수 있습니다”가 자연스럽습니다.', distractors: ['is', 'being', 'been']),
  gCompose('b14c-w13', '안전벨트는 반드시 착용해야 합니다.', ['Seat', 'belts', 'must', 'be', 'worn'], '강한 의무. 누가 매는가보다 규칙의 대상이 중요합니다.', distractors: ['can', 'should', 'being']),
  gCompose('b14c-w14', '이 방은 학생들이 사용해도 됩니다.', ['This', 'room', 'may', 'be', 'used', 'by', 'students'], 'may = 허가. by students는 행위자가 필요할 때.', distractors: ['must', 'is', 'being']),
  gCompose('b14c-w15', '그 문은 열 수 있습니다. (누군가 여는 것이 가능)', ['The', 'door', 'can', 'be', 'opened'], 'be opened = 수동. The door can open은 자동사입니다.', distractors: ['is', 'open', 'being']),
  gCompose('b14c-w16', '그 일은 오늘 반드시 끝내야 하나요?', ['Must', 'the', 'work', 'be', 'finished', 'today'], 'must를 앞으로. be finished는 그대로.', distractors: ['Does', 'Is', 'Can']),
  gCompose('b14c-w17', '이 문제는 해결할 수 있습니다.', ['This', 'problem', 'can', 'be', 'solved'], '“해결되어질 수 있습니다”처럼 옮기지 않습니다.', distractors: ['is', 'being', 'been']),
  gCompose('b14c-w18', '그 기계는 Tom이 수리할 수 있습니다.', ['The', 'machine', 'can', 'be', 'repaired', 'by', 'Tom'], 'by Tom은 행위자 정보가 필요할 때. 조동사가 있다고 by가 필수인 것은 아닙니다.', distractors: ['is', 'being', 'repair']),
  gCompose('b14c-w19', '그 문은 여는 것이 좋습니다.', ['The', 'door', 'should', 'be', 'opened'], 'should = 권고. must의 강한 의무와 셉니다.', distractors: ['must', 'is', 'being']),
  gCompose('b14c-w20', '그 문은 앞으로 열릴 것입니다.', ['The', 'door', 'will', 'be', 'opened'], 'will be + p.p.', distractors: ['is', 'being', 'been']),
  gCompose('b14c-w21', '그 창문은 수리할 수 있습니다.', ['The', 'window', 'can', 'be', 'repaired'], 'window는 수리되는 대상.', distractors: ['is', 'repair', 'being']),
  gCompose('b14c-w22', '이 컴퓨터들은 사용할 수 있습니다.', ['These', 'computers', 'can', 'be', 'used'], '복수여도 조동사 can은 그대로. be + p.p.', distractors: ['are', 'is', 'being']),
  gCompose('b14c-w23', '그 편지는 오늘 쓰여야 합니다.', ['The', 'letter', 'must', 'be', 'written', 'today'], 'must be written. wrote가 아닙니다.', distractors: ['wrote', 'is', 'being']),
  gCompose('b14c-w24', '그 경기는 취소될 것입니다.', ['The', 'game', 'will', 'be', 'canceled'], 'will be canceled. 미래 + 수동.', distractors: ['may', 'is', 'being']),
  gCompose('b14c-w25', '이 약은 식후에 복용하는 것이 좋습니까?', ['Should', 'this', 'medicine', 'be', 'taken', 'after', 'meals'], 'should를 앞으로. be taken은 이어 둡니다.', distractors: ['Does', 'Is', 'Must']),
  gCompose('b14c-w26', '그 문은 열어도 됩니다.', ['The', 'door', 'may', 'be', 'opened'], 'may = 허가. must not(금지)과 반대쪽에 가깝습니다.', distractors: ['must', 'is', 'cannot']),
  gCompose('b14c-w27', '그 문제는 다른 방법으로 해결될 수도 있습니다.', ['The', 'problem', 'could', 'be', 'solved', 'in', 'another', 'way'], 'could be solved.', distractors: ['can', 'is', 'being']),
  gCompose('b14c-w28', '그 비행기는 지연될 수도 있습니다.', ['The', 'flight', 'may', 'be', 'delayed'], 'may be delayed. 가능성.', distractors: ['must', 'is', 'being']),
  gCompose('b14c-w29', '그 일은 오늘 끝내서는 안 됩니다.', ['The', 'work', 'must', 'not', 'be', 'finished', 'today'], 'must not be = 금지. cannot(불가능)과 다릅니다.', distractors: ['cannot', 'is', 'does']),
  gCompose('b14c-w30', '그 소포는 내일 배달될 수 있습니다.', ['The', 'package', 'can', 'be', 'delivered', 'tomorrow'], 'can be delivered. 가능 + 수동.', distractors: ['will', 'is', 'being']),
];
